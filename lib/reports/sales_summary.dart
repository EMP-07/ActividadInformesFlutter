import '../models/sale.dart';

/// Lógica de cálculo de ventas. Es Dart puro (sin Flutter),
/// así se puede probar con tests sencillos.
class SalesSummary {
  final List<Sale> sales;

  const SalesSummary(this.sales);

  /// Filtra por periodo, INCLUYENDO el último día completo.
  /// [from] y [to] son opcionales: si no se pasan, no se limita ese lado.
  SalesSummary filterByPeriod({DateTime? from, DateTime? to}) {
    // Inicio: las 00:00 del primer día
    final start = from == null ? null : DateTime(from.year, from.month, from.day);
    // Fin: las 00:00 del día SIGUIENTE al último día (límite que ya no entra)
    final endExclusive =
        to == null ? null : DateTime(to.year, to.month, to.day + 1);

    final result = sales.where((s) {
      if (start != null && s.date.isBefore(start)) return false;
      if (endExclusive != null && !s.date.isBefore(endExclusive)) return false;
      return true;
    }).toList();

    return SalesSummary(result);
  }
}