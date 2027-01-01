# Supabase — Register Printworks

Migration awal: `migrations/20270101000000_register_printworks.sql`.

## Terapkan migration

Melalui SQL Editor Supabase, buka migration dan jalankan seluruh isi file. Atau gunakan Supabase CLI setelah project di-link ke environment lokal:

```bash
supabase link --project-ref <project-ref>
supabase db push
```

Project target `umruxrgllnyzkyoorfdj` telah diberi akses dan migration `20270101000000_register_printworks` berhasil diterapkan. Verifikasi menunjukkan 7 tabel dan 6 produk katalog aktif. Jangan menjalankan migration ini ke project lain.

## Yang dibuat

- `customers`: data pelanggan privat.
- `products`: catalog publik yang aktif; harga kosong sampai divalidasi.
- `leads`: intake website/Meta; publik hanya dapat insert status `new`.
- `orders`, `order_items`: order privat.
- `payments`: pembayaran privat.
- `order_events`: audit order privat.
- Indeks, trigger `updated_at`, RLS, dan grant least-privilege.

## Verifikasi RLS

Gunakan SQL Editor sebagai admin untuk memeriksa policy:

```sql
select tablename, policyname, cmd, roles
from pg_policies
where schemaname = 'public'
order by tablename, policyname;
```

Uji dari browser dengan anon key:

- `SELECT` dari `products` hanya mengembalikan produk aktif.
- `INSERT` ke `leads` dengan status `new` dan source yang diizinkan berhasil.
- `SELECT` dari `customers`, `orders`, `payments`, dan `order_events` ditolak oleh RLS.

## Kunci

- `anon`/publishable key boleh digunakan di frontend hanya dengan RLS yang benar.
- `service_role` key hanya untuk backend/server dan jangan pernah di-commit atau dikirim ke browser.
- Setelah migration, isi harga produk melalui dashboard/backend yang terautentikasi, bukan melalui formulir publik.
