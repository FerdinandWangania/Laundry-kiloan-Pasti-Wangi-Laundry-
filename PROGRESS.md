# Progress Harian — Laundry Kiloan

Target 5 hari (PRD 14), hari 6–7 penyangga + final. Kriteria Selesai (PRD 16) lunas akhir hari 4.

| Hari | Rencana (PRD 14) | Realisasi | Status |
| --- | --- | --- | --- |
| 1 | Project + dependency + model + `LaundryPricing` + 3 contoh uji hijau | Scaffold Flutter, `Customer`, `LaundryOrder`, `LaundryPricing` murni Dart, 13 unit test hijau termasuk 3 contoh wajib | Selesai |
| 2 | `StorageService` + `AppState` + persistensi terbukti restart | CRUD pelanggan/pesanan, filter status, laporan harian + 7 hari, `shared_preferences` 2 key, restart aman | Selesai |
| 3 | Dashboard, Pesanan, Detail, Form Pesanan | 6 layar + validasi + preview live harga/estimasi + empty/loading/error di semua list | Selesai |
| 4 | Pelanggan, Laporan, tombol WA, kriteria Selesai lunas | Search pelanggan/pesanan, riwayat per pelanggan, breakdown Reguler vs Express, HP unik, status maju-1-langkah, nota WA format struk + auto-kirim | Selesai |
| 5 | Analyze bersih, test >= 5, screenshot, README, APK, video | `flutter analyze` bersih, 17 test hijau, 5 screenshot HP, README + struktur folder, APK release | Selesai, video dalam proses |
| 6 | Bug bash HP asli, tes restart, tes HP kosong | Tes HP asli, perbaiki dropdown pelanggan + label catatan, rapikan judul ganda, hapus tombol lonceng | Selesai |
| 7 | `dart format`, tag, latihan demo + simulasi ubah tarif | Format bersih, commit kecil-rapi, siap demo live ubah tarif | Berjalan |

## Catatan verifikasi

- `flutter test`: 17/17 hijau.
- `flutter analyze`: tanpa error.
- WA diuji di HP asli (nota otomatis + info siap diambil).
- Persistensi restart + HP kosong teruji.
- Yang dipotong: tidak ada. Fitur 1–6 dan bukti proses lengkap.
