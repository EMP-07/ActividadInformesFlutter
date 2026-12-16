import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/product.dart';

Future<Uint8List> buildInventoryReport(
  List<Product> products, {
  required String filterText,
}) async {
  // 1. Cargar las fuentes Roboto (para tildes, ñ y €)
  final regular = pw.Font.ttf(
    await rootBundle.load('assets/fonts/Roboto-Regular.ttf'),
  );
  final bold = pw.Font.ttf(
    await rootBundle.load('assets/fonts/Roboto-Bold.ttf'),
  );

  final generatedAt = DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now());
  // Formato de moneda en español: 1.234,50 €
  final money = NumberFormat.currency(locale: 'es_ES', symbol: '€');

  // Cálculos para el resumen
  final totalUnits = products.fold<int>(0, (sum, p) => sum + p.stock);
  final lowStockCount = products.where((p) => p.isLowStock).length;
  final totalValue = products.fold<double>(0, (sum, p) => sum + p.stockValue);

  // 2. Crear el documento con esas fuentes
  final doc = pw.Document(
    theme: pw.ThemeData.withFont(base: regular, bold: bold),
  );

  // 3. Añadir páginas (MultiPage crea páginas nuevas si no cabe todo)
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),

      // Cabecera: se repite en cada página
      header: (context) => pw.Container(
        padding: const pw.EdgeInsets.only(bottom: 8),
        margin: const pw.EdgeInsets.only(bottom: 12),
        decoration: const pw.BoxDecoration(
          border: pw.Border(bottom: pw.BorderSide(width: 1)),
        ),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'Informe de inventario',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16),
            ),
            pw.Text(
              'Generado: $generatedAt',
              style: const pw.TextStyle(fontSize: 10),
            ),
          ],
        ),
      ),

      // Pie: «Página X de Y»
      footer: (context) => pw.Align(
        alignment: pw.Alignment.centerRight,
        child: pw.Text(
          'Página ${context.pageNumber} de ${context.pagesCount}',
          style: const pw.TextStyle(fontSize: 10),
        ),
      ),

      // Contenido
      build: (context) => [
        // Línea con el filtro aplicado
        pw.Text(
          'Filtro aplicado: $filterText',
          style: const pw.TextStyle(fontSize: 11),
        ),
        pw.SizedBox(height: 10),

        // Tabla base (la modificaremos en el requisito 4)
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
              'Valor stock',
            ],

            // Truco: en cada celda pasamos el producto completo,
            // así más abajo podemos saber si la fila tiene stock bajo.
            data: products.map((p) => List<Product>.filled(7, p)).toList(),

            // Cambio 3: qué texto sale en cada columna (con formato de moneda)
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

            // Cambio 1: fondo rojo claro si el producto tiene stock bajo
            cellDecoration: (index, data, rowNum) =>
                (data as Product).isLowStock
                ? const pw.BoxDecoration(color: PdfColors.red100)
                : const pw.BoxDecoration(),

            // Cambio 2: columnas numéricas (3 a 6) a la derecha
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

            headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: 10,
            ),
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
              pw.Text(
                'Resumen',
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Text('Número de productos: ${products.length}'),
              pw.Text('Unidades totales: $totalUnits'),
              pw.Text('Productos con stock bajo: $lowStockCount'),
              pw.Text(
                'Valor total del inventario: ${money.format(totalValue)}',
              ),
            ],
          ),
        ),
      ],
    ),
  );

  // 4. Convertir el documento en bytes (el PDF en sí)
  return doc.save();
}
