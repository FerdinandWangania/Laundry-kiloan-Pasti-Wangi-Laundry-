import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/laundry_pricing.dart';
import '../providers/app_state.dart';
import '../widgets/app_theme.dart';
import '../widgets/section.dart';
import '../widgets/states.dart';
import 'customer_history_screen.dart';

/// Layar 5: Data pelanggan (CRUD + validasi).
class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  String _query = '';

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
        final list =
            state.customers
                .where(
                  (c) =>
                      _query.isEmpty ||
                      c.name.toLowerCase().contains(_query.toLowerCase()) ||
                      c.phone.contains(_query),
                )
                .toList()
              ..sort((a, b) => a.name.compareTo(b.name));

        return Scaffold(
          backgroundColor: AppColors.paper,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.search),
                          hintText: 'Cari nama / HP...',
                        ),
                        onChanged: (v) => setState(() => _query = v),
                      ),
                    ),
                    if (list.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.peach,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          '${list.length}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: list.isEmpty
                    ? EmptyState(
                        title: 'Belum ada pelanggan',
                        subtitle: _query.isEmpty
                            ? 'Tambahkan pelanggan pertama dengan tombol +.'
                            : 'Tidak cocok dengan pencarian "$_query".',
                        icon: Icons.people_outline,
                        actionLabel: 'Tambah pelanggan',
                        onAction: () => _showForm(context, null),
                      )
                    : RefreshIndicator(
                        onRefresh: () => state.loadAll(),
                        child: ListView(
                          padding: const EdgeInsets.all(16),
                          children: [
                            ReceiptCard(
                              padding: EdgeInsets.zero,
                              child: Column(
                                children: [
                                  for (var i = 0; i < list.length; i++) ...[
                                    _CustomerTile(
                                      name: list[i].name,
                                      phone: list[i].phone,
                                      orderCount: state.orders
                                          .where(
                                            (o) => o.customerId == list[i].id,
                                          )
                                          .length,
                                      onTap: () => Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => CustomerHistoryScreen(
                                            customerId: list[i].id,
                                          ),
                                        ),
                                      ),
                                      onEdit: () =>
                                          _showForm(context, list[i].id),
                                      onDelete: () => _confirmDelete(
                                        context,
                                        list[i].id,
                                        list[i].name,
                                      ),
                                    ),
                                    if (i != list.length - 1)
                                      const Divider(
                                        height: 1,
                                        indent: 16,
                                        endIndent: 16,
                                      ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showForm(context, null),
            tooltip: 'Tambah pelanggan',
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }

  Future<void> _showForm(BuildContext context, String? customerId) async {
    final state = context.read<AppState>();
    final existing = customerId == null ? null : state.findCustomer(customerId);
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
    final formKey = GlobalKey<FormState>();

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'Pelanggan baru' : 'Ubah pelanggan'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nama',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Nama wajib diisi';
                  }
                  if (v.trim().length < 3) {
                    return 'Nama minimal 3 huruf';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Nomor HP',
                  hintText: 'Contoh: 08123456789',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Nomor HP wajib diisi';
                  }
                  if (!LaundryPricing.isValidPhone(v.trim())) {
                    return 'Nomor HP 9–15 digit angka';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.of(ctx).pop(true);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (saved == true && context.mounted) {
      try {
        if (existing == null) {
          await state.addCustomer(nameCtrl.text, phoneCtrl.text);
        } else {
          await state.updateCustomer(
            existing.id,
            nameCtrl.text,
            phoneCtrl.text,
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('$e')));
        }
      }
    }
    nameCtrl.dispose();
    phoneCtrl.dispose();
  }

  Future<void> _confirmDelete(
    BuildContext context,
    String id,
    String name,
  ) async {
    final state = context.read<AppState>();
    final hasOrders = state.orders.any((o) => o.customerId == id);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus pelanggan?'),
        content: Text(
          hasOrders
              ? '"$name" punya riwayat pesanan. Pelanggan dihapus, riwayat pesanan tetap tersimpan dengan nama terakhir.'
              : 'Hapus "$name"?',
        ),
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
      await state.deleteCustomer(id);
    }
  }
}

class _CustomerTile extends StatelessWidget {
  final String name;
  final String phone;
  final int orderCount;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  const _CustomerTile({
    required this.name,
    required this.phone,
    required this.orderCount,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.paper,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                name.isEmpty ? '?' : name[0].toUpperCase(),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  MetaRow([phone, '$orderCount pesanan']),
                ],
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (v) {
                if (v == 'edit') onEdit();
                if (v == 'delete') onDelete();
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('Ubah')),
                PopupMenuItem(value: 'delete', child: Text('Hapus')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
