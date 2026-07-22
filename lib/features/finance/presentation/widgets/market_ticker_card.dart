import 'package:flutter/material.dart';

import '../../../../core/theme/colors.dart';

class MarketTickerCard extends StatelessWidget {
  final String symbol;
  final String price;
  final String change;
  final bool isPositive;
  final bool isCrypto;

  const MarketTickerCard({
    super.key,
    required this.symbol,
    required this.price,
    required this.change,
    required this.isPositive,
    this.isCrypto = true,
  });

  static const _surface = AppColors.background;
  static const _border = Color(0xFF374151);

  static const _textPrimary = Color(0xFFFFFFFF);
  static const _textSecondary = Color(0xFF9CA3AF);

  static const _positive = Color(0xFF16A34A);
  static const _negative = Color(0xFFDC2626);

  Color get _accentColor => isPositive ? _positive : _negative;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 148,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: _border,
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
          BoxShadow(
            color: Color(0x05FFFFFF),
            blurRadius: 1,
            offset: Offset.zero,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _IconBox(isCrypto: isCrypto),
              _ChangeBadge(
                change: change,
                isPositive: isPositive,
              ),
            ],
          ),
          const Spacer(),
          Text(
            symbol,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: _textSecondary,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            price,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: _textPrimary,
              height: 1,
            ),
          ),
          const SizedBox(height: 12),
          _SparkLine(
            isPositive: isPositive,
            color: _accentColor,
          ),
        ],
      ),
    );
  }
}

class _IconBox extends StatelessWidget {
  final bool isCrypto;

  const _IconBox({
    required this.isCrypto,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: const Color(0x1F2937), // Darker background for dark theme
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0x374151),
        ),
      ),
      child: Icon(
        isCrypto
            ? Icons.currency_bitcoin_rounded
            : Icons.currency_exchange_rounded,
        color: const Color(0x9CA3AF), // Lighter icon color for dark theme
        size: 16,
      ),
    );
  }
}

class _ChangeBadge extends StatelessWidget {
  final String change;
  final bool isPositive;

  const _ChangeBadge({
    required this.change,
    required this.isPositive,
  });

  @override
  Widget build(BuildContext context) {
    final color =
    isPositive ? const Color(0xFF16A34A) : const Color(0xFFDC2626);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        change,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _SparkLine extends StatelessWidget {
  final bool isPositive;
  final Color color;

  const _SparkLine({
    required this.isPositive,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 28,
      width: double.infinity,
      child: CustomPaint(
        painter: _SparkLinePainter(
          isPositive: isPositive,
          color: color,
        ),
      ),
    );
  }
}

class _SparkLinePainter extends CustomPainter {
  final bool isPositive;
  final Color color;

  const _SparkLinePainter({
    required this.isPositive,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final points = isPositive
        ? [
      Offset(0, h * .82),
      Offset(w * .15, h * .65),
      Offset(w * .30, h * .72),
      Offset(w * .46, h * .40),
      Offset(w * .60, h * .54),
      Offset(w * .76, h * .22),
      Offset(w * .92, h * .14),
      Offset(w, h * .26),
    ]
        : [
      Offset(0, h * .24),
      Offset(w * .15, h * .38),
      Offset(w * .30, h * .24),
      Offset(w * .46, h * .50),
      Offset(w * .60, h * .58),
      Offset(w * .76, h * .68),
      Offset(w * .92, h * .76),
      Offset(w, h * .84),
    ];

    final fillPath = Path()..moveTo(points.first.dx, points.first.dy);

    for (int i = 1; i < points.length; i++) {
      fillPath.lineTo(points[i].dx, points[i].dy);
    }

    fillPath
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    canvas.drawPath(
      fillPath,
      Paint()..color = color.withValues(alpha: .10),
    );

    final linePath = Path()..moveTo(points.first.dx, points.first.dy);

    for (int i = 1; i < points.length; i++) {
      linePath.lineTo(points[i].dx, points[i].dy);
    }

    canvas.drawPath(
      linePath,
      Paint()
        ..color = color
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    canvas.drawCircle(
      points.last,
      2.4,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_SparkLinePainter oldDelegate) {
    return oldDelegate.isPositive != isPositive ||
        oldDelegate.color != color;
  }
}