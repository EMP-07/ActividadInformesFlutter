import 'package:flutter/material.dart';

import '../data/sales_repository.dart';
import 'inventory_screen.dart';
import 'sales_screen.dart';

class ReportsMenuScreen extends StatelessWidget {
  /// El menú recibe el repositorio y se lo pasa al informe de ventas.
  final SalesRepository salesRepository;

  const ReportsMenuScreen({super.key, required this.salesRepository});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Informes')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _ReportCard(
            icon: Icons.inventory_2_outlined,
            title: 'Informe de inventario',
            description:
                'Productos por categoría, con stock bajo resaltado y valor total.',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const InventoryScreen()),
            ),
          ),
          const SizedBox(height: 12),
          _ReportCard(
            icon: Icons.bar_chart,
            title: 'Informe de ventas',
            description:
                'Ventas agrupadas por categoría, con gráfico, IVA y filtro por periodo.',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => SalesScreen(repository: salesRepository),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tarjeta pulsable. ListTile ya ocupa más de 48 px de alto
/// y el lector de pantalla la anuncia como botón con su título y descripción.
class _ReportCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  const _ReportCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        leading: Icon(icon, size: 32),
        title: Text(title, style: Theme.of(context).textTheme.titleMedium),
        subtitle: Text(description),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}