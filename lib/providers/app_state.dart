import 'package:flutter/foundation.dart';

import '../logic/laundry_pricing.dart';
import '../models/customer.dart';
import '../models/laundry_order.dart';
import '../services/storage_service.dart';

/// State management memakai Provider (ChangeNotifier).
class AppState extends ChangeNotifier {
  final StorageService _storage;

  AppState({StorageService? storage}) : _storage = storage ?? StorageService();

  List<Customer> _customers = [];
  List<LaundryOrder> _orders = [];
  bool _isLoading = true;
  String? _errorMessage;

  List<Customer> get customers => List.unmodifiable(_customers);
  List<LaundryOrder> get orders {
    final sorted = List<LaundryOrder>.from(_orders)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List.unmodifiable(sorted);
  }

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadAll() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final loadedCustomers = await _storage.loadCustomers();
      final loadedOrders = await _storage.loadOrders();
      _customers = loadedCustomers;
      _orders = loadedOrders;
    } catch (e) {
      _errorMessage = 'Gagal memuat data: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _persistCustomers() async {
    await _storage.saveCustomers(_customers);
  }

  Future<void> _persistOrders() async {
    await _storage.saveOrders(_orders);
  }

  String _newId(String prefix) {
    return '$prefix${DateTime.now().microsecondsSinceEpoch}';
  }

  // ---------- Pelanggan ----------

  bool isPhoneTaken(String phone, [String? excludeId]) {
    final p = phone.trim();
    return _customers.any((c) => c.phone == p && c.id != excludeId);
  }

  Future<void> addCustomer(String name, String phone) async {
    if (isPhoneTaken(phone)) {
      throw StateError('Nomor sudah dipakai');
    }
    final customer = Customer(
      id: _newId('c'),
      name: name.trim(),
      phone: phone.trim(),
      createdAt: DateTime.now(),
    );
    _customers.add(customer);
    await _persistCustomers();
    notifyListeners();
  }

  Future<void> updateCustomer(String id, String name, String phone) async {
    final index = _customers.indexWhere((e) => e.id == id);
    if (index == -1) return;
    if (isPhoneTaken(phone, id)) {
      throw StateError('Nomor sudah dipakai');
    }
    _customers[index] = _customers[index].copyWith(
      name: name.trim(),
      phone: phone.trim(),
    );
    // Sinkronkan nama pelanggan ke pesanan yang sudah ada.
    for (var i = 0; i < _orders.length; i++) {
      if (_orders[i].customerId == id) {
        _orders[i] = _orders[i].copyWith(customerName: name.trim());
      }
    }
    await _persistCustomers();
    await _persistOrders();
    notifyListeners();
  }

  Future<void> deleteCustomer(String id) async {
    _customers.removeWhere((e) => e.id == id);
    await _persistCustomers();
    notifyListeners();
  }

  Customer? findCustomer(String id) {
    try {
      return _customers.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  // ---------- Pesanan ----------

  Future<LaundryOrder> addOrder({
    required String customerId,
    required double weightKg,
    required ServiceType service,
    String note = '',
  }) async {
    final customer = findCustomer(customerId);
    if (customer == null) {
      throw StateError('Pelanggan tidak ditemukan');
    }
    final order = LaundryOrder.create(
      id: _newId('o'),
      customerId: customer.id,
      customerName: customer.name,
      weightKg: weightKg,
      service: service,
      note: note.trim(),
    );
    _orders.add(order);
    await _persistOrders();
    notifyListeners();
    return order;
  }

  static OrderStatus? nextStatusOf(OrderStatus current) {
    switch (current) {
      case OrderStatus.diterima:
        return OrderStatus.dicuci;
      case OrderStatus.dicuci:
        return OrderStatus.siapDiambil;
      case OrderStatus.siapDiambil:
        return OrderStatus.selesai;
      case OrderStatus.selesai:
        return null;
    }
  }

  Future<void> updateOrder(
    String id, {
    double? weightKg,
    ServiceType? service,
    String? note,
    OrderStatus? status,
    String? customerId,
  }) async {
    final index = _orders.indexWhere((e) => e.id == id);
    if (index == -1) return;
    if (status != null && status != _orders[index].status) {
      final allowed = nextStatusOf(_orders[index].status);
      if (allowed != status) {
        throw StateError('Status hanya bisa maju satu langkah');
      }
    }
    var customerName = _orders[index].customerName;
    var newCustomerId = _orders[index].customerId;
    if (customerId != null && customerId != newCustomerId) {
      final customer = findCustomer(customerId);
      if (customer != null) {
        newCustomerId = customer.id;
        customerName = customer.name;
      }
    }
    _orders[index] = _orders[index].copyWith(
      weightKg: weightKg,
      service: service,
      note: note,
      status: status,
      customerId: newCustomerId,
      customerName: customerName,
    );
    await _persistOrders();
    notifyListeners();
  }

  Future<void> deleteOrder(String id) async {
    _orders.removeWhere((e) => e.id == id);
    await _persistOrders();
    notifyListeners();
  }

  List<LaundryOrder> ordersByStatus(OrderStatus? status) {
    if (status == null) return orders;
    return orders.where((e) => e.status == status).toList();
  }

  List<LaundryOrder> searchOrders(String query, [OrderStatus? status]) {
    final q = query.trim().toLowerCase();
    final base = ordersByStatus(status);
    if (q.isEmpty) return base;
    return base.where((e) => e.customerName.toLowerCase().contains(q)).toList();
  }

  List<LaundryOrder> ordersOfCustomer(String customerId) {
    return orders.where((e) => e.customerId == customerId).toList();
  }

  ({int regulerRevenue, int regulerCount, int expressRevenue, int expressCount})
  breakdownOn(DateTime day) {
    var regulerRevenue = 0;
    var regulerCount = 0;
    var expressRevenue = 0;
    var expressCount = 0;
    for (final o in _orders) {
      if (!isSameDay(o.createdAt, day)) continue;
      if (o.service == ServiceType.reguler) {
        regulerRevenue += o.price;
        regulerCount++;
      } else {
        expressRevenue += o.price;
        expressCount++;
      }
    }
    return (
      regulerRevenue: regulerRevenue,
      regulerCount: regulerCount,
      expressRevenue: expressRevenue,
      expressCount: expressCount,
    );
  }

  // ---------- Laporan ----------

  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  int revenueOn(DateTime day) {
    final prices = _orders
        .where((e) => isSameDay(e.createdAt, day))
        .map((e) => e.price);
    return LaundryPricing.dailyRevenue(prices);
  }

  int countOn(DateTime day) {
    return _orders.where((e) => isSameDay(e.createdAt, day)).length;
  }

  Map<OrderStatus, int> countByStatus() {
    final map = <OrderStatus, int>{for (final s in OrderStatus.values) s: 0};
    for (final o in _orders) {
      map[o.status] = (map[o.status] ?? 0) + 1;
    }
    return map;
  }

  /// Pendapatan 7 hari terakhir termasuk [anchor].
  List<({DateTime day, int revenue, int count})> last7Days({DateTime? anchor}) {
    final base = anchor ?? DateTime.now();
    final result = <({DateTime day, int revenue, int count})>[];
    for (var i = 6; i >= 0; i--) {
      final day = DateTime(
        base.year,
        base.month,
        base.day,
      ).subtract(Duration(days: i));
      result.add((day: day, revenue: revenueOn(day), count: countOn(day)));
    }
    return result;
  }
}
