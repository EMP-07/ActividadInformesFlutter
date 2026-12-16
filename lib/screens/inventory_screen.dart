import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../data/products_data.dart';
import '../reports/inventory_filter.dart';
import '../reports/inventory_report.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  String _category = allCategories;
  bool _onlyLowStock = false;

  // «Todas» + las categorías que existen en los datos (sin repetir)
  final List<String> _categories = [
    allCategories,
    ...inventory.map((p) => p.category).toSet(),
  ];

  @override
  Widget build(BuildContext context) {
    final filtered = filterProducts(
      inventory,
      category: _category,
      onlyLowStock: _onlyLowStock,
    );
    final filterText =
        describeFilter(category: _category, onlyLowStock: _onlyLowStock);

    // Texto visible y, a la vez, el que anuncia el lector de pantalla
    final countText = filtered.isEmpty
        ? 'Ningún producto cumple el filtro seleccionado.'
        : 'Mostrando ${filtered.length} de ${inventory.length} productos.';

    return Scaffold(
      appBar: AppBar(title: const Text('Informe de inventario')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Wrap(
              spacing: 16,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                // Selector de categoría con etiqueta visible
                SizedBox(
                  width: 260,
                  child: DropdownButtonFormField<String>(
                    initialValue: _category,
                    decoration: const InputDecoration(
                      labelText: 'Categoría',
                      border: OutlineInputBorder(),
                    ),
                    items: _categories
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (value) =>
                        setState(() => _category = value ?? allCategories),
                  ),
                ),
                // Interruptor con zona de toque mínima de 48 px
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: 260,
                    maxWidth: 260,
                    minHeight: 48,
                  ),
                  child: SwitchListTile(
                    title: const Text('Solo stock bajo'),
                    value: _onlyLowStock,
                    onChanged: (value) =>
                        setState(() => _onlyLowStock = value),
                  ),
                ),
              ],
            ),
          ),

          // Anuncio del número de productos (liveRegion: el lector lo lee
          // automáticamente cada vez que el texto cambia)
          Semantics(
            liveRegion: true,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  countText,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
          ),

          // Vista previa del PDF: se regenera al cambiar los filtros
          Expanded(
            child: Semantics(
              label: 'Vista previa del informe de inventario',
              child: PdfPreview(
                build: (format) =>
                    buildInventoryReport(filtered, filterText: filterText),
                pdfFileName: 'informe_inventario.pdf',
                canChangeOrientation: false,
                canChangePageFormat: false,
                canDebug: false,
              ),
            ),
          ),
        ],
      ),
    );
  }
}