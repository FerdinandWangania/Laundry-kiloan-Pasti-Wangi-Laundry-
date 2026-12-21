import 'package:flutter_test/flutter_test.dart';
import 'package:laundry_kiloan/logic/laundry_pricing.dart';
import 'package:laundry_kiloan/models/laundry_order.dart';

void main() {
  group('LaundryPricing - contoh uji wajib UAS', () {
    test('2,3 kg reguler: dibulatkan 2,5 kg, harga Rp17.500', () {
      expect(LaundryPricing.billedWeight(2.3), 2.5);
      expect(
        LaundryPricing.calculatePrice(
          weightKg: 2.3,
          service: ServiceType.reguler,
        ),
        17500,
      );
    });

    test('1,2 kg reguler: ditagih 2 kg, harga Rp14.000', () {
      expect(LaundryPricing.billedWeight(1.2), 2.0);
      expect(
        LaundryPricing.calculatePrice(
          weightKg: 1.2,
          service: ServiceType.reguler,
        ),
        14000,
      );
    });

    test('3 kg express: Rp31.500', () {
      expect(
        LaundryPricing.calculatePrice(
          weightKg: 3,
          service: ServiceType.express,
        ),
        31500,
      );
    });
  });

  group('Pembulatan & tarif', () {
    test('tepat 2 kg tetap 2 kg', () {
      expect(LaundryPricing.roundWeightUp(2.0), 2.0);
      expect(LaundryPricing.billedWeight(2.0), 2.0);
    });

    test('2,01 kg dibulatkan ke 2,5 kg', () {
      expect(LaundryPricing.roundWeightUp(2.01), 2.5);
    });

    test('berat di bawah minimum tetap ditagih 2 kg', () {
      expect(LaundryPricing.billedWeight(0.3), 2.0);
      expect(
        LaundryPricing.calculatePrice(
          weightKg: 0.3,
          service: ServiceType.reguler,
        ),
        14000,
      );
    });

    test('express = 1,5x reguler untuk berat sama', () {
      final reguler = LaundryPricing.calculatePrice(
        weightKg: 2,
        service: ServiceType.reguler,
      );
      final express = LaundryPricing.calculatePrice(
        weightKg: 2,
        service: ServiceType.express,
      );
      expect(reguler, 14000);
      expect(express, 21000);
    });

    test('berat 0 atau negatif melempar ArgumentError', () {
      expect(() => LaundryPricing.billedWeight(0), throwsArgumentError);
      expect(() => LaundryPricing.billedWeight(-1), throwsArgumentError);
    });
  });

  group('Estimasi selesai', () {
    test('reguler 2 hari, express 1 hari', () {
      final received = DateTime(2026, 1, 5, 10, 0);
      expect(
        LaundryPricing.estimateDone(
          received: received,
          service: ServiceType.reguler,
        ),
        DateTime(2026, 1, 7, 10, 0),
      );
      expect(
        LaundryPricing.estimateDone(
          received: received,
          service: ServiceType.express,
        ),
        DateTime(2026, 1, 6, 10, 0),
      );
    });
  });

  group('Model & validasi', () {
    test('LaundryOrder.create menghitung harga & estimasi otomatis', () {
      final order = LaundryOrder.create(
        id: 'o1',
        customerId: 'c1',
        customerName: 'Budi',
        weightKg: 2.3,
        service: ServiceType.reguler,
        createdAt: DateTime(2026, 1, 5, 9),
      );
      expect(order.billedWeightKg, 2.5);
      expect(order.price, 17500);
      expect(order.estimatedDone, DateTime(2026, 1, 7, 9));
      expect(order.status, OrderStatus.diterima);
    });

    test('toMap/fromMap bolak-balik sama', () {
      final order = LaundryOrder.create(
        id: 'o2',
        customerId: 'c2',
        customerName: 'Sinta',
        weightKg: 1.2,
        service: ServiceType.express,
        note: 'Jas',
        createdAt: DateTime(2026, 2, 1, 10),
      );
      final restored = LaundryOrder.fromMap(order.toMap());
      expect(restored.id, order.id);
      expect(restored.price, order.price);
      expect(restored.billedWeightKg, order.billedWeightKg);
      expect(restored.service, ServiceType.express);
      expect(restored.note, 'Jas');
    });

    test('validasi nomor HP', () {
      expect(LaundryPricing.isValidPhone('08123456789'), isTrue);
      expect(LaundryPricing.isValidPhone('123'), isFalse);
      expect(LaundryPricing.normalizePhoneForWa('08123456789'), '628123456789');
    });

    test('dailyRevenue menjumlahkan harga', () {
      expect(LaundryPricing.dailyRevenue([17500, 14000, 31500]), 63000);
      expect(LaundryPricing.dailyRevenue([]), 0);
    });

    test('format berat selalu 1 desimal dengan koma', () {
      expect(formatWeight(2.3), '2,3');
      expect(formatWeight(2.0), '2,0');
      expect(formatWeight(3), '3,0');
    });
  });
}
