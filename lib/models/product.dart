class Product {
  final String code;
  final String name;
  final String category;
  final int stock;
  final double unitPrice;
  final int minStock;

  const Product({
    required this.code,
    required this.name,
    required this.category,
    required this.stock,
    required this.unitPrice,
    required this.minStock,
  });

  /// Valor del stock = unidades × precio
  double get stockValue => stock * unitPrice;

  /// Stock bajo si hay menos unidades que el mínimo
  bool get isLowStock => stock < minStock;
}