import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/laundry_order.dart';
import '../providers/app_state.dart';
import '../widgets/format.dart';
import '../widgets/section.dart';
import 'order_detail_screen.dart';

class CustomerHistoryScreen extends StatelessWidget {
  final String customerId;
  const CustomerHistoryScreen({super.key, required this.customerId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat pelanggan')),
      body: Consumer<AppState>(
        builder: (context, state, _) {
          final customer = state.findCustomer(customerId);
          final list = state.ordersOfCustomer(customerId);
          final total = list.fold<int>(0, (a, e) => a + e.price);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ReceiptCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      customer?.name ?? 'Pelanggan dihapus',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      customer?.phone ?? '-',
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    MetaRow(['${list.length} pesanan', formatRupiah(total)]),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const SectionTitle('Pesanan pelanggan ini'),
              const SizedBox(height: 8),
              if (list.isEmpty)
                const ReceiptCard(
                  child: Text('Belum ada pesanan untuk pelanggan ini.'),
                )
              else
                ReceiptCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (var i = 0; i < list.length; i++) ...[
                        InkWell(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    OrderDetailScreen(orderId: list[i].id),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      MetaRow([
                                        formatKg(list[i].billedWeightKg),
                                        list[i].service.label,
                                        formatDate(list[i].createdAt),
                                      ]),
                                      const SizedBox(height: 2),
                                      Text(
                                        formatRupiah(list[i].price),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                StatusChip(status: list[i].status),
                              ],
                            ),
                          ),
                        ),
                        if (i != list.length - 1)
                          const Divider(height: 1, indent: 16, endIndent: 16),
                      ],
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
