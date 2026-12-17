import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';

import '../data/sales_repository.dart';
import '../models/sale.dart';
import '../reports/sales_report.dart';
import '../reports/sales_summary.dart';

class SalesScreen extends StatefulWidget {
  /// Recibe el repositorio: la pantalla no sabe de dónde vienen los datos.
  final SalesRepository repository;

  const SalesScreen({super.key, required this.repository});

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  late Future<List<Sale>> _salesFuture;
  DateTimeRange? _range;
  final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');

  @override
  void initState() {
    super.initState();
    _salesFuture = widget.repository.getSales();
  }

  Future<void> _pickRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      initialDateRange: _range,
      helpText: 'Selecciona el periodo',
    );
    if (picked != null) {
      setState(() => _range = picked);
    }
  }

  String get _periodText => _range == null
      ? 'Periodo: todas las fechas'
      : 'Periodo: ${_dateFormat.format(_range!.start)} – ${_dateFormat.format(_range!.end)}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Informe de ventas')),
      body: FutureBuilder<List<Sale>>(
        future: _salesFuture,
        builder: (context, snapshot) {
          // Estado de carga
          if (snapshot.connectionState != ConnectionState.done) {
            return Center(
              child: Semantics(
                label: 'Cargando ventas',
                child: const CircularProgressIndicator(),
              ),
            );
          }

          // Estado de error
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Semantics(
                      liveRegion: true,
                      child: const Text(
                        'No se pudieron cargar las ventas.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      style: FilledButton.styleFrom(
                          minimumSize: const Size(48, 48)),
                      onPressed: () {
                        setState(() {
                          _salesFuture = widget.repository.getSales();
                        });
                      },
                      child: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
            );
          }

          // Datos cargados: aplicamos el filtro de periodo
          final all = snapshot.data!;
          final filtered = SalesSummary(all)
              .filterByPeriod(from: _range?.start, to: _range?.end)
              .sales;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                          minimumSize: const Size(48, 48)),
                      onPressed: _pickRange,
                      icon: const Icon(Icons.date_range),
                      label: const Text('Elegir periodo'),
                    ),
                    TextButton.icon(
                      style: TextButton.styleFrom(
                          minimumSize: const Size(48, 48)),
                      // Desactivado si no hay filtro que quitar
                      onPressed:
                          _range == null ? null : () => setState(() => _range = null),
                      icon: const Icon(Icons.close),
                      label: const Text('Quitar filtro'),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(_periodText),
                ),
              ),
              // Anuncio para el lector de pantalla
              Semantics(
                liveRegion: true,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      filtered.isEmpty
                          ? 'No hay ventas en el periodo seleccionado.'
                          : 'Mostrando ${filtered.length} de ${all.length} ventas.',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Semantics(
                  label: 'Vista previa del informe de ventas',
                  child: PdfPreview(
                    build: (format) =>
                        SalesReport(filtered, periodText: _periodText).build(),
                    pdfFileName: 'informe_ventas.pdf',
                    canChangeOrientation: false,
                    canChangePageFormat: false,
                    canDebug: false,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}