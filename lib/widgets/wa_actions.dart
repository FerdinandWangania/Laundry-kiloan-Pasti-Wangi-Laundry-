import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../logic/laundry_pricing.dart';
import '../logic/wa_nota.dart';
import '../models/laundry_order.dart';

Future<void> openWaText(BuildContext context, String phone, String text) async {
  if (phone.trim().isEmpty) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Nomor HP pelanggan kosong')));
    return;
  }
  if (!LaundryPricing.isValidPhone(phone.trim())) {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Nomor HP tidak valid')));
    return;
  }
  final normalized = LaundryPricing.normalizePhoneForWa(phone);
  final uri = Uri.parse(
    'https://wa.me/$normalized?text=${Uri.encodeComponent(text)}',
  );
  try {
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak bisa membuka WhatsApp')),
      );
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal membuka WhatsApp: $e')));
    }
  }
}

Future<void> sendNotaWa(
  BuildContext context,
  LaundryOrder order,
  String phone,
) {
  return openWaText(context, phone, buildWaNota(order));
}

Future<void> sendReadyWa(
  BuildContext context,
  LaundryOrder order,
  String phone,
) {
  return openWaText(context, phone, buildWaReadyPickup(order));
}
