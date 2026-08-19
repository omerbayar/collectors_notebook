/// Bir koleksiyon parçasının fiziksel durumu.
enum ItemCondition {
  mint('Sıfır / Mint', 'Sıfır'),
  good('İyi', 'İyi'),
  fair('Orta', 'Orta'),
  poor('Yıpranmış', 'Yıpranmış');

  final String label;

  /// Segment kontrolü gibi dar alanlarda kullanılan kısa etiket.
  final String shortLabel;

  const ItemCondition(this.label, this.shortLabel);

  static ItemCondition fromName(String? name) {
    return ItemCondition.values.firstWhere(
      (c) => c.name == name,
      orElse: () => ItemCondition.good,
    );
  }
}
