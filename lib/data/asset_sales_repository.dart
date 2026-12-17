import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/sale.dart';
import 'sales_repository.dart';

class AssetSalesRepository implements SalesRepository {
  final String assetPath;

  const AssetSalesRepository({this.assetPath = 'assets/data/ventas.json'});

  @override
  Future<List<Sale>> getSales() async {
    final raw = await rootBundle.loadString(assetPath);
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((item) => Sale.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}