import 'package:flutter_test/flutter_test.dart';
import 'package:laundry_kiloan/logic/laundry_pricing.dart';
import 'package:laundry_kiloan/logic/wa_nota.dart';
import 'package:laundry_kiloan/models/laundry_order.dart';

void main() {
  group('WA nota - fase 1 tanpa ubah model', () {
    final order = LaundryOrder.create(
      id: 'oABC123',
      customerId: 'c1',
      customerName: 'Dilan',
      weightKg: 2.3,
      service: ServiceType.reguler,
      createdAt: DateTime(2026, 11, 28, 16, 7),
    );

    test('nomor nota deterministik dari id + tanggal', () {
      expect(notaNumber(order), 'ABC123.281126.1607');
    });

    test('isi nota memuat field yang ada di model', () {
      final text = buildWaNota(order);
      expect(text, contains('Nama : Dilan'));
      expect(text, contains('No Nota : ABC123.281126.1607'));
      expect(text, contains('KILOAN REGULER'));
      expect(text, contains('Berat (kg) = 2,3'));
      expect(text, contains('Berat ditagih = 2,5'));
      expect(text, contains('Subtotal = Rp17.500'));
      expect(text, contains('Bayar = Rp17.500'));
      expect(text, contains('Perkiraan Selesai'));
      expect(text, contains('Status : Diterima'));
      expect(text, contains('Ketentuan:'));
    });

    test('format tanggal nota dd/MM/yyyy - HH:mm', () {
      expect(notaDateTime(DateTime(2026, 11, 30, 16, 7)), '30/11/2026 - 16:07');
    });

    test('pesan siap diambil sesuai template', () {
      final text = buildWaReadyPickup(order);
      expect(text, contains('Hai Kak Dilan, Laundry anda sudah selesai'));
      expect(text, contains('No. nota : ABC123.281126.1607'));
      expect(text, isNot(contains('Belum dibayar')));
      expect(text, isNot(contains('Sisa Tagihan')));
    });
  });
}
