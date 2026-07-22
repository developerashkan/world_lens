import 'package:flutter/material.dart';

class ThreeDCarIcon extends StatelessWidget {
  final double size;
  final Color color;

  const ThreeDCarIcon({
    super.key,
    this.size = 24.0,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Bottom Shadow (Depth)
        Positioned(
          top: size * 0.08,
          left: size * 0.08,
          child: Icon(
            Icons.directions_car_filled_rounded,
            size: size,
            color: Colors.black.withValues(alpha: 0.5),
          ),
        ),
        // Top Highlight (Lighting)
        Positioned(
          bottom: size * 0.04,
          right: size * 0.04,
          child: Icon(
            Icons.directions_car_filled_rounded,
            size: size,
            color: Colors.white.withValues(alpha: 0.2),
          ),
        ),
        // Main Body
        ShaderMask(
          shaderCallback: (bounds) => LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color,
              color.withValues(alpha: 0.8),
            ],
          ).createShader(bounds),
          child: Icon(
            Icons.directions_car_filled_rounded,
            size: size,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}
