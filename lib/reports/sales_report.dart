import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/sale.dart';
import 'report_template.dart';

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
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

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

    // Tabla plana provisional (la agruparemos en el requisito 4)
    return [
      pw.TableHelper.fromTextArray(
        headers: ['Fecha', 'Cliente', 'Producto', 'Uds.', 'Precio', 'Importe'],
        data: sales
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
        cellAlignments: {
          3: pw.Alignment.centerRight,
          4: pw.Alignment.centerRight,
          5: pw.Alignment.centerRight,
        },
        headerAlignments: {
          3: pw.Alignment.centerRight,
          4: pw.Alignment.centerRight,
          5: pw.Alignment.centerRight,
        },
      ),
    ];
  }
}