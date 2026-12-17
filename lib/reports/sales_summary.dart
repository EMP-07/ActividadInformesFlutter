import '../models/sale.dart';

import 'dart:math';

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
    final start = from == null
        ? null
        : DateTime(from.year, from.month, from.day);
    final endExclusive = to == null
        ? null
        : DateTime(to.year, to.month, to.day + 1);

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
      final ordered = [...entry.value]
        ..sort((a, b) => a.date.compareTo(b.date));
      return SaleGroup(entry.key, ordered);
    }).toList();

    groups.sort((a, b) => b.amount.compareTo(a.amount));
    return groups;
  }

  /// Tipo de IVA aplicado
  static const double vatRate = 0.21;

  /// Número de categorías distintas
  int get categoryCount => sales.map((s) => s.category).toSet().length;

  /// Número de líneas de venta
  int get lineCount => sales.length;

  /// Unidades totales
  int get totalUnits => sales.fold<int>(0, (sum, s) => sum + s.units);

  /// Base imponible = suma de los importes (sin IVA)
  double get taxBase =>
      _round2(sales.fold<double>(0, (sum, s) => sum + s.amount));

  /// IVA = base × 21 %
  double get vat => _round2(taxBase * vatRate);

  /// Total = base + IVA
  double get total => _round2(taxBase + vat);

  /// Redondea a 2 decimales (céntimos) para evitar cosas como 44,70000001
  static double _round2(double value) => (value * 100).round() / 100;

  /// Marcas "redondas" para el eje Y: de 0 hasta un valor que cubra el máximo.
  /// Ejemplo: máximo 4.483,10 → 0, 1000, 2000, 3000, 4000, 5000
  static List<double> niceAxisTicks(double maxValue, {int targetTicks = 5}) {
    if (maxValue <= 0) return [0, 1];

    // Paso aproximado, y lo redondeamos a 1, 2, 5 o 10 (× potencia de 10)
    final rawStep = maxValue / targetTicks;
    final magnitude = pow(10, (log(rawStep) / ln10).floor()).toDouble();
    final residual = rawStep / magnitude;
    final niceResidual = residual <= 1
        ? 1
        : residual <= 2
        ? 2
        : residual <= 5
        ? 5
        : 10;
    final step = niceResidual * magnitude;

    final count = (maxValue / step).ceil();
    return List<double>.generate(count + 1, (i) => i * step);
  }
}
