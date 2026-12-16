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

    return Scaffold(
      appBar: AppBar(title: const Text('Informe de inventario')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 16,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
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
                SizedBox(
                  width: 260,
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
          Expanded(
            child: PdfPreview(
              build: (format) =>
                  buildInventoryReport(filtered, filterText: filterText),
            ),
          ),
        ],
      ),
    );
  }
}