import '../models/product.dart';

const String allCategories = 'Todas';

/// Devuelve solo los productos que cumplen los dos filtros a la vez.
List<Product> filterProducts(
  List<Product> all, {
  required String category,
  required bool onlyLowStock,
}) {
  return all.where((p) {
    final matchesCategory = category == allCategories || p.category == category;
    final matchesStock = !onlyLowStock || p.isLowStock;
    return matchesCategory && matchesStock;
  }).toList();
}

/// Texto que se imprime en el PDF para indicar el filtro aplicado.
String describeFilter({required String category, required bool onlyLowStock}) {
  return 'Categoría: $category · Solo stock bajo: ${onlyLowStock ? 'Sí' : 'No'}';
}