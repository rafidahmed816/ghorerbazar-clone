import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/data/collection_model.dart';
import '../../../core/data/product_model.dart';

class ProductsRepository {
  final _client = Supabase.instance.client;

  Future<List<CollectionModel>> getCollections() async {
    try {
      final rows = await _client.from('collections').select();
      return (rows as List)
          .map((e) => CollectionModel.fromMap(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<ProductModel>> getProductsByCollection(
    String collectionId, {
    int? limit,
  }) async {
    try {
      var query = _client
          .from('products')
          .select()
          .eq('collection_id', collectionId)
          .order('date_added', ascending: false);
      if (limit != null) {
        query = query.limit(limit);
      }
      final rows = await query;
      return (rows as List)
          .map((e) => ProductModel.fromMap(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<ProductModel>> searchProducts(String term) async {
    if (term.trim().isEmpty) return [];
    try {
      final rows = await _client
          .from('products')
          .select()
          .ilike('name', '%$term%')
          .order('date_added', ascending: false)
          .limit(50);
      return (rows as List)
          .map((e) => ProductModel.fromMap(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<ProductModel>> getProducts({
    String? collectionId,
    double? minPrice,
    double? maxPrice,
    String orderBy = 'date_added',
    bool ascending = false,
    int? limit,
    int? offset,
  }) async {
    try {
      var query = _client.from('products').select();

      if (collectionId != null && collectionId.isNotEmpty) {
        query = query.eq('collection_id', collectionId);
      }
      if (minPrice != null) {
        query = query.gte('price', minPrice);
      }
      if (maxPrice != null) {
        query = query.lte('price', maxPrice);
      }

      var transformed = query.order(orderBy, ascending: ascending);

      if (limit != null) {
        if (offset != null) {
          final end = offset + limit - 1; // Supabase range is inclusive
          transformed = transformed.range(offset, end);
        } else {
          transformed = transformed.limit(limit);
        }
      }

      final rows = await transformed;
      return (rows as List)
          .map((e) => ProductModel.fromMap(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }
}
