import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/data/collection_model.dart';

class CollectionsChips extends StatelessWidget {
  final List<CollectionModel> collections;
  const CollectionsChips({super.key, required this.collections});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: collections
          .map(
            (c) => ActionChip(
              backgroundColor: Theme.of(context).colorScheme.surface,
              side: BorderSide(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
              label: Text(c.name, style: Theme.of(context).textTheme.bodySmall),
              onPressed: () {
                context.go(
                  '/products?collectionId=${Uri.encodeComponent(c.id)}',
                );
              },
            ),
          )
          .toList(),
    );
  }
}
