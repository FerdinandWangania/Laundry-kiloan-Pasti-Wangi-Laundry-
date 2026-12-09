# Laundry Kiloan

Aplikasi kasir untuk usaha laundry kiloan: pesanan, harga, dan status cucian.

- **Nama:** Ferdinand Majesty Hendriknas Wangania
- **NIM:** 2401020039
- **Kelas:** TI PAGI2 (Senin) — Pemrograman Mobile IF23P1903
- **Judul UAS:** Laundry Kiloan

## Fitur wajib (sesuai soal)

1. Data pelanggan (nama, nomor HP) — CRUD + pencarian.
2. Membuat pesanan: berat, jenis layanan (reguler / express), catatan.
3. Status pesanan: Diterima, Dicuci, Siap Diambil, Selesai — bisa diubah dari detail & difilter di daftar.
4. Daftar pesanan yang bisa difilter menurut status.
5. Ringkasan pendapatan harian + 7 hari terakhir + rincian per tanggal.

Bonus: kirim nota ke WhatsApp pelanggan dengan `url_launcher` (dari layar detail).

## Aturan bisnis

- Harga reguler Rp7.000 per kg.
- Berat dibulatkan ke atas ke kelipatan 0,5 kg.
- Berat minimal yang ditagih 2 kg.
- Layanan express = 1,5 x harga reguler.
- Estimasi selesai: reguler 2 hari, express 1 hari.

Contoh uji (masuk unit test):

- 2,3 kg reguler → dibulatkan 2,5 kg → Rp17.500.
- 1,2 kg reguler → ditagih 2 kg → Rp14.000.
- 3 kg express → Rp31.500.

## Cara menjalankan

Prasyarat: Flutter stable terbaru (diuji 3.47.5) + Dart 3.

```bash
cd laundry_kiloan
flutter pub get
flutter run
```

Unit test aturan bisnis:

```bash
flutter test
```

Analisis statis (harus tanpa error):

```bash
flutter analyze
```

Build APK release:

```bash
flutter build apk --release
# hasil: build/app/outputs/flutter-apk/app-release.apk
```

## Screenshot

| Dashboard | Pesanan | Detail | Laporan | Pelanggan |
| --- | --- | --- | --- | --- |
| ![Dashboard](docs/screenshots/dashboard.png) | ![Pesanan](docs/screenshots/orders.png) | ![Detail](docs/screenshots/detail.png) | ![Laporan](docs/screenshots/report.png) | ![Pelanggan](docs/screenshots/customers.png) |

## Struktur folder

```text
lib/
  logic/        Aturan bisnis murni Dart (LaundryPricing, tanpa widget)
  models/       Customer + LaundryOrder (fromMap/toMap, fromJson/toJson)
  services/     StorageService (shared_preferences, persist lokal)
  providers/    AppState (Provider/ChangeNotifier)
  screens/      Dashboard, Orders, OrderForm, OrderDetail, Customers,
                CustomerHistory, Report
  widgets/      AppTheme, Format Rupiah/tanggal, StatusChip,
                Empty/Loading/Error states, WA actions
test/
  laundry_pricing_test.dart  (13 unit test, termasuk 3 contoh wajib)
  wa_nota_test.dart          (4 unit test nota + pesan siap diambil)
```

## Teknologi

- Flutter + Material 3
- `provider` untuk state management
- `shared_preferences` untuk penyimpanan lokal (tetap ada setelah app ditutup)
- `intl` (`id_ID`) untuk format Rupiah & tanggal
- `url_launcher` untuk nota WhatsApp (bonus)

## Demo

- Video demo 3–5 menit: tunjukkan tambah pelanggan → buat pesanan → filter status → ubah status → laporan harian → kirim WA → jalankan `flutter test`.
- Saat demo dosen, yang diubah live misalnya `regularPricePerKg` atau lama estimasi di `lib/logic/laundry_pricing.dart`, lalu jalankan ulang test.
