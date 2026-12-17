import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/product.dart';
import 'report_template.dart';

class InventoryReport extends ReportTemplate {
  final List<Product> products;
  final String filterText;

  InventoryReport(this.products, {required this.filterText});

  @override
  String get title => 'Informe de inventario';

  @override
  String get subtitle => 'Filtro aplicado: $filterText';

  @override
  List<pw.Widget> buildContent() {
    final totalUnits = products.fold<int>(0, (sum, p) => sum + p.stock);
    final lowStockCount = products.where((p) => p.isLowStock).length;
    final totalValue =
        products.fold<double>(0, (sum, p) => sum + p.stockValue);

    return [
      // Si no hay productos, mensaje; si hay, la tabla
      if (products.isEmpty)
        pw.Container(
          padding: const pw.EdgeInsets.all(16),
          alignment: pw.Alignment.center,
          child: pw.Text(
            'Ningún producto cumple el filtro seleccionado.',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12),
          ),
        )
      else
        pw.TableHelper.fromTextArray(
          headers: [
            'Código',
            'Nombre',
            'Categoría',
            'Stock',
            'Precio',
            'Mínimo',
            'Valor stock'
          ],
          // En cada celda pasamos el producto completo (para el resaltado)
          data: products.map((p) => List<Product>.filled(7, p)).toList(),
          cellFormat: (index, data) {
            final p = data as Product;
            return switch (index) {
              0 => p.code,
              1 => p.name,
              2 => p.category,
              3 => p.stock.toString(),
              4 => money.format(p.unitPrice),
              5 => p.minStock.toString(),
              _ => money.format(p.stockValue),
            };
          },
          cellDecoration: (index, data, rowNum) => (data as Product).isLowStock
              ? const pw.BoxDecoration(color: PdfColors.red100)
              : const pw.BoxDecoration(),
          headerAlignments: {
            3: pw.Alignment.centerRight,
            4: pw.Alignment.centerRight,
            5: pw.Alignment.centerRight,
            6: pw.Alignment.centerRight,
          },
          cellAlignments: {
            3: pw.Alignment.centerRight,
            4: pw.Alignment.centerRight,
            5: pw.Alignment.centerRight,
            6: pw.Alignment.centerRight,
          },
          headerStyle:
              pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
          headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
          cellStyle: const pw.TextStyle(fontSize: 9),
        ),
      pw.SizedBox(height: 16),

      // Cuadro resumen
      pw.Container(
        padding: const pw.EdgeInsets.all(10),
        decoration: pw.BoxDecoration(border: pw.Border.all(width: 1)),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('Resumen',
                style:
                    pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
            pw.SizedBox(height: 4),
            pw.Text('Número de productos: ${products.length}'),
            pw.Text('Unidades totales: $totalUnits'),
            pw.Text('Productos con stock bajo: $lowStockCount'),
            pw.Text(
                'Valor total del inventario: ${money.format(totalValue)}'),
          ],
        ),
      ),
    ];
  }
}