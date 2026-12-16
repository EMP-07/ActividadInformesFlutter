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
            ],
            data: products
                .map(
                  (p) => [
                    p.code,
                    p.name,
                    p.category,
                    p.stock.toString(),
                    p.unitPrice.toString(),
                    p.minStock.toString(),
                  ],
                )
                .toList(),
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
            ],
          ),
        ),
      ],
    ),
  );

  // 4. Convertir el documento en bytes (el PDF en sí)
  return doc.save();
}
