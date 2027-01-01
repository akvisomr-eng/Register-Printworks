# Register Printworks

Website statis, formulir lead, schema Supabase, dan playbook bisnis untuk **Register Printworks — Precision in Every Print**. Fokus layanan: **Surabaya, Sidoarjo, dan Gresik**.

## Isi proyek

- `index.html` — landing page, produk, wilayah, R-Print Partner, formulir brief, FAQ.
- `pages/` — 10 halaman SEO untuk produk dan kota.
- `assets/` — CSS, JavaScript coverflow, konfigurasi publik, dan banner bisnis.
- `docs/UI-UX-COVERFLOW.md` — analisa referensi TemplateMo 595 dan hasil implementasi 3D coverflow.
- `supabase/migrations/` — schema database, RLS, indeks, trigger, dan catalog seed.
- `docs/BISNIS-ENTERPRISE.md` — analisa, konsep enterprise, proyeksi, dan roadmap.
- `docs/SOP-OPERASIONAL.md` — SOP respons lead, penawaran, produksi, QC, pengiriman, dan reorder.
- `docs/RATE-CARD-DRAFT.md` — struktur rate card; harga belum resmi.
- `docs/KONTEN-SEO-META-ADS.md` — peta SEO dan kalender konten 30 hari.
- `docs/BRANDING-R-PRINT-PARTNER.md` — posisi dan opsi branding.
- `docs/KPI-TRACKER.csv` — template KPI mingguan/bulanan.

## Menjalankan website lokal

Tidak diperlukan build step atau dependency:

```bash
cd Register-Printworks
python3 -m http.server 3000 --bind 0.0.0.0
```

Buka `http://localhost:3000`. Untuk preview platform, server harus bind ke `0.0.0.0`.

## Formulir pesanan

Formulir menyiapkan pesan WhatsApp ke **0822.5790.7350** dan menyimpan salinan brief di `localStorage` perangkat pengunjung sebagai fallback. Jika konfigurasi Supabase publik diisi, formulir juga mengirim lead ke tabel `leads` melalui REST API.

Konfigurasi publik sudah diisi di `assets/js/config.js` dengan **publishable key**, bukan service-role key. Untuk environment lain, gunakan format berikut:

```js
window.REGISTER_PRINTWORKS_CONFIG = {
  supabaseUrl: "https://<project-ref>.supabase.co",
  supabaseAnonKey: "<publishable-or-anon-key>"
};
```

Jangan commit `.env`, service-role key, atau kredensial database. Kunci publik hanya digunakan untuk akses yang dibatasi RLS.

## Supabase

1. Buka project yang ingin digunakan dan berikan akses kepada akun yang akan menerapkan migration.
2. Jalankan `supabase/migrations/20270101000000_register_printworks.sql` melalui SQL Editor atau Supabase CLI.
3. Verifikasi RLS: `anon` dapat `INSERT` ke `leads` dan `SELECT` produk aktif; tidak dapat `SELECT` customers, orders, payments, atau order events.
4. Isi harga produk hanya setelah harga resmi divalidasi.
5. Gunakan service-role key hanya di backend/server, jangan pernah di JavaScript browser.

Lihat `supabase/README.md` untuk perintah dan checklist verifikasi.

## Deploy statis

Repository ini dapat di-deploy sebagai static site melalui GitHub Pages, Netlify, Vercel, atau hosting statis lainnya. Setelah domain final diketahui, tambahkan canonical URL, sitemap absolut, dan verifikasi Search Console. Domain belum diasumsikan di repository ini.

## Status akses (1 Januari 2027)

Repository GitHub `akvisomr-eng/Register-Printworks` adalah repository kosong saat proyek ini disiapkan. Push memerlukan kredensial GitHub yang belum tersedia di lingkungan kerja. Project Supabase `umruxrgllnyzkyoorfdj` memerlukan pemberian akses ke akun konektor; migration disimpan lokal dan **belum dijalankan**.

## Keamanan dan data

- Public role hanya mendapatkan `SELECT` pada produk aktif dan `INSERT` lead baru.
- Data pelanggan, order, pembayaran, dan audit tidak memiliki policy publik untuk dibaca.
- Jangan menyimpan data sensitif pelanggan di repository atau log publik.
- Validasi harga, syarat promo SPESIAL 2027, dan kebijakan DP sebelum dipublikasikan sebagai komitmen resmi.
