import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ghorerbazar_clone/core/theme/app_theme.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/data/collection_model.dart';
import '../../../../core/data/product_model.dart';
import '../../../../core/widgets/toast.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../../products/data/products_repository.dart';
import '../widgets/collections_chips.dart';
import '../widgets/home_banner.dart';
import '../widgets/products_grid.dart';
import '../widgets/search_overlay.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _repo = ProductsRepository();
  final _searchCtrl = TextEditingController();
  bool _loading = true;
  List<CollectionModel> _collections = [];
  Map<String, List<ProductModel>> _collectionSamples = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final cols = await _repo.getCollections();
    final samples = <String, List<ProductModel>>{};
    for (final c in cols) {
      samples[c.id] = await _repo.getProductsByCollection(c.id, limit: 2);
    }
    if (!mounted) return;
    setState(() {
      _collections = cols;
      _collectionSamples = samples;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearch() async {
    final term = _searchCtrl.text.trim();
    if (term.isEmpty) {
      showToast(context, 'Type something to search', success: false);
      return;
    }
    SearchOverlay.show(context, term: term, repo: _repo);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: SizedBox(
          height: 42,
          child: TextField(
            controller: _searchCtrl,
            decoration: InputDecoration(
              hintText: 'Search products',
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              suffixIcon: IconButton(
                icon: const Icon(Icons.search),
                onPressed: _onSearch,
              ),
              filled: true,
              fillColor: Colors.white,
              enabledBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: Color.fromARGB(255, 50, 50, 50)),
                borderRadius: BorderRadius.circular(4),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: Color.fromARGB(255, 38, 36, 36)),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _onSearch(),
          ),
        ),
        backgroundColor: kPrimaryColor,
        actions: [
          Consumer(
            builder: (context, ref, _) {
              final count = ref
                  .watch(cartProvider)
                  .fold<int>(0, (s, e) => s + e.quantity);
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  IconButton(
                    tooltip: 'Cart',
                    onPressed: () => context.go('/cart'),
                    icon: const Icon(Icons.shopping_cart_outlined),
                  ),
                  if (count > 0)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.redAccent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '$count',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
        centerTitle: false,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Search results now appear as an overlay under the AppBar
                  // Banner
                  const HomeBanner(
                    imageUrl:
                        'https://ghorerbazar.com/cdn/shop/files/web-Banner.jpg?v=1756728692&width=1066',
                  ),
                  const SizedBox(height: 16),

                  // All products section (2 from each collection)
                  Text(
                    'All products',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ..._collections.map((c) {
                    final items = _collectionSamples[c.id] ?? [];
                    if (items.isEmpty) return const SizedBox.shrink();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          c.name,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        ProductsGrid(products: items),
                        const SizedBox(height: 12),
                      ],
                    );
                  }),

                  const SizedBox(height: 8),
                  // Collections section
                  Text(
                    'Collections',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  CollectionsChips(collections: _collections),
                ],
              ),
            ),
    );
  }
}
