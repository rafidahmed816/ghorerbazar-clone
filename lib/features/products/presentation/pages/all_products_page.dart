import 'package:flutter/material.dart';

import '../../../../core/data/collection_model.dart';
import '../../../../core/data/product_model.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../home/presentation/widgets/product_card.dart';
import '../../data/products_repository.dart';

class AllProductsPage extends StatefulWidget {
  final String? initialCollectionId;
  const AllProductsPage({super.key, this.initialCollectionId});

  @override
  State<AllProductsPage> createState() => _AllProductsPageState();
}

enum ProductSort { newest, priceAsc, priceDesc, nameAsc }

class _AllProductsPageState extends State<AllProductsPage> {
  final _repo = ProductsRepository();

  bool _loading = true;
  List<ProductModel> _products = [];
  List<CollectionModel> _collections = [];

  // Filters
  String? _selectedCollectionId;
  final _minPriceCtrl = TextEditingController();
  final _maxPriceCtrl = TextEditingController();
  ProductSort _sort = ProductSort.newest;

  @override
  void initState() {
    super.initState();
    _selectedCollectionId = widget.initialCollectionId;
    _loadInitial();
  }

  @override
  void dispose() {
    _minPriceCtrl.dispose();
    _maxPriceCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadInitial() async {
    setState(() => _loading = true);
    final cols = await _repo.getCollections();
    final (orderBy, asc) = _orderFromSort(_sort);
    final prods = await _repo.getProducts(
      collectionId: _selectedCollectionId,
      orderBy: orderBy,
      ascending: asc,
    );
    if (!mounted) return;
    setState(() {
      _collections = cols;
      _products = prods;
      _loading = false;
    });
  }

  Future<void> _applyFilters() async {
    setState(() => _loading = true);
    double? minP;
    double? maxP;
    if (_minPriceCtrl.text.trim().isNotEmpty) {
      minP = double.tryParse(_minPriceCtrl.text.trim());
    }
    if (_maxPriceCtrl.text.trim().isNotEmpty) {
      maxP = double.tryParse(_maxPriceCtrl.text.trim());
    }
    final (orderBy, asc) = _orderFromSort(_sort);
    final prods = await _repo.getProducts(
      collectionId: _selectedCollectionId,
      minPrice: minP,
      maxPrice: maxP,
      orderBy: orderBy,
      ascending: asc,
    );
    if (!mounted) return;
    setState(() {
      _products = prods;
      _loading = false;
    });
  }

  (String orderBy, bool ascending) _orderFromSort(ProductSort sort) {
    switch (sort) {
      case ProductSort.priceAsc:
        return ('price', true);
      case ProductSort.priceDesc:
        return ('price', false);
      case ProductSort.nameAsc:
        return ('name', true);
      case ProductSort.newest:
        return ('date_added', false);
    }
  }

  void _clearFilters() {
    setState(() {
      _selectedCollectionId = null;
      _minPriceCtrl.clear();
      _maxPriceCtrl.clear();
      _sort = ProductSort.newest;
    });
    _applyFilters();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kPrimaryColor,
        title: const Text(
          'All Products',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _FiltersBar(
                  collections: _collections,
                  selectedCollectionId: _selectedCollectionId,
                  onCollectionChanged: (id) {
                    setState(() => _selectedCollectionId = id);
                    _applyFilters();
                  },
                  minPriceCtrl: _minPriceCtrl,
                  maxPriceCtrl: _maxPriceCtrl,
                  sort: _sort,
                  onSortChanged: (s) {
                    setState(() => _sort = s);
                    _applyFilters();
                  },
                  onClear: _clearFilters,
                  onApply: _applyFilters,
                ),
                const Divider(height: 1),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _applyFilters,
                    child: _products.isEmpty
                        ? const Center(child: Text('No products found'))
                        : GridView.builder(
                            padding: const EdgeInsets.all(16),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  mainAxisSpacing: 12,
                                  crossAxisSpacing: 12,
                                  childAspectRatio: 0.58,
                                ),
                            itemCount: _products.length,
                            itemBuilder: (context, index) {
                              return ProductCard(product: _products[index]);
                            },
                          ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _FiltersBar extends StatelessWidget {
  final List<CollectionModel> collections;
  final String? selectedCollectionId;
  final void Function(String? id) onCollectionChanged;
  final TextEditingController minPriceCtrl;
  final TextEditingController maxPriceCtrl;
  final ProductSort sort;
  final void Function(ProductSort sort) onSortChanged;
  final VoidCallback onApply;
  final VoidCallback onClear;

  const _FiltersBar({
    required this.collections,
    required this.selectedCollectionId,
    required this.onCollectionChanged,
    required this.minPriceCtrl,
    required this.maxPriceCtrl,
    required this.sort,
    required this.onSortChanged,
    required this.onApply,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final narrow = constraints.maxWidth < 360;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (narrow) ...[
                DropdownButtonFormField<String?>(
                  value: selectedCollectionId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Collection',
                    isDense: true,
                  ),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text(
                        'All collections',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    ...collections.map(
                      (c) => DropdownMenuItem<String?>(
                        value: c.id,
                        child: Text(c.name, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                  ],
                  onChanged: onCollectionChanged,
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<ProductSort>(
                  value: sort,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Sort by',
                    isDense: true,
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: ProductSort.newest,
                      child: Text('Newest', overflow: TextOverflow.ellipsis),
                    ),
                    DropdownMenuItem(
                      value: ProductSort.priceAsc,
                      child: Text(
                        'Price: Low to High',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    DropdownMenuItem(
                      value: ProductSort.priceDesc,
                      child: Text(
                        'Price: High to Low',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    DropdownMenuItem(
                      value: ProductSort.nameAsc,
                      child: Text('Name: A-Z', overflow: TextOverflow.ellipsis),
                    ),
                  ],
                  onChanged: (v) {
                    if (v != null) onSortChanged(v);
                  },
                ),
              ] else ...[
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String?>(
                        value: selectedCollectionId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Collection',
                          isDense: true,
                        ),
                        items: [
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text(
                              'All collections',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          ...collections.map(
                            (c) => DropdownMenuItem<String?>(
                              value: c.id,
                              child: Text(
                                c.name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                        onChanged: onCollectionChanged,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<ProductSort>(
                        value: sort,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Sort by',
                          isDense: true,
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: ProductSort.newest,
                            child: Text(
                              'Newest',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          DropdownMenuItem(
                            value: ProductSort.priceAsc,
                            child: Text(
                              'Price: Low to High',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          DropdownMenuItem(
                            value: ProductSort.priceDesc,
                            child: Text(
                              'Price: High to Low',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          DropdownMenuItem(
                            value: ProductSort.nameAsc,
                            child: Text(
                              'Name: A-Z',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                        onChanged: (v) {
                          if (v != null) onSortChanged(v);
                        },
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 8),
              if (narrow) ...[
                TextField(
                  controller: minPriceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Min price',
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: maxPriceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Max price',
                    isDense: true,
                  ),
                ),
              ] else ...[
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: minPriceCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Min price',
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: maxPriceCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Max price',
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ElevatedButton(
                    onPressed: onApply,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kPrimaryColor,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Apply'),
                  ),
                  TextButton(onPressed: onClear, child: const Text('Clear')),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
