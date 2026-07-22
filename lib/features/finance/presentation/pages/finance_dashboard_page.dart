import 'package:flutter/material.dart';
import '../../../../core/injection/injection_container.dart';
import '../../../../core/theme/colors.dart';
import '../../domain/repositories/finance_repository.dart';
import '../widgets/market_ticker_card.dart';

class FinanceDashboardPage extends StatefulWidget {
  const FinanceDashboardPage({super.key});

  @override
  State<FinanceDashboardPage> createState() => _FinanceDashboardPageState();
}

class _FinanceDashboardPageState extends State<FinanceDashboardPage> {
  List<Map<String, dynamic>> _quotes = [];
  bool _isLoading = true;
  String _trend = 'Neutral';
  String _volatility = 'Low';
  int _cryptoCount = 0;
  List<Map<String, dynamic>> _cryptoQuotes = [];
  List<Map<String, dynamic>> _forexQuotes = [];

  // Dark theme surface & typography colors
  static const _borderColor = Color(0x1AFFFFFF);
  static const _textColor = AppColors.textPrimary;
  static const _surfaceColor = AppColors.surface;

  // Status indicator colors (maintain for readability)
  static const _positiveColor = Color(0xFF16A34A);
  static const _negativeColor = Color(0xFFDC2626);

  @override
  void initState() {
    super.initState();
    _fetchQuotes();
  }

  Future<void> _fetchQuotes() async {
    final quotes = await sl<FinanceRepository>().getMarketQuotes([
      'BTC', 'ETH', 'SOL', 'BNB', 'XRP',
      'ADA', 'DOGE', 'DOT',
      'EUR/USD', 'GBP/USD', 'USD/JPY', 'AUD/USD', 'USD/CAD',
    ]);
    if (mounted) {
      setState(() {
        _quotes = quotes;
        _isLoading = false;
        
        // Pre-compute metrics to avoid calculations in build()
        _cryptoQuotes = _quotes.where((q) => q['type'] == 'crypto').toList();
        _forexQuotes = _quotes.where((q) => q['type'] == 'forex').toList();
        _cryptoCount = _cryptoQuotes.length;
        
        _trend = _calculateTrend(quotes);
        _volatility = _calculateVolatility(quotes);
      });
    }
  }

  String _calculateTrend(List<Map<String, dynamic>> quotes) {
    if (quotes.isEmpty) return 'Neutral';
    final changes = quotes
        .where((q) => q['type'] == 'crypto')
        .map((q) => double.tryParse(q['change'].replaceAll('%', '')) ?? 0.0)
        .toList();
    if (changes.isEmpty) return 'Neutral';
    final avg = changes.reduce((a, b) => a + b) / changes.length;
    if (avg > 2.0) return 'Bullish +';
    if (avg > 0.0) return 'Bullish';
    if (avg < -2.0) return 'Bearish −';
    return 'Bearish';
  }

  String _calculateVolatility(List<Map<String, dynamic>> quotes) {
    if (quotes.isEmpty) return 'Low';
    final hasHigh = quotes
        .where((q) => q['type'] == 'crypto')
        .any((q) => (double.tryParse(q['change'].replaceAll('%', '')) ?? 0.0).abs() > 5.0);
    return hasHigh ? 'High' : 'Moderate';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: _textColor),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(0.5),
          child: Container(height: 0.5, color: _borderColor),
        ),
        titleSpacing: 24,
        title: const Text(
          'GLOBAL MARKETS',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w800,
            fontSize: 16,
            letterSpacing: 1.5,
          ),
        ),
        actions: [
          _AppBarIconButton(
            icon: Icons.refresh_rounded,
            onTap: () {
              setState(() => _isLoading = true);
              _fetchQuotes();
            },
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: _isLoading
          ? const Center(
        child: CircularProgressIndicator(
          color: _positiveColor,
          strokeWidth: 2,
        ),
      )
          : SingleChildScrollView(
        padding: const EdgeInsets.only(top: 24, bottom: 48),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SectionLabel(title: 'CRYPTO MARKET SENTIMENT', left: 24),
            const SizedBox(height: 14),
            _SentimentPanel(
              volatility: _volatility,
              trend: _trend,
              assetCount: _cryptoCount,
              positiveColor: _positiveColor,
              negativeColor: _negativeColor,
            ),
            const SizedBox(height: 28),
            const _SectionLabel(title: 'TOP CRYPTOCURRENCIES', left: 24),
            const SizedBox(height: 14),
            _HorizontalTickerList(quotes: _cryptoQuotes, isCrypto: true),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(height: 0.5, color: _borderColor),
            ),
            const SizedBox(height: 24),
            const _SectionLabel(title: 'FOREX MARKETS', left: 24),
            const SizedBox(height: 14),
            _HorizontalTickerList(quotes: _forexQuotes, isCrypto: false),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Sub-widgets
// ─────────────────────────────────────────────────────────────

class _AppBarIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _AppBarIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.glassBorder, width: 1),
        ),
        child: Icon(icon, color: AppColors.textSecondary, size: 18),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String title;
  final double left;

  const _SectionLabel({required this.title, this.left = 0});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: left),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: Color(0xFF6B7280),
          letterSpacing: 1.5,
        ),
      ),
    );
  }
}

class _SentimentPanel extends StatelessWidget {
  final String volatility;
  final String trend;
  final int assetCount;
  final Color positiveColor;
  final Color negativeColor;

  const _SentimentPanel({
    required this.volatility,
    required this.trend,
    required this.assetCount,
    required this.positiveColor,
    required this.negativeColor,
  });

  Color _trendColor() =>
      trend.contains('Bull') ? positiveColor : negativeColor;

  Color _volatilityColor() {
    if (volatility == 'High') return AppColors.error;
    if (volatility == 'Moderate') return Colors.orange;
    return AppColors.textPrimary;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.glassBorder, width: 1),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Row(
            children: [
              _SentimentItem(
                icon: Icons.speed_rounded,
                value: volatility,
                label: 'VOLATILITY',
                valueColor: _volatilityColor(),
                hasDivider: false,
              ),
              _SentimentItem(
                icon: trend.contains('Bull')
                    ? Icons.trending_up_rounded
                    : Icons.trending_down_rounded,
                value: trend,
                label: 'TREND',
                valueColor: _trendColor(),
                hasDivider: true,
              ),
              _SentimentItem(
                icon: Icons.pie_chart_outline_rounded,
                value: '$assetCount',
                label: 'ASSETS',
                valueColor: AppColors.textPrimary,
                hasDivider: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SentimentItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color valueColor;
  final bool hasDivider;

  const _SentimentItem({
    required this.icon,
    required this.value,
    required this.label,
    required this.valueColor,
    required this.hasDivider,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: hasDivider
              ? const Border(
            left: BorderSide(color: AppColors.glassBorder, width: 1),
          )
              : null,
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.textSecondary, size: 18),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: valueColor,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
                letterSpacing: 1.0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HorizontalTickerList extends StatelessWidget {
  final List<Map<String, dynamic>> quotes;
  final bool isCrypto;

  const _HorizontalTickerList({required this.quotes, required this.isCrypto});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 148,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        clipBehavior: Clip.none,
        itemCount: quotes.length,
        itemBuilder: (context, index) {
          final q = quotes[index];
          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: MarketTickerCard(
              symbol: q['symbol'],
              price: q['price'],
              change: q['change'],
              isPositive: q['isPositive'],
              isCrypto: isCrypto,
            ),
          );
        },
      ),
    );
  }
}