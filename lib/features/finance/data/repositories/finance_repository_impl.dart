import '../../../../core/api/api_client.dart';
import '../../../../core/constants/constants.dart';
import '../../domain/repositories/finance_repository.dart';

class FinanceRepositoryImpl implements FinanceRepository {
  final ApiClient apiClient;

  FinanceRepositoryImpl({required this.apiClient});

  @override
  Future<List<Map<String, dynamic>>> getMarketQuotes(List<String> symbols) async {
    try {
      final List<Map<String, dynamic>> results = [];

      // 1. Fetch Crypto from CoinGecko
      final cryptoResponse = await apiClient.dio.get(
        '${AppConstants.coinGeckoBaseUrl}/simple/price',
        queryParameters: {
          'ids': 'bitcoin,ethereum,solana,binancecoin,ripple,cardano,dogecoin,polkadot',
          'vs_currencies': 'usd',
          'include_24hr_change': 'true',
        },
      );

      if (cryptoResponse.statusCode == 200) {
        final data = cryptoResponse.data;
        final cryptoMap = {
          'bitcoin': 'BTC',
          'ethereum': 'ETH',
          'solana': 'SOL',
          'binancecoin': 'BNB',
          'ripple': 'XRP',
          'cardano': 'ADA',
          'dogecoin': 'DOGE',
          'polkadot': 'DOT',
        };

        cryptoMap.forEach((id, symbol) {
          if (data[id] != null) {
            final price = data[id]['usd'];
            final change = data[id]['usd_24h_change'] ?? 0.0;
            results.add({
              'symbol': symbol,
              'price': price < 1.0 ? '\$${price.toStringAsFixed(4)}' : '\$${price.toStringAsFixed(2)}',
              'change': '${(change as num).toStringAsFixed(2)}%',
              'isPositive': change >= 0,
              'type': 'crypto',
            });
          }
        });
      }

      // 2. Fetch Forex from ExchangeRate-API
      final forexResponse = await apiClient.dio.get(
        '${AppConstants.exchangeRateBaseUrl}/latest/USD',
      );

      if (forexResponse.statusCode == 200) {
        final rates = forexResponse.data['rates'] ?? {};
        
        // Helper to add forex pair
        void addForex(String symbol, double? rate, {bool invert = false}) {
          if (rate != null) {
            final displayPrice = invert ? (1 / rate) : rate;
            results.add({
              'symbol': symbol,
              'price': displayPrice.toStringAsFixed(4),
              'change': '0.00%', // Base API doesn't provide 24h change easily
              'isPositive': true,
              'type': 'forex',
            });
          }
        }

        addForex('EUR/USD', rates['EUR'], invert: true);
        addForex('GBP/USD', rates['GBP'], invert: true);
        addForex('USD/JPY', rates['JPY']);
        addForex('AUD/USD', rates['AUD'], invert: true);
        addForex('USD/CAD', rates['CAD']);
      }

      return results;
    } catch (e) {
      return [];
    }
  }
}
