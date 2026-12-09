# AI Log — Kolaborasi AI

Catatan kolaborasi dengan AI selama pengerjaan. Prompt ditulis ulang secara profesional merangkum maksud aslinya.

| Tanggal | Permintaan | Hasil |
| --- | --- | --- |
| 09 Des 2026 | Jelaskan cara kerja skills di OpenCode dan cara memakainya untuk membangun UI yang tidak generik. | Skill `ui-design` dibuat di global config + penjelasan discovery, ID, dan pemanggilan `@id`. |
| 09 Des 2026 | Buatkan skill UI anti AI-slop dan tunjukkan dari mana skill berkualitas bisa diperoleh. | `ui-design` (workflow Design Read + larangan slop) + instal `frontend-slop-guard` dari komunitas sebagai pendamping. |
| 09 Des 2026 | Terapkan kedua skill untuk redesign aplikasi laundry kiloan. | Design system (`app_theme`, `section`), kartu struk, pil status, hero oranye di semua layar utama. |
| 09 Des 2026 | Audit apakah ada fitur PRD yang belum diimplementasikan, tanpa menghapus yang sudah ada. | Ditemukan 5 gap: search pesanan, riwayat pelanggan, breakdown layanan, HP unik, kunci status maju-1-langkah. |
| 09 Des 2026 | Implementasikan kelima fitur yang belum ada tersebut. | `searchOrders`, `ordersOfCustomer`, `breakdownOn`, validasi duplikat HP, `nextStatusOf` + UI tombol next-only. |
| 09 Des 2026 | Konfirmasi database yang dipakai dan apakah ketentuan UAS mewajibkan database relasional. | Diverifikasi `shared_preferences` sesuai PRD 9; tidak ada kewajiban relasional. |
| 09 Des 2026 | Terapkan referensi desain dari screenshot ke aplikasi kasir. | Palet cream/oranye, kartu 20, pil filter, hero oranye, bottom bar rounded melayang. |
| 09 Des 2026 | Buat format nota WhatsApp mengikuti contoh struk toko, sebatas yang didukung model saat ini. | `wa_nota.dart` + `shop_profile.dart`, 3 test baru, tanpa mengubah model. |
| 09 Des 2026 | Tambahkan pesan WhatsApp saat pesanan siap diambil mengikuti template yang diberikan. | `buildWaReadyPickup` + tombol kirim; baris status bayar dibuang karena belum ada pelacakan bayar. |
| 09 Des 2026 | Atur pengiriman WA otomatis: nota saat diterima, tanpa aksi saat dicuci, info otomatis saat siap diambil. | Auto-kirim di form dan tombol next-status; tombol manual hanya di Diterima dan Siap Diambil. |
| 09 Des 2026 | Perbaiki dropdown pelanggan yang full-bleed dan label catatan yang bertabrakan dengan kartu Express. | Bottom-sheet pilih pelanggan + search; jarak dan `alignLabelWithHint` pada field catatan. |
| 09 Des 2026 | Hapus tombol lonceng non-fungsional dan rapikan judul ganda di Pesanan dan Pelanggan. | Bel dibuang, judul layar diganti search + badge count. |
| 10 Des 2026 | Bantu kelola screenshot, commit kecil-rapi, dan selaraskan PRD/README dengan implementasi. | 5 screenshot HP, histori 3 commit fondasi, PRD 8 + struktur folder diperbarui. |

## Prinsip kolaborasi

- AI mengusulkan, manusia memutuskan (khususnya soal alur bayar dan data toko).
- Tidak ada logika bisnis yang diubah tanpa validasi unit test.
- Setiap perubahan UI mengikuti referensi yang disetujui, bukan default generik.
