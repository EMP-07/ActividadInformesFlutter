import '../models/product.dart';

const List<Product> inventory = [
  Product(code: 'PER-001', name: 'Ratón inalámbrico', category: 'Periféricos', stock: 45, unitPrice: 14.90, minStock: 20),
  Product(code: 'PER-002', name: 'Teclado mecánico', category: 'Periféricos', stock: 8, unitPrice: 59.99, minStock: 15),
  Product(code: 'PER-003', name: 'Webcam Full HD', category: 'Periféricos', stock: 22, unitPrice: 39.50, minStock: 10),
  Product(code: 'PER-004', name: 'Auriculares con micro', category: 'Periféricos', stock: 5, unitPrice: 29.95, minStock: 12),
  Product(code: 'ALM-001', name: 'Disco SSD 1 TB', category: 'Almacenamiento', stock: 30, unitPrice: 79.00, minStock: 10),
  Product(code: 'ALM-002', name: 'Memoria USB 64 GB', category: 'Almacenamiento', stock: 120, unitPrice: 8.50, minStock: 50),
  Product(code: 'ALM-003', name: 'Disco duro externo 2 TB', category: 'Almacenamiento', stock: 6, unitPrice: 89.90, minStock: 8),
  Product(code: 'RED-001', name: 'Router WiFi 6', category: 'Redes', stock: 14, unitPrice: 64.90, minStock: 10),
  Product(code: 'RED-002', name: 'Cable Ethernet 5 m', category: 'Redes', stock: 3, unitPrice: 6.75, minStock: 25),
  Product(code: 'RED-003', name: 'Switch 8 puertos', category: 'Redes', stock: 17, unitPrice: 24.00, minStock: 6),
  Product(code: 'RED-004', name: 'Adaptador WiFi USB', category: 'Redes', stock: 2, unitPrice: 12.30, minStock: 10),
];