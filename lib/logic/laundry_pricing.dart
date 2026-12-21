/// Aturan bisnis Laundry Kiloan (murni Dart, tanpa Flutter/widget).
///
/// Spesifikasi UAS:
/// - Harga reguler Rp7.000 per kg.
/// - Berat dibulatkan ke atas ke kelipatan 0,5 kg.
/// - Berat minimal yang ditagih 2 kg.
/// - Layanan express = 1,5 x harga reguler.
/// - Estimasi selesai: reguler 2 hari, express 1 hari.
enum ServiceType { reguler, express }

String formatWeight(double kg) => kg.toStringAsFixed(1).replaceAll('.', ',');

class LaundryPricing {
  static const double regularPricePerKg = 7000;
  static const double minBilledKg = 2.0;
  static const double roundingStepKg = 0.5;
  static const double expressMultiplier = 1.5;

  /// Membulatkan [weightKg] ke atas ke kelipatan 0,5 kg.
  /// Melempar [ArgumentError] jika berat <= 0.
  static double roundWeightUp(double weightKg) {
    if (weightKg <= 0) {
      throw ArgumentError.value(weightKg, 'weightKg', 'Berat harus > 0');
    }
    final steps = (weightKg / roundingStepKg).ceil();
    // Hindari floating point noise, bulatkan 1 desimal.
    final result = steps * roundingStepKg;
    return double.parse(result.toStringAsFixed(1));
  }

  /// Berat yang ditagih: hasil pembulatan, minimal 2 kg.
  static double billedWeight(double weightKg) {
    final rounded = roundWeightUp(weightKg);
    return rounded < minBilledKg ? minBilledKg : rounded;
  }

  /// Menghitung harga dalam rupiah (bilangan bulat).
  static int calculatePrice({
    required double weightKg,
    required ServiceType service,
  }) {
    final billed = billedWeight(weightKg);
    final base = billed * regularPricePerKg;
    final total = service == ServiceType.express
        ? base * expressMultiplier
        : base;
    return total.round();
  }

  /// Estimasi selesai: reguler +2 hari, express +1 hari.
  static DateTime estimateDone({
    required DateTime received,
    required ServiceType service,
  }) {
    return received.add(Duration(days: service == ServiceType.express ? 1 : 2));
  }

  /// Total pendapatan dari daftar harga untuk satu hari.
  static int dailyRevenue(Iterable<int> prices) {
    return prices.fold(0, (a, b) => a + b);
  }

  /// Validasi nomor HP sederhana: 9-15 digit setelah simbol dibersihkan.
  static bool isValidPhone(String phone) {
    final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    return digits.length >= 9 && digits.length <= 15;
  }

  /// Normalisasi nomor HP Indonesia ke format 62... untuk WhatsApp.
  static String normalizePhoneForWa(String phone) {
    var digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('0')) {
      digits = '62${digits.substring(1)}';
    }
    return digits;
  }
}
