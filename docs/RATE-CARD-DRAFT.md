# Draf Rate Card Register Printworks

**Status: DRAF INTERNAL — jangan publikasikan sebagai harga resmi sebelum divalidasi.**<br>
Tanggal: 1 Januari 2027

## 1. Rumus harga

Untuk setiap item gunakan:

```text
Biaya langsung = bahan + tinta/toner + plate/film + tenaga + mesin + finishing
Harga pokok = biaya langsung + overhead
Harga jual = harga pokok / (1 - margin target)
Total = (harga satuan × quantity) + setup + finishing - diskon
```

Catat pajak, ongkir, revisi desain, rushed order, dan minimum order secara terpisah. Jangan menggunakan angka contoh sebagai harga jual.

## 2. Struktur rate card yang harus diisi

| Lini | Produk | Satuan / minimum | Komponen harga | Harga resmi | Frekuensi |
|---|---|---|---|---|---|
| Kemasan | Box / dus / sleeve | pcs / MOQ [isi] | kertas, cetak, die-cut, finishing | Rp [validasi] | Bulanan / proyek |
| Label | Stiker / label / kartu nama | pcs / MOQ [isi] | material, cetak, potong | Rp [validasi] | Bulanan / proyek |
| Company profile | Buku profil / katalog | buku / halaman [isi] | kertas, cetak, jilid, finishing | Rp [validasi] | Tahunan / proyek |
| Promosi | Brosur / flyer | lembar / MOQ [isi] | kertas, cetak, lipat | Rp [validasi] | Proyek / event |
| Operasional | Nota / invoice / kwitansi / formulir | set / paket [isi] | kertas, cetak, nomor/format | Rp [validasi] | Berkala / kontrak |
| Kalender | Meja / dinding / custom | pcs / MOQ [isi] | kertas, cetak, jilid/finishing | Rp [validasi] | Tahunan |

## 3. Komponen yang wajib dicantumkan dalam penawaran

- Spesifikasi material dan ukuran.
- Quantity dan satuan.
- Setup plate/die/finishing bila ada.
- Harga satuan, subtotal, diskon, pajak, dan ongkir.
- Termin pembayaran; kebijakan yang disarankan: DP 50% untuk order baru.
- Jadwal produksi, pengiriman, dan syarat revisi.
- Masa berlaku penawaran.

## 4. Promo SPESIAL 2027

Sebelum promo dipublikasikan, isi dan setujui:

- Produk yang termasuk promo.
- Periode berlaku dan kota.
- Minimum quantity / nilai order.
- Apakah promo dapat digabung dengan kontrak rutin.
- Syarat pembayaran dan pengiriman.
- Batasan stok atau jadwal.

## 5. Validasi sebelum go-live

1. Owner menyetujui biaya dan margin target.
2. Estimator menguji minimal 3 produk per lini.
3. CS menguji alur penawaran dan payment terms.
4. Harga final dimasukkan ke tabel `products.base_price` atau dokumen rate card resmi.
5. Versi rate card diberi tanggal dan nomor revisi.
