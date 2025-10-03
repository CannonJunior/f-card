import 'dart:convert';

/// Represents a game card with data loaded from JSON
class CardModel {
  final String id;
  final String name;
  final String description;
  final int cost;
  final String type;
  final Map<String, dynamic> attributes;
  final String imageAsset;

  CardModel({
    required this.id,
    required this.name,
    required this.description,
    this.cost = 0,
    this.type = 'basic',
    this.attributes = const {},
    this.imageAsset = '',
  });

  /// Create a CardModel from JSON data
  factory CardModel.fromJson(Map<String, dynamic> json) {
    return CardModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      cost: json['cost'] as int? ?? 0,
      type: json['type'] as String? ?? 'basic',
      attributes: json['attributes'] as Map<String, dynamic>? ?? {},
      imageAsset: json['imageAsset'] as String? ?? '',
    );
  }

  /// Convert CardModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'cost': cost,
      'type': type,
      'attributes': attributes,
      'imageAsset': imageAsset,
    };
  }

  /// Convert to JSON string
  String toJsonString() => jsonEncode(toJson());

  /// Create a copy with modified fields
  CardModel copyWith({
    String? id,
    String? name,
    String? description,
    int? cost,
    String? type,
    Map<String, dynamic>? attributes,
    String? imageAsset,
  }) {
    return CardModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      cost: cost ?? this.cost,
      type: type ?? this.type,
      attributes: attributes ?? this.attributes,
      imageAsset: imageAsset ?? this.imageAsset,
    );
  }

  @override
  String toString() => 'Card(id: $id, name: $name, type: $type)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CardModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
