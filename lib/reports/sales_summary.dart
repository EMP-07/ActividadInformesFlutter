import '../models/sale.dart';

/// Un grupo de ventas de la misma categoría, con sus subtotales.
class SaleGroup {
  final String category;
  final List<Sale> sales;

  const SaleGroup(this.category, this.sales);

  /// Número de líneas de venta del grupo
  int get lineCount => sales.length;

  /// Unidades totales del grupo
  int get units => sales.fold<int>(0, (sum, s) => sum + s.units);

  /// Importe total del grupo
  double get amount => sales.fold<double>(0, (sum, s) => sum + s.amount);
}

/// Lógica de cálculo de ventas. Es Dart puro (sin Flutter),
/// así se puede probar con tests sencillos.
class SalesSummary {
  final List<Sale> sales;

  const SalesSummary(this.sales);

  /// Filtra por periodo, INCLUYENDO el último día completo.
  SalesSummary filterByPeriod({DateTime? from, DateTime? to}) {
    final start = from == null ? null : DateTime(from.year, from.month, from.day);
    final endExclusive =
        to == null ? null : DateTime(to.year, to.month, to.day + 1);

    final result = sales.where((s) {
      if (start != null && s.date.isBefore(start)) return false;
      if (endExclusive != null && !s.date.isBefore(endExclusive)) return false;
      return true;
    }).toList();

    return SalesSummary(result);
  }

  /// Agrupa por categoría y ordena los grupos de mayor a menor importe.
  List<SaleGroup> groupByCategory() {
    final byCategory = <String, List<Sale>>{};
    for (final sale in sales) {
      byCategory.putIfAbsent(sale.category, () => []).add(sale);
    }

    final groups = byCategory.entries.map((entry) {
      // Dentro de cada grupo, las ventas van por fecha
      final ordered = [...entry.value]..sort((a, b) => a.date.compareTo(b.date));
      return SaleGroup(entry.key, ordered);
    }).toList();

    groups.sort((a, b) => b.amount.compareTo(a.amount));
    return groups;
  }
}