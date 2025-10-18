import 'package:flutter/material.dart';

import '../../../../core/data/product_model.dart';
import '../../../products/data/products_repository.dart';
import 'search_result_tile.dart';

class SearchOverlay {
  static OverlayEntry? _entry;

  static void show(
    BuildContext context, {
    required String term,
    required ProductsRepository repo,
  }) {
    hide();
    final overlay = Overlay.of(context);

    _entry = OverlayEntry(
      builder: (context) => _SearchPanel(term: term, repo: repo, onClose: hide),
    );
    overlay.insert(_entry!);
  }

  static void hide() {
    _entry?.remove();
    _entry = null;
  }
}

class _SearchPanel extends StatefulWidget {
  final String term;
  final ProductsRepository repo;
  final VoidCallback onClose;
  const _SearchPanel({
    required this.term,
    required this.repo,
    required this.onClose,
  });

  @override
  State<_SearchPanel> createState() => _SearchPanelState();
}

class _SearchPanelState extends State<_SearchPanel> {
  bool _loading = true;
  List<ProductModel> _results = const [];

  @override
  void initState() {
    super.initState();
    _search();
  }

  Future<void> _search() async {
    setState(() => _loading = true);
    final r = await widget.repo.searchProducts(widget.term);
    if (!mounted) return;
    setState(() {
      _results = r;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    final panelTop = topInset + kToolbarHeight; // just under AppBar
    return Positioned.fill(
      child: IgnorePointer(
        ignoring: false,
        child: Stack(
          children: [
            // Tap-through scrim (transparent) so rest of UI is still visible
            Positioned.fill(child: Container()),

            // Panel
            Positioned(
              left: 16,
              right: 16,
              top: panelTop + 8,
              child: Material(
                elevation: 6,
                borderRadius: BorderRadius.circular(8),
                color: Theme.of(context).colorScheme.surface,
                child: Container(
                  height: 300,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 6,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                "Search results",
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Close',
                              icon: const Icon(Icons.close),
                              onPressed: widget.onClose,
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                      Expanded(
                        child: _loading
                            ? const Center(child: CircularProgressIndicator())
                            : (_results.isEmpty
                                  ? Center(
                                      child: Text(
                                        'No results',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall,
                                      ),
                                    )
                                  : ListView.separated(
                                      padding: const EdgeInsets.all(8),
                                      itemCount: _results.length,
                                      separatorBuilder: (_, __) =>
                                          const Divider(height: 1),
                                      itemBuilder: (context, index) {
                                        final p = _results[index];
                                        return SearchResultTile(product: p);
                                      },
                                    )),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
