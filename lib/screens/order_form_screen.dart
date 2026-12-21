import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/laundry_pricing.dart';
import '../providers/app_state.dart';
import '../widgets/app_theme.dart';
import '../widgets/format.dart';
import '../widgets/section.dart';
import '../widgets/wa_actions.dart';

/// Layar 3: Form tambah / ubah pesanan dengan validasi & pratinjau harga.
class OrderFormScreen extends StatefulWidget {
  final String? orderId;
  const OrderFormScreen({super.key, this.orderId});

  @override
  State<OrderFormScreen> createState() => _OrderFormScreenState();
}

class _OrderFormScreenState extends State<OrderFormScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _customerId;
  ServiceType _service = ServiceType.reguler;
  final _weightController = TextEditingController();
  final _noteController = TextEditingController();
  final _customerCtrl = TextEditingController();
  bool _saving = false;
  DateTime? _receivedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _prefill());
    _weightController.addListener(() => setState(() {}));
  }

  void _prefill() {
    if (widget.orderId == null) return;
    final state = context.read<AppState>();
    try {
      final order = state.orders.firstWhere((e) => e.id == widget.orderId);
      final customer = state.findCustomer(order.customerId);
      setState(() {
        _customerId = order.customerId;
        _receivedAt = order.createdAt;
        _customerCtrl.text = customer == null
            ? order.customerName
            : '${customer.name} (${customer.phone})';
        _service = order.service;
        _weightController.text = order.weightKg.toString();
        _noteController.text = order.note;
      });
    } catch (_) {}
  }

  @override
  void dispose() {
    _weightController.dispose();
    _noteController.dispose();
    _customerCtrl.dispose();
    super.dispose();
  }

  double? get _parsedWeight =>
      double.tryParse(_weightController.text.replaceAll(',', '.'));

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.orderId != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Ubah pesanan' : 'Pesanan baru')),
      body: Consumer<AppState>(
        builder: (context, state, _) {
          if (widget.orderId == null && state.customers.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Belum ada pelanggan.\nTambahkan pelanggan dulu di tab Pelanggan.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          final customerMissing =
              _customerId != null && state.findCustomer(_customerId!) == null;

          int? previewPrice;
          double? previewBilled;
          DateTime? previewDone;
          final w = _parsedWeight;
          if (w != null && w > 0) {
            try {
              previewBilled = LaundryPricing.billedWeight(w);
              previewPrice = LaundryPricing.calculatePrice(
                weightKg: w,
                service: _service,
              );
              previewDone = LaundryPricing.estimateDone(
                received: _receivedAt ?? DateTime.now(),
                service: _service,
              );
            } catch (_) {}
          }

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextFormField(
                  controller: _customerCtrl,
                  readOnly: true,
                  onTap: () => _pickCustomer(state),
                  decoration: InputDecoration(
                    labelText: 'Pelanggan',
                    hintText: 'Pilih pelanggan',
                    helperText: customerMissing
                        ? 'Pelanggan sudah dihapus. Nama pada pesanan tetap dipakai.'
                        : null,
                    suffixIcon: const Icon(Icons.keyboard_arrow_down),
                  ),
                  validator: (v) => _customerId == null
                      ? 'Pilih pelanggan terlebih dahulu'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _weightController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Berat cucian (kg)',
                    hintText: 'Contoh: 2,3',
                    border: OutlineInputBorder(),
                    helperText: 'Dibulatkan ke atas per 0,5 kg, minimal 2 kg',
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Berat wajib diisi';
                    }
                    final parsed = double.tryParse(
                      v.trim().replaceAll(',', '.'),
                    );
                    if (parsed == null) {
                      return 'Berat harus berupa angka';
                    }
                    if (parsed <= 0) {
                      return 'Berat harus lebih dari 0';
                    }
                    if (parsed > 100) {
                      return 'Berat maksimal 100 kg';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                const SectionTitle('Jenis layanan'),
                const SizedBox(height: 8),
                _ServiceOption(
                  selected: _service == ServiceType.reguler,
                  icon: Icons.wash_outlined,
                  title: 'Reguler',
                  subtitle: 'Rp7.000/kg, selesai 2 hari',
                  onTap: () => setState(() => _service = ServiceType.reguler),
                ),
                const SizedBox(height: 8),
                _ServiceOption(
                  selected: _service == ServiceType.express,
                  icon: Icons.bolt_outlined,
                  title: 'Express',
                  subtitle: '1,5x tarif, selesai 1 hari',
                  onTap: () => setState(() => _service = ServiceType.express),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _noteController,
                  decoration: const InputDecoration(
                    labelText: 'Catatan (opsional)',
                    hintText: 'Contoh: kaos putih pisah',
                    alignLabelWithHint: true,
                  ),
                  maxLines: 3,
                  minLines: 2,
                  textInputAction: TextInputAction.done,
                  validator: (v) {
                    if (v != null && v.length > 200) {
                      return 'Catatan maksimal 200 karakter';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(AppTheme.radius),
                  ),
                  child: previewPrice == null
                      ? const Text(
                          'Isi berat yang valid untuk melihat pratinjau harga.',
                          style: TextStyle(color: Colors.white70),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Ditagih ${formatKg(previewBilled!)}',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              formatRupiah(previewPrice),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                              ),
                            ),
                            if (previewDone != null)
                              Text(
                                'Estimasi selesai ${formatDay(previewDone)}',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                              ),
                          ],
                        ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _saving ? null : () => _save(state),
                  child: Text(
                    _saving
                        ? 'Menyimpan...'
                        : (isEdit ? 'Simpan perubahan' : 'Simpan pesanan'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _pickCustomer(AppState state) async {
    var query = '';
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheet) {
            final list = state.customers
                .where(
                  (c) =>
                      query.isEmpty ||
                      c.name.toLowerCase().contains(query.toLowerCase()) ||
                      c.phone.contains(query),
                )
                .toList();
            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.7,
              minChildSize: 0.4,
              maxChildSize: 0.92,
              builder: (_, controller) {
                return Container(
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                  child: Column(
                    children: [
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.line,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Pilih pelanggan',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.search),
                          hintText: 'Cari nama / HP...',
                        ),
                        onChanged: (v) => setSheet(() => query = v),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: list.isEmpty
                            ? const Center(
                                child: Text('Tidak cocok dengan pencarian.'),
                              )
                            : ListView.separated(
                                controller: controller,
                                itemCount: list.length,
                                separatorBuilder: (_, _) =>
                                    const Divider(height: 1),
                                itemBuilder: (_, i) {
                                  final c = list[i];
                                  final selected = c.id == _customerId;
                                  return InkWell(
                                    borderRadius: BorderRadius.circular(14),
                                    onTap: () => Navigator.of(ctx).pop(c.id),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 10,
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 42,
                                            height: 42,
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                              color: selected
                                                  ? AppColors.peach
                                                  : AppColors.paper,
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                            ),
                                            child: Text(
                                              c.name.isEmpty
                                                  ? '?'
                                                  : c.name[0].toUpperCase(),
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w800,
                                                fontSize: 17,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  c.name,
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                                Text(
                                                  c.phone,
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    color: AppColors.inkSoft,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          if (selected)
                                            const Icon(
                                              Icons.check_circle,
                                              color: AppColors.primary,
                                            ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
    if (picked != null) {
      final c = state.findCustomer(picked);
      setState(() {
        _customerId = picked;
        _customerCtrl.text = c == null ? '' : '${c.name} (${c.phone})';
      });
    }
  }

  Future<void> _save(AppState state) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final weight = _parsedWeight!;
      if (widget.orderId == null) {
        final created = await state.addOrder(
          customerId: _customerId!,
          weightKg: weight,
          service: _service,
          note: _noteController.text,
        );
        final phone = state.findCustomer(created.customerId)?.phone ?? '';
        if (mounted) Navigator.of(context).pop();
        if (mounted) await sendNotaWa(context, created, phone);
      } else {
        await state.updateOrder(
          widget.orderId!,
          weightKg: weight,
          service: _service,
          note: _noteController.text,
          customerId: _customerId,
        );
        if (mounted) Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Gagal menyimpan: $e')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

class _ServiceOption extends StatelessWidget {
  final bool selected;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _ServiceOption({
    required this.selected,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppTheme.radius),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.line,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: selected ? AppColors.peach : AppColors.paper,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                icon,
                color: selected ? AppColors.primaryDark : AppColors.inkSoft,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.inkSoft,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? AppColors.primary : Colors.transparent,
                border: Border.all(
                  color: selected ? AppColors.primary : AppColors.line,
                  width: 2,
                ),
              ),
              child: selected
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
