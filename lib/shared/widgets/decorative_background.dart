import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Smooth curved decorative shapes for app backgrounds
class DecorativeBackground extends StatelessWidget {
  final Widget child;
  final bool showTopShape;
  final bool showBottomShape;

  const DecorativeBackground({
    super.key,
    required this.child,
    this.showTopShape = true,
    this.showBottomShape = false,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Top decorative shape
        if (showTopShape)
          Positioned(
            top: -100,
            right: -50,
            child: ClipPath(
              clipper: _BlobClipper(),
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.primary.withValues(alpha: 0.08),
                      AppColors.primary.withValues(alpha: 0.03),
                    ],
                  ),
                ),
              ),
            ),
          ),
        // Bottom decorative shape
        if (showBottomShape)
          Positioned(
            bottom: -150,
            left: -80,
            child: ClipPath(
              clipper: _WaveClipper(),
              child: Container(
                width: 350,
                height: 350,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [
                      AppColors.primary.withValues(alpha: 0.06),
                      AppColors.primary.withValues(alpha: 0.02),
                    ],
                  ),
                ),
              ),
            ),
          ),
        // Content
        child,
      ],
    );
  }
}

/// Organic blob shape clipper
class _BlobClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    final w = size.width;
    final h = size.height;

    path.moveTo(w * 0.3, 0);
    path.cubicTo(
      w * 0.5, 0,
      w * 0.6, h * 0.1,
      w * 0.7, h * 0.2,
    );
    path.cubicTo(
      w * 0.85, h * 0.35,
      w, h * 0.4,
      w, h * 0.6,
    );
    path.cubicTo(
      w, h * 0.8,
      w * 0.85, h * 0.9,
      w * 0.7, h,
    );
    path.cubicTo(
      w * 0.5, h,
      w * 0.3, h * 0.95,
      w * 0.15, h * 0.8,
    );
    path.cubicTo(
      0, h * 0.65,
      0, h * 0.4,
      0, h * 0.25,
    );
    path.cubicTo(
      0, h * 0.1,
      w * 0.1, 0,
      w * 0.3, 0,
    );
    path.close();

    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

/// Wave shape clipper
class _WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    final w = size.width;
    final h = size.height;

    path.moveTo(0, h * 0.3);
    path.cubicTo(
      w * 0.2, h * 0.2,
      w * 0.3, h * 0.4,
      w * 0.5, h * 0.35,
    );
    path.cubicTo(
      w * 0.7, h * 0.3,
      w * 0.8, h * 0.15,
      w, h * 0.2,
    );
    path.lineTo(w, h);
    path.lineTo(0, h);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

/// Floating gradient orb for hero sections
class FloatingOrb extends StatelessWidget {
  final double size;
  final Alignment alignment;
  final Color color;
  final double opacity;

  const FloatingOrb({
    super.key,
    this.size = 200,
    this.alignment = Alignment.topRight,
    this.color = AppColors.primary,
    this.opacity = 0.1,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: opacity),
              color.withValues(alpha: 0.0),
            ],
          ),
        ),
      ),
    );
  }
}

/// Curved header decoration
class CurvedHeader extends StatelessWidget {
  final double height;
  final Widget? child;

  const CurvedHeader({
    super.key,
    this.height = 200,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: _HeaderCurveClipper(),
      child: Container(
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primary.withValues(alpha: 0.12),
              AppColors.primary.withValues(alpha: 0.06),
            ],
          ),
        ),
        child: child,
      ),
    );
  }
}

class _HeaderCurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 40);
    path.quadraticBezierTo(
      size.width / 2,
      size.height,
      size.width,
      size.height - 40,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
