-- Register Printworks — initial schema
-- Target: Supabase project umruxrgllnyzkyoorfdj (apply only after access is granted).
-- Public website may insert leads; business data remains service-role only.

create extension if not exists pgcrypto;

create table if not exists public.customers (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 2 and 120),
  business_name text,
  phone text not null,
  email text,
  city text not null check (city in ('Surabaya', 'Sidoarjo', 'Gresik')),
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  name text not null,
  category text not null,
  description text,
  unit text,
  base_price numeric(14, 2) check (base_price is null or base_price >= 0),
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.leads (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 2 and 120),
  business_name text,
  phone text not null,
  email text,
  city text not null check (city in ('Surabaya', 'Sidoarjo', 'Gresik')),
  product_id uuid references public.products(id) on delete set null,
  product_name text,
  message text,
  source text not null default 'website' check (source in ('website', 'meta_ads', 'seo', 'whatsapp', 'referral', 'walk_in')),
  status text not null default 'new' check (status in ('new', 'contacted', 'qualified', 'won', 'lost')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  order_number text not null unique default ('RP-' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 8))),
  lead_id uuid references public.leads(id) on delete set null,
  customer_id uuid not null references public.customers(id) on delete restrict,
  status text not null default 'draft' check (status in ('draft', 'quoted', 'deposit_due', 'in_production', 'quality_check', 'ready_to_ship', 'completed', 'cancelled')),
  city text not null check (city in ('Surabaya', 'Sidoarjo', 'Gresik')),
  currency text not null default 'IDR' check (currency = 'IDR'),
  subtotal numeric(14, 2) not null default 0 check (subtotal >= 0),
  tax numeric(14, 2) not null default 0 check (tax >= 0),
  discount numeric(14, 2) not null default 0 check (discount >= 0),
  total numeric(14, 2) generated always as (subtotal + tax - discount) stored,
  deposit_percent numeric(5, 2) not null default 50 check (deposit_percent between 0 and 100),
  deposit_paid numeric(14, 2) not null default 0 check (deposit_paid >= 0),
  due_date date,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  product_id uuid references public.products(id) on delete set null,
  description text not null,
  quantity numeric(14, 2) not null check (quantity > 0),
  unit text,
  unit_price numeric(14, 2) not null check (unit_price >= 0),
  line_total numeric(14, 2) generated always as (quantity * unit_price) stored,
  created_at timestamptz not null default now()
);

create table if not exists public.payments (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  amount numeric(14, 2) not null check (amount > 0),
  method text not null check (method in ('bank_transfer', 'cash', 'qris', 'other')),
  status text not null default 'pending' check (status in ('pending', 'paid', 'failed', 'refunded')),
  proof_url text,
  paid_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists public.order_events (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  event_type text not null,
  payload jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create index if not exists leads_city_status_idx on public.leads (city, status);
create index if not exists leads_created_idx on public.leads (created_at desc);
create index if not exists orders_customer_idx on public.orders (customer_id);
create index if not exists orders_status_idx on public.orders (status);
create index if not exists order_items_order_idx on public.order_items (order_id);
create index if not exists payments_order_idx on public.payments (order_id);

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists customers_set_updated_at on public.customers;
create trigger customers_set_updated_at before update on public.customers
for each row execute function public.set_updated_at();
drop trigger if exists products_set_updated_at on public.products;
create trigger products_set_updated_at before update on public.products
for each row execute function public.set_updated_at();
drop trigger if exists leads_set_updated_at on public.leads;
create trigger leads_set_updated_at before update on public.leads
for each row execute function public.set_updated_at();
drop trigger if exists orders_set_updated_at on public.orders;
create trigger orders_set_updated_at before update on public.orders
for each row execute function public.set_updated_at();

-- Catalog is public; all business records are private by default.
alter table public.customers enable row level security;
alter table public.products enable row level security;
alter table public.leads enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;
alter table public.payments enable row level security;
alter table public.order_events enable row level security;

drop policy if exists "Public read active products" on public.products;
create policy "Public read active products" on public.products
for select to anon, authenticated using (active = true);

drop policy if exists "Public create leads" on public.leads;
create policy "Public create leads" on public.leads
for insert to anon, authenticated with check (
  status = 'new'
  and source in ('website', 'meta_ads', 'seo', 'whatsapp', 'referral', 'walk_in')
  and char_length(name) between 2 and 120
  and char_length(phone) >= 8
);

-- service_role bypasses RLS in Supabase; these policies also make intent explicit.
drop policy if exists "Service role full access customers" on public.customers;
create policy "Service role full access customers" on public.customers
for all to service_role using (true) with check (true);
drop policy if exists "Service role full access products" on public.products;
create policy "Service role full access products" on public.products
for all to service_role using (true) with check (true);
drop policy if exists "Service role full access leads" on public.leads;
create policy "Service role full access leads" on public.leads
for all to service_role using (true) with check (true);
drop policy if exists "Service role full access orders" on public.orders;
create policy "Service role full access orders" on public.orders
for all to service_role using (true) with check (true);
drop policy if exists "Service role full access order items" on public.order_items;
create policy "Service role full access order items" on public.order_items
for all to service_role using (true) with check (true);
drop policy if exists "Service role full access payments" on public.payments;
create policy "Service role full access payments" on public.payments
for all to service_role using (true) with check (true);
drop policy if exists "Service role full access order events" on public.order_events;
create policy "Service role full access order events" on public.order_events
for all to service_role using (true) with check (true);

-- Explicit least-privilege grants for the public roles.
revoke all on public.customers, public.orders, public.order_items, public.payments, public.order_events from anon, authenticated;
revoke all on public.products, public.leads from anon, authenticated;
grant select on public.products to anon, authenticated;
grant insert on public.leads to anon, authenticated;

-- Catalog seeds contain no invented prices. Add validated prices through the dashboard later.
insert into public.products (slug, name, category, description, unit) values
  ('kemasan-box-dus-sleeve', 'Kemasan — box, dus, sleeve', 'kemasan', 'Kemasan karton untuk UMKM, F&B, dan industri.', 'pcs'),
  ('stiker-label-kartu-nama', 'Stiker, label, kartu nama', 'label', 'Label, stiker, dan kartu nama custom.', 'pcs'),
  ('company-profile-brosur-katalog', 'Company profile, brosur, katalog', 'company_profile', 'Buku profil perusahaan dan materi promosi.', 'pcs'),
  ('nota-invoice-kwitansi-formulir', 'Nota, invoice, kwitansi, formulir', 'operasional', 'Dokumen operasional cetak berkala.', 'pcs'),
  ('kalender-custom', 'Kalender custom', 'promosi', 'Kalender meja, dinding, dan kebutuhan event.', 'pcs'),
  ('cetak-rutin-berlangganan', 'Cetak rutin berlangganan', 'layanan', 'Jadwal cetak berulang dengan kontrak.', 'kontrak')
on conflict (slug) do nothing;

comment on table public.leads is 'Public website/Meta lead intake. No public read policy.';
comment on table public.orders is 'Private order ledger. Access through service_role or an authorized admin backend.';
comment on table public.payments is 'Private payment records. Never expose proof URLs publicly.';
