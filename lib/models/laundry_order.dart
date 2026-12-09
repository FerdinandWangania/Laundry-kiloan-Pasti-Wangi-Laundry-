import '../logic/laundry_pricing.dart';

/// Status pesanan sesuai spesifikasi UAS.
enum OrderStatus { diterima, dicuci, siapDiambil, selesai }

extension OrderStatusX on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.diterima:
        return 'Diterima';
      case OrderStatus.dicuci:
        return 'Dicuci';
      case OrderStatus.siapDiambil:
        return 'Siap Diambil';
      case OrderStatus.selesai:
        return 'Selesai';
    }
  }

  static OrderStatus fromName(String name) {
    return OrderStatus.values.firstWhere(
      (e) => e.name == name,
      orElse: () => OrderStatus.diterima,
    );
  }
}

extension ServiceTypeX on ServiceType {
  String get label {
    switch (this) {
      case ServiceType.reguler:
        return 'Reguler';
      case ServiceType.express:
        return 'Express';
    }
  }

  static ServiceType fromName(String name) {
    return ServiceType.values.firstWhere(
      (e) => e.name == name,
      orElse: () => ServiceType.reguler,
    );
  }
}

/// Model pesanan laundry kiloan.
class LaundryOrder {
  final String id;
  final String customerId;
  final String customerName;
  final double weightKg;
  final double billedWeightKg;
  final int price;
  final ServiceType service;
  final String note;
  final OrderStatus status;
  final DateTime createdAt;
  final DateTime estimatedDone;

  const LaundryOrder({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.weightKg,
    required this.billedWeightKg,
    required this.price,
    required this.service,
    required this.note,
    required this.status,
    required this.createdAt,
    required this.estimatedDone,
  });

  /// Membuat pesanan baru dengan harga & estimasi dihitung otomatis.
  factory LaundryOrder.create({
    required String id,
    required String customerId,
    required String customerName,
    required double weightKg,
    required ServiceType service,
    String note = '',
    DateTime? createdAt,
  }) {
    final now = createdAt ?? DateTime.now();
    final billed = LaundryPricing.billedWeight(weightKg);
    final price = LaundryPricing.calculatePrice(
      weightKg: weightKg,
      service: service,
    );
    final done = LaundryPricing.estimateDone(received: now, service: service);
    return LaundryOrder(
      id: id,
      customerId: customerId,
      customerName: customerName,
      weightKg: weightKg,
      billedWeightKg: billed,
      price: price,
      service: service,
      note: note,
      status: OrderStatus.diterima,
      createdAt: now,
      estimatedDone: done,
    );
  }

  LaundryOrder copyWith({
    double? weightKg,
    ServiceType? service,
    String? note,
    OrderStatus? status,
    String? customerName,
    String? customerId,
  }) {
    final newWeight = weightKg ?? this.weightKg;
    final newService = service ?? this.service;
    final recalculated = (weightKg != null || service != null);
    final newBilled = recalculated
        ? LaundryPricing.billedWeight(newWeight)
        : billedWeightKg;
    final newPrice = recalculated
        ? LaundryPricing.calculatePrice(
            weightKg: newWeight,
            service: newService,
          )
        : price;
    final newEstimated = recalculated
        ? LaundryPricing.estimateDone(received: createdAt, service: newService)
        : estimatedDone;
    return LaundryOrder(
      id: id,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      weightKg: newWeight,
      billedWeightKg: newBilled,
      price: newPrice,
      service: newService,
      note: note ?? this.note,
      status: status ?? this.status,
      createdAt: createdAt,
      estimatedDone: newEstimated,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'customerId': customerId,
      'customerName': customerName,
      'weightKg': weightKg,
      'billedWeightKg': billedWeightKg,
      'price': price,
      'service': service.name,
      'note': note,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'estimatedDone': estimatedDone.toIso8601String(),
    };
  }

  factory LaundryOrder.fromMap(Map<String, dynamic> map) {
    return LaundryOrder(
      id: map['id'] as String,
      customerId: map['customerId'] as String,
      customerName: map['customerName'] as String? ?? '',
      weightKg: (map['weightKg'] as num).toDouble(),
      billedWeightKg: (map['billedWeightKg'] as num).toDouble(),
      price: (map['price'] as num).toInt(),
      service: ServiceTypeX.fromName(map['service'] as String? ?? 'reguler'),
      note: map['note'] as String? ?? '',
      status: OrderStatusX.fromName(map['status'] as String? ?? 'diterima'),
      createdAt: DateTime.parse(map['createdAt'] as String),
      estimatedDone: DateTime.parse(map['estimatedDone'] as String),
    );
  }
}
