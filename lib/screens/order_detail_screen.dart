import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/laundry_order.dart';
import '../providers/app_state.dart';
import '../widgets/app_theme.dart';
import '../widgets/format.dart';
import '../widgets/section.dart';
import '../widgets/wa_actions.dart';
import 'order_form_screen.dart';

class OrderDetailScreen extends StatelessWidget {
  final String orderId;
  const OrderDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail pesanan')),
      body: Consumer<AppState>(
        builder: (context, state, _) {
          LaundryOrder? order;
          try {
            order = state.orders.firstWhere((e) => e.id == orderId);
          } catch (_) {
            order = null;
          }
          if (order == null) {
            return const Center(
              child: Text('Pesanan tidak ditemukan / sudah dihapus.'),
            );
          }
          final o = order;
          final customer = state.findCustomer(o.customerId);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(AppTheme.radius),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            o.customerName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'Estimasi ${formatDay(o.estimatedDone)}',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            formatRupiah(o.price),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        o.status.label,
                        style: const TextStyle(
                          color: AppColors.primaryDark,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              ReceiptCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MetaRow([
                      customer?.phone ?? '-',
                      o.service.label,
                      'Masuk ${formatDate(o.createdAt)}',
                    ]),
                    const SizedBox(height: 12),
                    const ReceiptDivider(),
                    const SizedBox(height: 12),
                    _row('Berat asli', formatKg(o.weightKg)),
                    _row('Berat ditagih', formatKg(o.billedWeightKg)),
                    _row('Harga', formatRupiah(o.price)),
                    _row('Masuk', formatDate(o.createdAt)),
                    _row('Estimasi selesai', formatDay(o.estimatedDone)),
                    if (o.note.isNotEmpty) _row('Catatan', o.note),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const SectionTitle('Status pesanan'),
              const SizedBox(height: 8),
              ReceiptCard(
                child: Column(
                  children: [
                    for (var i = 0; i < OrderStatus.values.length; i++) ...[
                      _TimelineRow(
                        status: OrderStatus.values[i],
                        done: i <= OrderStatus.values.indexOf(o.status),
                        current: OrderStatus.values[i] == o.status,
                        last: i == OrderStatus.values.length - 1,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Builder(
                builder: (context) {
                  final next = AppState.nextStatusOf(o.status);
                  if (next == null) {
                    return const ReceiptCard(
                      child: Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.green),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Pesanan selesai. Tidak ada status berikutnya.',
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  return SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () async {
                        try {
                          await state.updateOrder(o.id, status: next);
                          if (next == OrderStatus.siapDiambil &&
                              context.mounted) {
                            final phone =
                                state.findCustomer(o.customerId)?.phone ?? '';
                            await sendReadyWa(context, o, phone);
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context)
                                .showSnackBar(SnackBar(content: Text('$e')));
                          }
                        }
                      },
                      icon: const Icon(Icons.arrow_forward, size: 20),
                      label: Text('Tandai ${next.label}'),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => OrderFormScreen(orderId: o.id),
                    ),
                  );
                },
                icon: const Icon(Icons.edit, size: 20),
                label: const Text('Ubah pesanan'),
              ),
              const SizedBox(height: 8),
              if (o.status == OrderStatus.diterima)
                OutlinedButton.icon(
                  onPressed: () =>
                      sendNotaWa(context, o, customer?.phone ?? ''),
                  icon: const Icon(Icons.chat_outlined, size: 20),
                  label: const Text('Kirim nota via WhatsApp'),
                ),
              if (o.status == OrderStatus.siapDiambil) ...[
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: () =>
                      sendReadyWa(context, o, customer?.phone ?? ''),
                  icon: const Icon(Icons.notifications_outlined, size: 20),
                  label: const Text('Kirim info siap diambil'),
                ),
              ],
              const SizedBox(height: 8),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFE5484D),
                ),
                onPressed: () => _confirmDelete(context, state, o.id),
                icon: const Icon(Icons.delete_outline, size: 20),
                label: const Text('Hapus pesanan'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: const TextStyle(color: AppColors.inkSoft),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  // NOTE: timeline status hanya visual, perubahan status lewat tombol next.

  Future<void> _confirmDelete(
    BuildContext context,
    AppState state,
    String id,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus pesanan?'),
        content: const Text('Pesanan yang dihapus tidak bisa dikembalikan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await state.deleteOrder(id);
      if (context.mounted) Navigator.of(context).pop();
    }
  }
}

class _TimelineRow extends StatelessWidget {
  final OrderStatus status;
  final bool done;
  final bool current;
  final bool last;
  const _TimelineRow({
    required this.status,
    required this.done,
    required this.current,
    required this.last,
  });

  @override
  Widget build(BuildContext context) {
    final dotColor = done ? AppColors.primary : AppColors.line;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 22,
              height: 22,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: done ? AppColors.peach : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(color: dotColor, width: 2),
              ),
              child: done
                  ? const Icon(
                      Icons.check,
                      size: 13,
                      color: AppColors.primaryDark,
                    )
                  : null,
            ),
            if (!last) Container(width: 2, height: 14, color: AppColors.line),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              status.label,
              style: TextStyle(
                fontWeight: current ? FontWeight.w800 : FontWeight.w500,
                color: done ? AppColors.ink : AppColors.inkSoft,
              ),
            ),
          ),
        ),
        if (current) StatusChip(status: status),
      ],
    );
  }
}
