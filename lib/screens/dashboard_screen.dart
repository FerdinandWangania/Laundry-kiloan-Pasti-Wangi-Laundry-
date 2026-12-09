import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/laundry_order.dart';
import '../providers/app_state.dart';
import '../widgets/app_theme.dart';
import '../widgets/format.dart';
import '../widgets/section.dart';
import '../widgets/states.dart';
import 'order_detail_screen.dart';
import 'order_form_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        if (state.isLoading) {
          return const LoadingState();
        }
        if (state.errorMessage != null) {
          return ErrorState(
            message: state.errorMessage!,
            onRetry: () => state.loadAll(),
          );
        }

        final today = DateTime.now();
        final revenue = state.revenueOn(today);
        final countToday = state.countOn(today);
        final byStatus = state.countByStatus();
        final latest = state.orders.take(5).toList();

        return RefreshIndicator(
          onRefresh: () => state.loadAll(),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: AppColors.peach,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.storefront_outlined,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Laundry Kiloan',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.inkSoft,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'Halo, Kasir',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.line),
                    ),
                    child: const Icon(Icons.notifications_outlined),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _RevenueHero(revenue: revenue, countToday: countToday),
              const SizedBox(height: 20),
              const SectionTitle('Status pesanan'),
              const SizedBox(height: 8),
              _StatusGrid(byStatus: byStatus),
              const SizedBox(height: 20),
              const SectionTitle('Pesanan terbaru'),
              const SizedBox(height: 8),
              if (latest.isEmpty)
                const ReceiptCard(
                  child: Text('Belum ada pesanan. Buat pesanan pertama.'),
                )
              else
                ReceiptCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (var i = 0; i < latest.length; i++) ...[
                        _OrderRow(order: latest[i]),
                        if (i != latest.length - 1)
                          const Divider(height: 1, indent: 16, endIndent: 16),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _RevenueHero extends StatelessWidget {
  final int revenue;
  final int countToday;
  const _RevenueHero({required this.revenue, required this.countToday});

  @override
  Widget build(BuildContext context) {
    return Container(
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
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.22),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.water_drop,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total pendapatan',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      formatRupiah(revenue),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$countToday hari ini',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            formatDay(DateTime.now()),
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primaryDark,
              ),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const OrderFormScreen()),
                );
              },
              icon: const Icon(Icons.add, size: 20),
              label: const Text('Buat pesanan'),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusGrid extends StatelessWidget {
  final Map<OrderStatus, int> byStatus;
  const _StatusGrid({required this.byStatus});

  @override
  Widget build(BuildContext context) {
    const order = [
      OrderStatus.diterima,
      OrderStatus.dicuci,
      OrderStatus.siapDiambil,
      OrderStatus.selesai,
    ];
    const icons = [
      Icons.inbox_outlined,
      Icons.wash_outlined,
      Icons.shopping_bag_outlined,
      Icons.check_circle_outlined,
    ];
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 2.1,
      ),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 4,
      itemBuilder: (context, i) {
        final s = order[i];
        return ReceiptCard(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.peach,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icons[i], size: 20, color: AppColors.primaryDark),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${byStatus[s] ?? 0}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    Text(
                      s.label,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.inkSoft,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _OrderRow extends StatelessWidget {
  final LaundryOrder order;
  const _OrderRow({required this.order});

  @override
  Widget build(BuildContext context) {
    final o = order;
    return InkWell(
      borderRadius: BorderRadius.circular(AppTheme.radius),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => OrderDetailScreen(orderId: o.id)),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.paper,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.local_laundry_service_outlined,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    o.customerName,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  MetaRow([
                    formatKg(o.weightKg),
                    o.service.label,
                    formatRupiah(o.price),
                  ]),
                ],
              ),
            ),
            const SizedBox(width: 8),
            StatusChip(status: o.status),
          ],
        ),
      ),
    );
  }
}
