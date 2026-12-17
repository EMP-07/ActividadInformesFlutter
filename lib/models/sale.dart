class Sale {
  final int id;
  final DateTime date;
  final String customer;
  final String product;
  final String category;
  final int units;
  final double unitPrice;

  const Sale({
    required this.id,
    required this.date,
    required this.customer,
    required this.product,
    required this.category,
    required this.units,
    required this.unitPrice,
  });

  /// Importe de la línea = unidades × precio
  double get amount => units * unitPrice;

  /// Crea una venta a partir de un trozo del JSON.
  /// Es "robusta": si falta un texto pone un valor por defecto,
  /// y si la fecha no es válida avisa con un error claro.
  factory Sale.fromJson(Map<String, dynamic> json) {
    final rawDate = json['fecha'] as String?;
    final date = rawDate == null ? null : DateTime.tryParse(rawDate);
    if (date == null) {
      throw FormatException('Fecha no válida en la venta: ${json['id']}');
    }
    return Sale(
      id: (json['id'] as num?)?.toInt() ?? 0,
      date: date,
      customer: json['cliente'] as String? ?? 'Sin cliente',
      product: json['producto'] as String? ?? 'Sin producto',
      category: json['categoria'] as String? ?? 'Sin categoría',
      units: (json['unidades'] as num?)?.toInt() ?? 0,
      unitPrice: (json['precioUnitario'] as num?)?.toDouble() ?? 0,
    );
  }
}