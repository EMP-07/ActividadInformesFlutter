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

    final groups = SalesSummary(sales).groupByCategory();

    return [
      for (final group in groups) ..._buildGroup(group),
    ];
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