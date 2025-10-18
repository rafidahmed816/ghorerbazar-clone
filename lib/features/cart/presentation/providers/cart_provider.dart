import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/product_model.dart';
import '../../data/cart_item.dart';

class CartNotifier extends Notifier<List<CartItem>> {
  @override
  List<CartItem> build() => const [];

  void addProduct(ProductModel product, {int quantity = 1}) {
    final idx = state.indexWhere((e) => e.productId == product.id);
    if (idx == -1) {
      state = [...state, CartItem.fromProduct(product, quantity: quantity)];
    } else {
      final updated = state[idx].copyWith(
        quantity: state[idx].quantity + quantity,
      );
      state = [...state.sublist(0, idx), updated, ...state.sublist(idx + 1)];
    }
  }

  void increment(String productId) {
    final idx = state.indexWhere((e) => e.productId == productId);
    if (idx == -1) return;
    final updated = state[idx].copyWith(quantity: state[idx].quantity + 1);
    state = [...state..removeAt(idx)]..insert(idx, updated);
  }

  void decrement(String productId) {
    final idx = state.indexWhere((e) => e.productId == productId);
    if (idx == -1) return;
    final q = state[idx].quantity - 1;
    if (q <= 0) {
      remove(productId);
    } else {
      final updated = state[idx].copyWith(quantity: q);
      state = [...state..removeAt(idx)]..insert(idx, updated);
    }
  }

  void remove(String productId) {
    state = state
        .where((e) => e.productId != productId)
        .toList(growable: false);
  }

  void clear() => state = const [];

  int itemCount() => state.fold(0, (sum, e) => sum + e.quantity);
  double totalPrice() => state.fold(0.0, (sum, e) => sum + e.lineTotal);
}

final cartProvider = NotifierProvider<CartNotifier, List<CartItem>>(
  CartNotifier.new,
);
