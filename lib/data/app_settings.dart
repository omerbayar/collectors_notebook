import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';

import '../models/list_options.dart';

/// Görünüm modu ve sıralama tercihi gibi kullanıcı ayarlarını kalıcı tutan
/// hafif katman.
///
/// [CollectionRepository] ile aynı desen: ham bir Hive `Box` üzerine ince bir
/// katman, widget'lar `ValueListenableBuilder` yerine doğrudan
/// [ValueNotifier]'ları dinler (tercih verisi tekil bir kayıt olduğundan
/// kutuyu dinlemek yerine bu daha basittir).
class AppSettings {
  static const String boxName = 'app_settings';
  static const String _viewModeKey = 'viewMode';
  static const String _sortKey = 'sort';

  final Box? _box;

  final ValueNotifier<ItemViewMode> viewMode;
  final ValueNotifier<ItemSort> sort;

  AppSettings._(this._box, ItemViewMode initialView, ItemSort initialSort)
      : viewMode = ValueNotifier(initialView),
        sort = ValueNotifier(initialSort) {
    viewMode.addListener(_persist);
    sort.addListener(_persist);
  }

  /// Kalıcı bir Hive kutusundan ayarları yükler.
  factory AppSettings(Box box) {
    final viewName = box.get(_viewModeKey) as String?;
    final sortName = box.get(_sortKey) as String?;
    final view = ItemViewMode.values.firstWhere(
      (v) => v.name == viewName,
      orElse: () => ItemViewMode.grid,
    );
    final sortValue = ItemSort.values.firstWhere(
      (s) => s.name == sortName,
      orElse: () => ItemSort.recent,
    );
    return AppSettings._(box, view, sortValue);
  }

  /// Testlerde kullanılan, kalıcılığı olmayan bellek içi fabrika.
  factory AppSettings.inMemory() => AppSettings._(null, ItemViewMode.grid, ItemSort.recent);

  void _persist() {
    _box?.put(_viewModeKey, viewMode.value.name);
    _box?.put(_sortKey, sort.value.name);
  }

  void dispose() {
    viewMode.dispose();
    sort.dispose();
  }
}
