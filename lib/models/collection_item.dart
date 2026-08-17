import 'item_condition.dart';

/// Koleksiyondaki tek bir parçayı temsil eder (bir kitap, bir Lego seti,
/// bir Hot Wheels model arabası veya muhtelif bir koleksiyon ürünü).
class CollectionItem {
  final String id;
  final String name;
  final String categoryId;
  final String? imagePath;
  final String? brand;
  final String? notes;
  final int quantity;
  final double? value;
  final DateTime? acquiredDate;
  final ItemCondition condition;
  final bool isFavorite;
  final bool isWishlist;
  final DateTime createdAt;

  const CollectionItem({
    required this.id,
    required this.name,
    required this.categoryId,
    this.imagePath,
    this.brand,
    this.notes,
    this.quantity = 1,
    this.value,
    this.acquiredDate,
    this.condition = ItemCondition.good,
    this.isFavorite = false,
    this.isWishlist = false,
    required this.createdAt,
  });

  CollectionItem copyWith({
    String? name,
    String? categoryId,
    Object? imagePath = _sentinel,
    Object? brand = _sentinel,
    Object? notes = _sentinel,
    int? quantity,
    Object? value = _sentinel,
    Object? acquiredDate = _sentinel,
    ItemCondition? condition,
    bool? isFavorite,
    bool? isWishlist,
  }) {
    return CollectionItem(
      id: id,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      imagePath: identical(imagePath, _sentinel) ? this.imagePath : imagePath as String?,
      brand: identical(brand, _sentinel) ? this.brand : brand as String?,
      notes: identical(notes, _sentinel) ? this.notes : notes as String?,
      quantity: quantity ?? this.quantity,
      value: identical(value, _sentinel) ? this.value : value as double?,
      acquiredDate: identical(acquiredDate, _sentinel)
          ? this.acquiredDate
          : acquiredDate as DateTime?,
      condition: condition ?? this.condition,
      isFavorite: isFavorite ?? this.isFavorite,
      isWishlist: isWishlist ?? this.isWishlist,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'categoryId': categoryId,
      'imagePath': imagePath,
      'brand': brand,
      'notes': notes,
      'quantity': quantity,
      'value': value,
      'acquiredDate': acquiredDate?.toIso8601String(),
      'condition': condition.name,
      'isFavorite': isFavorite,
      'isWishlist': isWishlist,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory CollectionItem.fromMap(Map<dynamic, dynamic> map) {
    return CollectionItem(
      id: map['id'] as String,
      name: map['name'] as String,
      categoryId: map['categoryId'] as String,
      imagePath: map['imagePath'] as String?,
      brand: map['brand'] as String?,
      notes: map['notes'] as String?,
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
      value: (map['value'] as num?)?.toDouble(),
      acquiredDate: map['acquiredDate'] != null
          ? DateTime.tryParse(map['acquiredDate'] as String)
          : null,
      condition: ItemCondition.fromName(map['condition'] as String?),
      isFavorite: map['isFavorite'] as bool? ?? false,
      isWishlist: map['isWishlist'] as bool? ?? false,
      createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}

const _sentinel = Object();
