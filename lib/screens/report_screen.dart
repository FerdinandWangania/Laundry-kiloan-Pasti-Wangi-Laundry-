import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/laundry_order.dart';
import '../providers/app_state.dart';
import '../widgets/app_theme.dart';
import '../widgets/format.dart';
import '../widgets/section.dart';
import '../widgets/states.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  DateTime _selected = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        if (state.isLoading) return const LoadingState();
        if (state.errorMessage != null) {
          return ErrorState(
            message: state.errorMessage!,
            onRetry: () => state.loadAll(),
          );
        }

        final revenue = state.revenueOn(_selected);
        final count = state.countOn(_selected);
        final breakdown = state.breakdownOn(_selected);
        final week = state.last7Days(anchor: DateTime.now());
        final maxRevenue = week
            .map((e) => e.revenue)
            .fold<int>(0, (a, b) => a > b ? a : b);

        final dayOrders = state.orders
            .where((o) => AppState.isSameDay(o.createdAt, _selected))
            .toList();

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(AppTheme.radius),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              formatDay(_selected),
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.85),
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              formatRupiah(revenue),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -1,
                              ),
                            ),
                            Text(
                              '$count pesanan pada tanggal ini',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.85),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.primaryDark,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                        ),
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _selected,
                            firstDate: DateTime(2020),
                            lastDate: DateTime.now().add(
                              const Duration(days: 365),
                            ),
                          );
                          if (picked != null) {
                            setState(() => _selected = picked);
                          }
                        },
                        child: const Text('Tanggal'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _BreakdownTile(
                          light: true,
                          label: 'Reguler ${breakdown.regulerCount}',
                          value: formatRupiah(breakdown.regulerRevenue),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _BreakdownTile(
                          light: true,
                          label: 'Express ${breakdown.expressCount}',
                          value: formatRupiah(breakdown.expressRevenue),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const SectionTitle('7 hari terakhir'),
            const SizedBox(height: 8),
            ReceiptCard(
              child: Column(
                children: [
                  for (final d in week)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 64,
                            child: Text(
                              formatDay(d.day).split(',').first,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Container(
                              height: 8,
                              decoration: BoxDecoration(
                                color: AppColors.paper,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: FractionallySizedBox(
                                alignment: Alignment.centerLeft,
                                widthFactor: maxRevenue == 0
                                    ? 0
                                    : (d.revenue / maxRevenue).clamp(0.0, 1.0),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          SizedBox(
                            width: 88,
                            child: Text(
                              formatRupiah(d.revenue),
                              textAlign: TextAlign.right,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SectionTitle('Rincian ${formatDay(_selected)}'),
            const SizedBox(height: 8),
            if (dayOrders.isEmpty)
              const ReceiptCard(
                child: Text('Tidak ada pesanan pada tanggal ini.'),
              )
            else
              ReceiptCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (var i = 0; i < dayOrders.length; i++) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    dayOrders[i].customerName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  MetaRow([
                                    formatKg(dayOrders[i].billedWeightKg),
                                    dayOrders[i].service.label,
                                    dayOrders[i].status.label,
                                  ]),
                                ],
                              ),
                            ),
                            Text(
                              formatRupiah(dayOrders[i].price),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (i != dayOrders.length - 1)
                        const Divider(height: 1, indent: 16, endIndent: 16),
                    ],
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _BreakdownTile extends StatelessWidget {
  final String label;
  final String value;
  final bool light;
  const _BreakdownTile({
    required this.label,
    required this.value,
    this.light = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: light ? Colors.white.withValues(alpha: 0.18) : AppColors.paper,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: light ? Colors.white70 : AppColors.inkSoft,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 15,
              color: light ? Colors.white : AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
