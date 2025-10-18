import 'package:equatable/equatable.dart';

class CollectionModel extends Equatable {
  final String id;
  final String name;

  const CollectionModel({required this.id, required this.name});

  factory CollectionModel.fromMap(Map<String, dynamic> map) {
    return CollectionModel(
      id: map['id'] as String,
      name: map['name'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name};
  }

  @override
  List<Object?> get props => [id, name];
}
