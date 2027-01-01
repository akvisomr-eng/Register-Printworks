# Analisa & Implementasi UI/UX — 3D Coverflow

**Tanggal:** 1 Januari 2027  
**Referensi:** TemplateMo 595 — 3D Coverflow  
**Sumber:** https://templatemo.com/tm-595-3d-coverflow

## 1. Analisa referensi

TemplateMo 595 menggunakan pola visual dan interaksi berikut:

| Aspek | Temuan pada referensi | Penerapan untuk Register Printworks |
|---|---|---|
| Kanvas | Dark background dengan aksen gradient ungu | Theme gelap own-branding dengan ungu/indigo dan aksen oranye |
| Header | Header tipis, logo gradient, navigasi ringkas | Header sticky gelap, identitas Register Printworks, menu mobile |
| Focal point | Galeri coverflow berada di tengah hero | Galeri enam produk cetak dengan ilustrasi SVG own-branding |
| Interaksi | Transisi 3D, prev/next, dots, autoplay, keyboard, touch | Semua kontrol diimplementasikan dengan JavaScript vanilla |
| Kedalaman visual | Rotasi Y, translate Z, opacity, refleksi | CSS 3D transforms dan efek refleksi responsif |
| Section pendukung | Kartu translucent, heading gradient, form gelap | Produk, wilayah, proses, FAQ, dan formulir disesuaikan ke theme gelap |
| Responsif | Layout mobile dan touch-friendly | Breakpoint tablet/mobile, swipe, menu hamburger, reduced-motion |

Lisensi resmi halaman template menyatakan template dapat diunduh, diedit, dan digunakan untuk situs komersial maupun non-komersial. Implementasi ini menggunakan **pola UI/UX dan prinsip interaksi**, bukan menyalin gambar, identitas, atau kode template.

## 2. Perubahan yang diterapkan

- Hero baru dengan headline bisnis dan galeri coverflow enam slide, dengan kartu serta container yang diperbesar secara responsif agar galeri lebih dominan:
  1. Kemasan & Label
  2. Company Profile
  3. Nota & Formulir
  4. Kalender & Promosi
  5. Stiker & Kartu Nama
  6. R-Print Partner
- Ilustrasi produk dibuat dengan inline SVG agar tetap terlihat dalam preview offline dan tidak bergantung pada gambar eksternal.
- Judul dan deskripsi slide berubah dinamis saat navigasi.
- Tombol previous/next, indikator dots, counter, play/pause, keyboard arrows/Home/End, dan swipe touch.
- Autoplay berhenti saat tab tersembunyi, ketika gallery di-hover/difokus, dan tidak dijalankan untuk pengguna dengan `prefers-reduced-motion`.
- Navigasi section mengikuti posisi scroll serta section memiliki reveal halus dengan fallback tetap terlihat tanpa observer.
- Carousel memiliki role/aria-roledescription dan label slide untuk screen reader.
- CTA slide mengisi jenis cetak pada formulir sebelum pengunjung melanjutkan ke WhatsApp/Supabase.
- Theme gelap diterapkan pada section, kartu, FAQ, dan formulir tanpa mengubah konten bisnis.
- Kartu **Lini produk** kini memakai empat gambar/ilustrasi kontekstual: kemasan, company profile, nota/formulir, dan kalender. Gambar disimpan sebagai SVG source dan di-embed sebagai data URI agar tetap tampil di preview offline.
- Menu hamburger mobile dan fokus keyboard yang terlihat.

## 3. File implementasi

- `index.html` — hero coverflow, SVG inline, CSS/JS inline untuk kompatibilitas preview offline, dan formulir yang tetap terhubung.
- `assets/css/coverflow.css` — source stylesheet coverflow dan theme gelap.
- `assets/js/coverflow.js` — source JavaScript coverflow dan navigasi mobile.
- Halaman SEO lama tetap menggunakan stylesheet awal dan tetap berfungsi.

## 4. Quality assurance

Pengujian dengan Playwright/Chromium:

- Desktop 1440 px, tablet 1024 px, dan mobile 390 px tanpa JavaScript page error.
- Tidak ada horizontal overflow pada desktop, tablet, maupun mobile; ukuran kartu coverflow telah diperbesar.
- Navigasi next, dots, keyboard, autoplay, pause, hover-pause, dan resume berfungsi.
- Reveal section dan reduced-motion diverifikasi; CTA slide mengisi product pada formulir dengan benar.
- Fallback formulir WhatsApp tetap tersedia tanpa menulis lead saat pengujian.
- Menu mobile terbuka dengan benar.
- Halaman SEO `cetak-kemasan-sidoarjo.html` tetap dapat dibuka tanpa overflow.
- Enam SVG inline lolos pemeriksaan XML; tautan lokal dan ID HTML diperiksa.
- Empat gambar produk pada Lini produk terverifikasi termuat dengan natural size 360×220 px pada desktop dan mobile.

## 5. Catatan publikasi

CSS dan JavaScript coverflow juga di-inline di `index.html` supaya preview Arena tetap berfungsi tanpa akses network. Source terpisah disimpan di `assets/` untuk maintenance. Setelah perubahan di-publish, halaman statis dapat di-deploy seperti sebelumnya; tidak ada perubahan domain atau konfigurasi Supabase yang diperlukan.
