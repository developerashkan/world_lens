import 'dart:ui';
import 'package:flutter/material.dart';

import '../theme/colors.dart';

class MeshBackground extends StatelessWidget {
  final Widget child;

  const MeshBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Base background
        Positioned.fill(
          child: Container(color: AppColors.background),
        ),
        // Soft color blobs optimized for dark theme
        Positioned(
          top: -100,
          right: -100,
          child: _Blob(
            width: 500,
            height: 500,
            color: Colors.blue.withValues(alpha: 0.08), // Slightly more visible on dark
          ),
        ),
        Positioned(
          bottom: -50,
          left: -50,
          child: _Blob(
            width: 450,
            height: 450,
            color: Colors.purple.withValues(alpha: 0.08),
          ),
        ),
        Positioned(
          top: 200,
          left: -100,
          child: _Blob(
            width: 350,
            height: 350,
            color: AppColors.secondary.withValues(alpha: 0.06),
          ),
        ),
        // Blur layer to create the mesh effect
        Positioned.fill(
          child: RepaintBoundary(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
              child: Container(color: Colors.transparent),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _Blob extends StatelessWidget {
  final double width;
  final double height;
  final Color color;

  const _Blob({
    required this.width,
    required this.height,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}
