import 'package:flutter_test/flutter_test.dart';
import 'package:laundry_kiloan/logic/laundry_pricing.dart';
import 'package:laundry_kiloan/providers/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('nama pelanggan di pesanan lama tidak ikut berubah', () async {
    final state = AppState();
    await state.addCustomer('Budi', '08123456789');
    final customer = state.customers.first;
    await state.addOrder(
      customerId: customer.id,
      weightKg: 2,
      service: ServiceType.reguler,
    );

    await state.updateCustomer(customer.id, 'Budi Santoso', '08123456789');

    expect(state.customers.first.name, 'Budi Santoso');
    expect(state.orders.first.customerName, 'Budi');
  });

  test('pesanan pelanggan terhapus tetap bisa diubah', () async {
    final state = AppState();
    await state.addCustomer('Sinta', '08123456780');
    final customer = state.customers.first;
    final order = await state.addOrder(
      customerId: customer.id,
      weightKg: 2,
      service: ServiceType.reguler,
    );

    await state.deleteCustomer(customer.id);
    await state.updateOrder(order.id, weightKg: 3, customerId: customer.id);

    final updated = state.orders.first;
    expect(updated.customerName, 'Sinta');
    expect(updated.customerId, customer.id);
    expect(updated.price, 21000);
  });
}
