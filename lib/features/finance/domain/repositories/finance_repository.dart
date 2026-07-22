abstract class FinanceRepository {
  Future<List<Map<String, dynamic>>> getMarketQuotes(List<String> symbols);
}
