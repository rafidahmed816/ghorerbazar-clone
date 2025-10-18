import '../../../core/data/product_model.dart';

class CartItem {
  final String productId;
  final String name;
  final double price;
  final String? imageUrl;
  final int quantity;

  const CartItem({
    required this.productId,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.quantity,
  });

  double get lineTotal => price * quantity;

  CartItem copyWith({int? quantity}) => CartItem(
        productId: productId,
        name: name,
        price: price,
        imageUrl: imageUrl,
        quantity: quantity ?? this.quantity,
      );

  factory CartItem.fromProduct(ProductModel p, {int quantity = 1}) => CartItem(
        productId: p.id,
        name: p.name,
        price: p.price,
        imageUrl: p.imageUrl,
        quantity: quantity,
      );
}
