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
  final Color tone;

  const CollectionCategory({
    required this.id,
    required this.label,
    required this.icon,
    required this.tone,
  });

  static const books = CollectionCategory(
    id: 'books',
    label: 'Kitaplar',
    icon: Icons.menu_book_rounded,
    tone: Color(0xFF5B6CB8),
  );

  static const lego = CollectionCategory(
    id: 'lego',
    label: 'Lego',
    icon: Icons.extension_rounded,
    tone: Color(0xFFC97B2E),
  );

  static const hotWheels = CollectionCategory(
    id: 'hot_wheels',
    label: 'Hot Wheels',
    icon: Icons.directions_car_filled_rounded,
    tone: Color(0xFFC0455C),
  );

  static const other = CollectionCategory(
    id: 'other',
    label: 'Muhtelif',
    icon: Icons.auto_awesome_rounded,
    tone: Color(0xFF3E8E7E),
  );

  static const List<CollectionCategory> builtIn = [books, lego, hotWheels, other];

  static CollectionCategory byId(String id) {
    return builtIn.firstWhere(
      (c) => c.id == id,
      orElse: () => CollectionCategory(
        id: id,
        label: id,
        icon: Icons.category_rounded,
        tone: other.tone,
      ),
    );
  }

  /// Karanlık temada rozet/ikon tonunu biraz açarak okunabilirliği korur.
  Color toneFor(Brightness brightness) {
    if (brightness == Brightness.light) return tone;
    final hsl = HSLColor.fromColor(tone);
    return hsl
        .withLightness((hsl.lightness + 0.16).clamp(0.0, 1.0))
        .withSaturation((hsl.saturation - 0.08).clamp(0.0, 1.0))
        .toColor();
  }
}
