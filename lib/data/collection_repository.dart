import 'package:hive/hive.dart';

import '../models/collection_item.dart';

/// Koleksiyon ürünleri için Hive tabanlı kalıcı depolama katmanı.
///
/// Widget'lar [box]'ı doğrudan `ValueListenableBuilder` ile dinleyerek
/// veri değiştiğinde otomatik olarak yeniden çizilir; ayrıca bir state
/// yönetim paketine ihtiyaç kalmaz.
class CollectionRepository {
  final Box<Map> box;

  CollectionRepository(this.box);

  static const String boxName = 'collection_items';

  Future<void> addItem(CollectionItem item) => box.put(item.id, item.toMap());

  Future<void> updateItem(CollectionItem item) => box.put(item.id, item.toMap());

  Future<void> deleteItem(String id) => box.delete(id);

  Future<void> toggleFavorite(CollectionItem item) {
    return updateItem(item.copyWith(isFavorite: !item.isFavorite));
  }

  Future<void> toggleWishlist(CollectionItem item) {
    return updateItem(item.copyWith(isWishlist: !item.isWishlist));
  }

  CollectionItem? getById(String id) {
    final map = box.get(id);
    return map == null ? null : CollectionItem.fromMap(map);
  }

  List<CollectionItem> get allItems {
    final items = box.values.map(CollectionItem.fromMap).toList();
    items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items;
  }

  List<CollectionItem> itemsByCategory(String categoryId) {
    return allItems.where((i) => i.categoryId == categoryId).toList();
  }

  List<CollectionItem> get favorites => allItems.where((i) => i.isFavorite).toList();

  List<CollectionItem> get wishlist => allItems.where((i) => i.isWishlist).toList();

  List<CollectionItem> get owned => allItems.where((i) => !i.isWishlist).toList();

  List<CollectionItem> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return allItems;
    return allItems.where((i) {
      return i.name.toLowerCase().contains(q) ||
          (i.brand?.toLowerCase().contains(q) ?? false) ||
          (i.notes?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  /// Ana ekran özet kartları için toplu istatistikler.
  CollectionStats get stats {
    final items = owned;
    final categories = items.map((i) => i.categoryId).toSet();
    final totalValue = items.fold<double>(0, (sum, i) => sum + (i.value ?? 0) * i.quantity);
    final totalQuantity = items.fold<int>(0, (sum, i) => sum + i.quantity);
    return CollectionStats(
      totalItems: totalQuantity,
      totalCategories: categories.length,
      totalValue: totalValue,
      favoriteCount: items.where((i) => i.isFavorite).length,
    );
  }
}

class CollectionStats {
  final int totalItems;
  final int totalCategories;
  final double totalValue;
  final int favoriteCount;

  const CollectionStats({
    required this.totalItems,
    required this.totalCategories,
    required this.totalValue,
    required this.favoriteCount,
  });
}
