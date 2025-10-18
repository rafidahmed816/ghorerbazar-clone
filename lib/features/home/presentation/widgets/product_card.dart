import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/product_model.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency.dart';
import '../../../../core/widgets/toast.dart';
import '../../../cart/presentation/providers/cart_provider.dart';

class ProductCard extends ConsumerWidget {
  final ProductModel product;
  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      // No rounded corners per requirement
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ProductImage(imageUrl: product.imageUrl),
            const SizedBox(height: 8),
            _ProductName(name: product.name),
            const SizedBox(height: 6),
            _ProductPrice(price: product.price),
            const Spacer(),
            _QuickAdd(
              onPressed: () {
                ref.read(cartProvider.notifier).addProduct(product);
                showToast(context, 'Added to cart', success: true);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductImage extends StatelessWidget {
  final String? imageUrl;
  const _ProductImage({this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: (imageUrl != null && imageUrl!.isNotEmpty)
          ? Image.network(imageUrl!, fit: BoxFit.cover)
          : Container(
              color: Colors.grey.shade200,
              child: const Icon(Icons.image, size: 36),
            ),
    );
  }
}

class _ProductName extends StatelessWidget {
  final String name;
  const _ProductName({required this.name});

  @override
  Widget build(BuildContext context) {
    return Text(
      name,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context)
          .textTheme
          .bodySmall // reduced size a little
          ?.copyWith(fontWeight: FontWeight.w600),
    );
  }
}

class _ProductPrice extends StatelessWidget {
  final double price;
  const _ProductPrice({required this.price});

  @override
  Widget build(BuildContext context) {
    return Text(
      formatTaka(price).replaceFirst('Tk', '৳'),
      textAlign: TextAlign.center,
      style: Theme.of(context)
          .textTheme
          .bodyMedium // slightly smaller than before
          ?.copyWith(color: Colors.black87, fontWeight: FontWeight.w700),
    );
  }
}

class _QuickAdd extends StatelessWidget {
  final VoidCallback onPressed;
  const _QuickAdd({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: kPrimaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 10),
          minimumSize: const Size.fromHeight(40),
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        ),
        onPressed: onPressed,
        child: const Text('Quick add'),
      ),
    );
  }
}
