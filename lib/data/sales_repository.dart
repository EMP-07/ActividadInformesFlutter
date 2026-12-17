import '../models/sale.dart';

/// Contrato: "quien me dé ventas, sirve".
/// No dice de dónde salen (archivo, API, base de datos...).
abstract class SalesRepository {
  Future<List<Sale>> getSales();
}