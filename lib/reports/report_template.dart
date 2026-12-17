import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Plantilla común: fija fuentes, márgenes, cabecera y pie.
/// Cada informe concreto solo define title, subtitle y buildContent().
abstract class ReportTemplate {
  /// Título que sale en la cabecera.
  String get title;

  /// Subtítulo de la cabecera (filtro, periodo...).
  String get subtitle;

  /// El contenido propio de cada informe.
  List<pw.Widget> buildContent();

  /// Formato de moneda compartido: 1.234,50 €
  final NumberFormat money = NumberFormat.currency(locale: 'es_ES', symbol: '€');

  /// Monta el documento completo y devuelve los bytes del PDF.
  Future<Uint8List> build() async {
    final regular =
        pw.Font.ttf(await rootBundle.load('assets/fonts/Roboto-Regular.ttf'));
    final bold =
        pw.Font.ttf(await rootBundle.load('assets/fonts/Roboto-Bold.ttf'));
    final generatedAt = DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now());

    final doc = pw.Document(
      theme: pw.ThemeData.withFont(base: regular, bold: bold),
    );

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header: (context) => _buildHeader(generatedAt),
        footer: (context) => _buildFooter(context),
        build: (context) => buildContent(),
      ),
    );

    return doc.save();
  }

  pw.Widget _buildHeader(String generatedAt) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(bottom: 8),
      margin: const pw.EdgeInsets.only(bottom: 12),
      decoration: const pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(width: 1)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                title,
                style:
                    pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16),
              ),
              pw.SizedBox(height: 2),
              pw.Text(subtitle, style: const pw.TextStyle(fontSize: 10)),
            ],
          ),
          pw.Text('Generado: $generatedAt',
              style: const pw.TextStyle(fontSize: 10)),
        ],
      ),
    );
  }

  pw.Widget _buildFooter(pw.Context context) {
    return pw.Align(
      alignment: pw.Alignment.centerRight,
      child: pw.Text(
        'Página ${context.pageNumber} de ${context.pagesCount}',
        style: const pw.TextStyle(fontSize: 10),
      ),
    );
  }
}