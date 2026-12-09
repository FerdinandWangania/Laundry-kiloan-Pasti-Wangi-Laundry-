import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/laundry_order.dart';
import '../providers/app_state.dart';
import '../widgets/app_theme.dart';
import '../widgets/format.dart';
import '../widgets/section.dart';
import '../widgets/states.dart';
import '../widgets/wa_actions.dart';
import 'order_detail_screen.dart';
import 'order_form_screen.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  OrderStatus? _filter;
  String _query = '';

  OrderStatus? _nextOf(OrderStatus s) => AppState.nextStatusOf(s);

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

        final list = state.searchOrders(_query, _filter);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Text(
                'Pesanan ${_filter == null ? 'Semua' : _filter!.label}',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: TextField(
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'Cari nama pelanggan...',
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(
                children: [
                  _Pill(
                    label: 'Semua',
                    selected: _filter == null,
                    onTap: () => setState(() => _filter = null),
                  ),
                  const SizedBox(width: 8),
                  for (final s in OrderStatus.values) ...[
                    _Pill(
                      label: s.label,
                      selected: _filter == s,
                      onTap: () =>
                          setState(() => _filter = _filter == s ? null : s),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            Expanded(
              child: list.isEmpty
                  ? EmptyState(
                      title: 'Tidak ada pesanan',
                      subtitle: _filter == null
                          ? 'Belum ada pesanan. Tekan + untuk membuat pesanan.'
                          : 'Tidak ada pesanan berstatus ${_filter!.label}.',
                      actionLabel: 'Buat pesanan',
                      onAction: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const OrderFormScreen(),
                          ),
                        );
                      },
                    )
                  : RefreshIndicator(
                      onRefresh: () => state.loadAll(),
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                        itemCount: list.length,
                        itemBuilder: (context, i) {
                          final o = list[i];
                          final next = _nextOf(o.status);
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: ReceiptCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 44,
                                        height: 44,
                                        decoration: BoxDecoration(
                                          color: AppColors.peach,
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.local_laundry_service_outlined,
                                          color: AppColors.primaryDark,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              o.customerName,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w800,
                                                fontSize: 15,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            MetaRow([
                                              '#${o.id.length > 6 ? o.id.substring(o.id.length - 6) : o.id}',
                                              formatDate(o.createdAt),
                                            ]),
                                          ],
                                        ),
                                      ),
                                      StatusChip(status: o.status),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  const ReceiptDivider(),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'Total',
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: AppColors.inkSoft,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            Text(
                                              formatRupiah(o.price),
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w800,
                                                fontSize: 16,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (_) => OrderDetailScreen(
                                                orderId: o.id,
                                              ),
                                            ),
                                          );
                                        },
                                        child: const Text('Detail'),
                                      ),
                                      const SizedBox(width: 4),
                                      if (next != null)
                                        FilledButton(
                                          style: FilledButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 14,
                                              vertical: 10,
                                            ),
                                          ),
                                          onPressed: () async {
                                            try {
                                              await state.updateOrder(
                                                o.id,
                                                status: next,
                                              );
                                              if (next ==
                                                      OrderStatus.siapDiambil &&
                                                  context.mounted) {
                                                final phone =
                                                    state
                                                        .findCustomer(
                                                          o.customerId,
                                                        )
                                                        ?.phone ??
                                                    '';
                                                await sendReadyWa(
                                                  context,
                                                  o,
                                                  phone,
                                                );
                                              }
                                            } catch (e) {
                                              if (context.mounted) {
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  SnackBar(content: Text('$e')),
                                                );
                                              }
                                            }
                                          },
                                          child: Text(
                                            next == OrderStatus.dicuci
                                                ? 'Cuci'
                                                : next ==
                                                      OrderStatus.siapDiambil
                                                ? 'Siap'
                                                : 'Selesai',
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _Pill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.line,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : AppColors.inkSoft,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
