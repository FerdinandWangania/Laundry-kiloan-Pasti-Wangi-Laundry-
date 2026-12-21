import '../models/laundry_order.dart';
import 'laundry_pricing.dart';
import 'shop_profile.dart';

String notaNumber(LaundryOrder o) {
  final raw = o.id.length > 6 ? o.id.substring(o.id.length - 6) : o.id;
  final suffix = raw.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase();
  final d = o.createdAt;
  final date =
      '${_two(d.day)}${_two(d.month)}${(d.year % 100).toString().padLeft(2, '0')}';
  return '$suffix.$date.${_two(d.hour)}${_two(d.minute)}';
}

String notaDateTime(DateTime d) {
  return '${_two(d.day)}/${_two(d.month)}/${d.year} - ${_two(d.hour)}:${_two(d.minute)}';
}

String rupiahPlain(int amount) {
  final s = amount.abs().toString();
  final buf = StringBuffer();
  var count = 0;
  for (var i = s.length - 1; i >= 0; i--) {
    buf.write(s[i]);
    count++;
    if (count % 3 == 0 && i != 0) buf.write('.');
  }
  final grouped = buf.toString().split('').reversed.join();
  return 'Rp$grouped';
}

String buildWaNota(LaundryOrder o) {
  final isExpress = o.service == ServiceType.express;
  final lines = <String>[
    ShopProfile.shopName,
    ShopProfile.address,
    'No. HP ${ShopProfile.phone}',
    '====================',
    'Tanggal : ${notaDateTime(o.createdAt)}',
    'No Nota : ${notaNumber(o)}',
    'Nama : ${o.customerName}',
    '===================',
    '',
    'Tipe Laundry : KG-an (KILOAN ${isExpress ? 'EXPRESS' : 'REGULER'})',
    'Berat (kg) = ${formatWeight(o.weightKg)}',
    'Berat ditagih = ${formatWeight(o.billedWeightKg)}',
    'Harga /kg = ${rupiahPlain(LaundryPricing.regularPricePerKg.toInt())}',
    '',
    'Subtotal = ${rupiahPlain(o.price)}',
    'Diskon = Rp0',
    'Bayar = ${rupiahPlain(o.price)}',
    '',
    '====================',
    'Perkiraan Selesai : ',
    notaDateTime(o.estimatedDone),
    '====================',
    'Status : ${o.status.label}',
    if (o.note.isNotEmpty) 'Catatan : ${o.note}',
    '====================',
    'Ketentuan:',
    ...ShopProfile.terms,
    'Terima kasih atas kunjungan anda.',
    '====================',
  ];
  return lines.join('\n');
}

String _two(int v) => v.toString().padLeft(2, '0');

String buildWaReadyPickup(LaundryOrder o) {
  return [
    'Hai Kak ${o.customerName}, Laundry anda sudah selesai, silahkan ambil di ${ShopProfile.shopName}',
    '',
    '================',
    'No. nota : ${notaNumber(o)}',
  ].join('\n');
}
