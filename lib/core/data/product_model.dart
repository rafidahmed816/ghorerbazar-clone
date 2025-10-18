import 'package:equatable/equatable.dart';

class ProductModel extends Equatable {
  final String id;
  final String name;
  final double price;
  final DateTime? dateAdded;
  final String? collectionId;
  final String? imageUrl;

  const ProductModel({
    required this.id,
    required this.name,
    required this.price,
    this.dateAdded,
    this.collectionId,
    this.imageUrl,
  });

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'] as String,
      name: map['name'] as String,
      price: (map['price'] as num).toDouble(),
      dateAdded: map['date_added'] != null
          ? DateTime.parse(map['date_added'] as String)
          : null,
      collectionId: map['collection_id'] as String?,
      imageUrl: map['image_url'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'date_added': dateAdded?.toUtc().toIso8601String(),
      'collection_id': collectionId,
      'image_url': imageUrl,
    };
  }

  @override
  List<Object?> get props => [
    id,
    name,
    price,
    dateAdded,
    collectionId,
    imageUrl,
  ];
}
