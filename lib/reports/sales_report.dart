import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/sale.dart';
import 'report_template.dart';
import 'sales_summary.dart';

class SalesReport extends ReportTemplate {
  final List<Sale> sales;
  final String periodText;

  SalesReport(this.sales, {required this.periodText});

  @override
  String get title => 'Informe de ventas';

  @override
  String get subtitle => periodText;

  @override
  List<pw.Widget> buildContent() {
    if (sales.isEmpty) {
      return [
        pw.Container(
          padding: const pw.EdgeInsets.all(16),
          alignment: pw.Alignment.center,
          child: pw.Text(
            'No hay ventas en el periodo seleccionado.',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12),
          ),
        ),
      ];
    }

        final summary = SalesSummary(sales);
    final groups = summary.groupByCategory();

    return [
      _buildChart(groups),
      for (final group in groups) ..._buildGroup(group),
      _buildTotals(summary),
    ];
  } // <-- aquí termina buildContent()

  /// Gráfico de barras: importe de cada categoría.
  pw.Widget _buildChart(List<SaleGroup> groups) {
    // Euros sin decimales para el eje Y: 1.000 €
    final axisMoney =
        NumberFormat.currency(locale: 'es_ES', symbol: '€', decimalDigits: 0);

    final maxAmount =
        groups.fold<double>(0, (m, g) => g.amount > m ? g.amount : m);
    final ticks = SalesSummary.niceAxisTicks(maxAmount);

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('Importe por categoría',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
        pw.SizedBox(height: 8),
        pw.SizedBox(
          height: 200,
          child: pw.Chart(
            grid: pw.CartesianGrid(
              // Eje X: nombre de cada categoría
              xAxis: pw.FixedAxis.fromStrings(
                groups.map((g) => g.category).toList(),
                marginStart: 40,
                marginEnd: 40,
                ticks: true,
              ),
              // Eje Y: valores redondos con formato de euros
              yAxis: pw.FixedAxis(
                ticks,
                format: (v) => axisMoney.format(v),
                divisions: true,
              ),
            ),
            datasets: [
              pw.BarDataSet(
                color: PdfColors.blue400,
                width: 36,
                data: List.generate(
                  groups.length,
                  (i) => pw.PointChartValue(i.toDouble(), groups[i].amount),
                ),
              ),
            ],
          ),
        ),
        pw.SizedBox(height: 16),
      ],
    );
  }
  
  /// Cuadro final con los totales generales.
  pw.Widget _buildTotals(SalesSummary summary) {
    pw.Widget row(String label, String value, {bool bold = false}) {
      final style = pw.TextStyle(
        fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        fontSize: bold ? 11 : 10,
      );
      return pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 2),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(label, style: style),
            pw.Text(value, style: style),
          ],
        ),
      );
    }

    return pw.Align(
      alignment: pw.Alignment.centerRight,
      child: pw.Container(
        width: 270,
        padding: const pw.EdgeInsets.all(10),
        decoration: pw.BoxDecoration(border: pw.Border.all(width: 1)),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('Resumen general',
                style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold, fontSize: 12)),
            pw.SizedBox(height: 4),
            row('Categorías', '${summary.categoryCount}'),
            row('Líneas de venta', '${summary.lineCount}'),
            row('Unidades', '${summary.totalUnits}'),
            pw.Divider(),
            row('Base imponible', money.format(summary.taxBase)),
            row('IVA (21 %)', money.format(summary.vat)),
            row('Total', money.format(summary.total), bold: true),
          ],
        ),
      ),
    );
  }

  /// Un grupo = cabecera + tabla de detalle + línea de subtotal.
  List<pw.Widget> _buildGroup(SaleGroup group) {
    final dateFormat = DateFormat('dd/MM/yyyy');

    return [
      // Cabecera del grupo
      pw.Container(
        width: double.infinity,
        padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        color: PdfColors.blue100,
        child: pw.Text(
          'Categoría: ${group.category}',
          style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12),
        ),
      ),

      // Tabla de detalle
      pw.TableHelper.fromTextArray(
        headers: ['Fecha', 'Cliente', 'Producto', 'Uds.', 'Precio', 'Importe'],
        data: group.sales
            .map((s) => [
                  dateFormat.format(s.date),
                  s.customer,
                  s.product,
                  s.units.toString(),
                  money.format(s.unitPrice),
                  money.format(s.amount),
                ])
            .toList(),
        headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
        headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
        cellStyle: const pw.TextStyle(fontSize: 9),
        headerAlignments: {
          3: pw.Alignment.centerRight,
          4: pw.Alignment.centerRight,
          5: pw.Alignment.centerRight,
        },
        cellAlignments: {
          3: pw.Alignment.centerRight,
          4: pw.Alignment.centerRight,
          5: pw.Alignment.centerRight,
        },
      ),

      // Línea de subtotal
      pw.Container(
        width: double.infinity,
        padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: const pw.BoxDecoration(
          border: pw.Border(top: pw.BorderSide(width: 1)),
        ),
        child: pw.Text(
          'Subtotal ${group.category}: ${group.lineCount} líneas · '
          '${group.units} unidades · ${money.format(group.amount)}',
          textAlign: pw.TextAlign.right,
          style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
        ),
      ),

      pw.SizedBox(height: 16),
    ];
  }
}