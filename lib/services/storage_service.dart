import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/customer.dart';
import '../models/laundry_order.dart';

/// Penyimpanan lokal memakai shared_preferences (diizinkan untuk data kecil).
class StorageService {
  static const String _customersKey = 'laundry_customers_v1';
  static const String _ordersKey = 'laundry_orders_v1';

  Future<List<Customer>> loadCustomers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_customersKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => Customer.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveCustomers(List<Customer> customers) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(customers.map((e) => e.toMap()).toList());
    await prefs.setString(_customersKey, raw);
  }

  Future<List<LaundryOrder>> loadOrders() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_ordersKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => LaundryOrder.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveOrders(List<LaundryOrder> orders) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(orders.map((e) => e.toMap()).toList());
    await prefs.setString(_ordersKey, raw);
  }
}
