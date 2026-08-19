import '../models/collection_item.dart';

/// Ürün listelerinin ızgara mı yoksa liste görünümünde mi gösterileceği.
enum ItemViewMode {
  grid('Izgara'),
  list('Liste');

  final String label;
  const ItemViewMode(this.label);
}

/// Ürün listelerinde kullanılan ortak sıralama seçenekleri.
enum ItemSort {
  recent('Son eklenen'),
  nameAsc('İsim (A-Z)'),
  valueDesc('Değer (yüksekten düşüğe)'),
  acquiredDesc('Edinme tarihi (yeniden eskiye)');

  final String label;
  const ItemSort(this.label);

  Comparator<CollectionItem> get comparator {
    switch (this) {
      case ItemSort.recent:
        return (a, b) => b.createdAt.compareTo(a.createdAt);
      case ItemSort.nameAsc:
        return (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase());
      case ItemSort.valueDesc:
        return (a, b) => (b.value ?? 0).compareTo(a.value ?? 0);
      case ItemSort.acquiredDesc:
        return (a, b) {
          final ad = a.acquiredDate;
          final bd = b.acquiredDate;
          if (ad == null && bd == null) return 0;
          if (ad == null) return 1;
          if (bd == null) return -1;
          return bd.compareTo(ad);
        };
    }
  }
}

/// [ItemSort] uygulamak için küçük bir yardımcı uzantı.
extension ItemSortListX on List<CollectionItem> {
  List<CollectionItem> sortedBy(ItemSort sort) {
    final copy = List<CollectionItem>.of(this);
    copy.sort(sort.comparator);
    return copy;
  }
}
