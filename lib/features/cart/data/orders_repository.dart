import 'package:supabase_flutter/supabase_flutter.dart';

import 'cart_item.dart';

class OrdersRepository {
  final supabase = Supabase.instance.client;

  Future<void> createOrder({
    required String userId,
    required List<CartItem> items,
  }) async {
    if (items.isEmpty) return;
    final total = items.fold<double>(0.0, (s, e) => s + e.lineTotal);

    final orderRes = await supabase
        .from('orders')
        .insert({'user_id': userId, 'total_price': total})
        .select('id')
        .single();

    final orderId = orderRes['id'] as String;

    final rows = items
        .map(
          (e) => {
            'order_id': orderId,
            'product_id': e.productId,
            'quantity': e.quantity,
            'unit_price': e.price,
          },
        )
        .toList();
    await supabase.from('order_items').insert(rows);
  }

  Future<void> createOrderWithAddress({
    required String userId,
    required List<CartItem> items,
    required Map<String, String> deliveryAddress,
    required String paymentMethod,
  }) async {
    if (items.isEmpty) return;
    final total = items.fold<double>(0.0, (s, e) => s + e.lineTotal);

    final orderRes = await supabase
        .from('orders')
        .insert({
          'user_id': userId,
          'total_price': total,
          'delivery_name': deliveryAddress['name'],
          'delivery_phone': deliveryAddress['phone'],
          'delivery_address': deliveryAddress['address'],
          'delivery_city': deliveryAddress['city'],
          'delivery_zip_code': deliveryAddress['zip_code'],
          'payment_method': paymentMethod,
        })
        .select('id')
        .single();

    final orderId = orderRes['id'] as String;

    final rows = items
        .map(
          (e) => {
            'order_id': orderId,
            'product_id': e.productId,
            'quantity': e.quantity,
            'unit_price': e.price,
          },
        )
        .toList();
    await supabase.from('order_items').insert(rows);
  }
}
