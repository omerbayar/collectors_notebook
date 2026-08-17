/// Bir koleksiyon parçasının fiziksel durumu.
enum ItemCondition {
  mint('Sıfır / Mint'),
  good('İyi'),
  fair('Orta'),
  poor('Yıpranmış');

  final String label;
  const ItemCondition(this.label);

  static ItemCondition fromName(String? name) {
    return ItemCondition.values.firstWhere(
      (c) => c.name == name,
      orElse: () => ItemCondition.good,
    );
  }
}
