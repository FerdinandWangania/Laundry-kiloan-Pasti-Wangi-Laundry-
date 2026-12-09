import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../logic/laundry_pricing.dart';
import '../models/laundry_order.dart';
import 'app_theme.dart';

String formatRupiah(int amount) {
  final fmt = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp',
    decimalDigits: 0,
  );
  return fmt.format(amount);
}

String formatKg(double kg) {
  return '${kg.toStringAsFixed(kg.truncateToDouble() == kg ? 0 : 1)} kg';
}

String formatDate(DateTime d) {
  return DateFormat('d MMM yyyy, HH:mm', 'id_ID').format(d);
}

String formatDay(DateTime d) {
  return DateFormat('EEE, d MMM yyyy', 'id_ID').format(d);
}

class StatusChip extends StatelessWidget {
  final OrderStatus status;
  const StatusChip({super.key, required this.status});

  (Color, Color) _colors() {
    switch (status) {
      case OrderStatus.diterima:
        return (AppColors.info, AppColors.infoBg);
      case OrderStatus.dicuci:
        return (AppColors.warning, AppColors.warningBg);
      case OrderStatus.siapDiambil:
        return (AppColors.success, AppColors.successBg);
      case OrderStatus.selesai:
        return (AppColors.ink, const Color(0xFFEBE6DC));
    }
  }

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = _colors();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        status.label,
        style: TextStyle(color: fg, fontWeight: FontWeight.w700, fontSize: 12),
      ),
    );
  }
}

class ServiceChip extends StatelessWidget {
  final ServiceType service;
  const ServiceChip({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    final isExpress = service == ServiceType.express;
    final fg = isExpress ? AppColors.primaryDark : AppColors.ink;
    final bg = isExpress ? AppColors.peach : const Color(0xFFF1ECE1);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        service.label,
        style: TextStyle(color: fg, fontWeight: FontWeight.w700, fontSize: 12),
      ),
    );
  }
}
