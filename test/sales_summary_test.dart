import 'package:flutter_test/flutter_test.dart';
import 'package:informes_app/models/sale.dart';
import 'package:informes_app/reports/sales_summary.dart';

/// Atajo para crear ventas de prueba con pocos datos.
Sale makeSale(int id, String date, String category, int units, double price) {
  return Sale(
    id: id,
    date: DateTime.parse(date),
    customer: 'Cliente',
    product: 'Producto',
    category: category,
    units: units,
    unitPrice: price,
  );
}

void main() {
  // Datos pensados para que las cuentas sean fáciles de hacer a mano:
  //   Redes:          20 + 30  =  50
  //   Periféricos:             = 100
  //   Almacenamiento:          = 200
  final testSales = [
    makeSale(1, '2027-01-10T10:00:00', 'Redes', 2, 10.0), // 20
    makeSale(2, '2027-01-11T10:00:00', 'Periféricos', 1, 100.0), // 100
    makeSale(3, '2027-01-12T10:00:00', 'Redes', 3, 10.0), // 30
    makeSale(4, '2027-01-13T10:00:00', 'Almacenamiento', 2, 100.0), // 200
  ];

  test('Agrupa por categoría y ordena de mayor a menor importe', () {
    final groups = SalesSummary(testSales).groupByCategory();

    expect(groups.map((g) => g.category).toList(),
        ['Almacenamiento', 'Periféricos', 'Redes']);

    final redes = groups.last;
    expect(redes.lineCount, 2);
    expect(redes.units, 5);
    expect(redes.amount, closeTo(50.0, 0.001));
  });

  test('Calcula base imponible, IVA (21 %) y total', () {
    final summary = SalesSummary(testSales);

    expect(summary.taxBase, closeTo(350.0, 0.001));
    expect(summary.vat, closeTo(73.5, 0.001));
    expect(summary.total, closeTo(423.5, 0.001));
    expect(summary.categoryCount, 3);
    expect(summary.lineCount, 4);
    expect(summary.totalUnits, 8);
  });

  test('El filtro de fechas es inclusivo en los límites', () {
    final borderSales = [
      makeSale(1, '2026-12-31T23:59:00', 'Redes', 1, 10), // un minuto antes
      makeSale(2, '2027-01-01T00:00:00', 'Redes', 1, 10), // primer instante
      makeSale(3, '2027-01-31T18:30:00', 'Redes', 1, 10), // último día, 18:30
      makeSale(4, '2027-02-01T00:00:00', 'Redes', 1, 10), // ya fuera
    ];

    // Como lo devuelve el selector de fechas: días a las 00:00
    final filtered = SalesSummary(borderSales).filterByPeriod(
      from: DateTime(2027, 1, 1),
      to: DateTime(2027, 1, 31),
    );

    expect(filtered.sales.map((s) => s.id).toList(), [2, 3]);
  });

  test('Sin filtro de fechas se devuelven todas las ventas', () {
    final filtered = SalesSummary(testSales).filterByPeriod();
    expect(filtered.lineCount, 4);
  });

  test('El eje Y usa valores redondos', () {
    expect(SalesSummary.niceAxisTicks(4483.10),
        [0, 1000, 2000, 3000, 4000, 5000]);
    expect(SalesSummary.niceAxisTicks(3644.9).last, 4000);
  });
}