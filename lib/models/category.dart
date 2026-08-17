import 'package:flutter/material.dart';

/// Bir koleksiyon kategorisini temsil eder (Kitaplar, Lego, Hot Wheels, ...).
///
/// Sabit kategoriler [CollectionCategory.builtIn] içinde tanımlıdır; kullanıcı
/// dilerse kendi serbest metin kategorisini de girebilir (bkz. [CollectionItem]).
@immutable
class CollectionCategory {
  final String id;
  final String label;
  final IconData icon;
  final List<Color> gradient;

  const CollectionCategory({
    required this.id,
    required this.label,
    required this.icon,
    required this.gradient,
  });

  static const books = CollectionCategory(
    id: 'books',
    label: 'Kitaplar',
    icon: Icons.menu_book_rounded,
    gradient: [Color(0xFF6D5DF6), Color(0xFF9C6DF6)],
  );

  static const lego = CollectionCategory(
    id: 'lego',
    label: 'Lego',
    icon: Icons.extension_rounded,
    gradient: [Color(0xFFFF7A45), Color(0xFFFFB454)],
  );

  static const hotWheels = CollectionCategory(
    id: 'hot_wheels',
    label: 'Hot Wheels',
    icon: Icons.directions_car_filled_rounded,
    gradient: [Color(0xFFFF4D6D), Color(0xFFFF8A5B)],
  );

  static const other = CollectionCategory(
    id: 'other',
    label: 'Muhtelif',
    icon: Icons.auto_awesome_rounded,
    gradient: [Color(0xFF10B981), Color(0xFF34D8C6)],
  );

  static const List<CollectionCategory> builtIn = [books, lego, hotWheels, other];

  static CollectionCategory byId(String id) {
    return builtIn.firstWhere(
      (c) => c.id == id,
      orElse: () => CollectionCategory(
        id: id,
        label: id,
        icon: Icons.category_rounded,
        gradient: other.gradient,
      ),
    );
  }
}
