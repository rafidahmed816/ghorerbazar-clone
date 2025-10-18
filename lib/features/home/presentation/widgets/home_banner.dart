import 'package:flutter/material.dart';

class HomeBanner extends StatelessWidget {
  final String imageUrl;
  const HomeBanner({super.key, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: 1066 / 400,
        child: Image.network(
          imageUrl,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            color: Colors.grey.shade200,
            alignment: Alignment.center,
            child: const Text('Banner'),
          ),
        ),
      ),
    );
  }
}
