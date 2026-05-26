import 'package:flutter/material.dart';

class AppBackground extends StatelessWidget {
  const AppBackground({
    super.key,
    required this.child,
    this.imageOpacity = 0.34,
    this.topColor = const Color(0xFF17212E),
    this.bottomColor = const Color(0xFF0D131D),
  });

  final Widget child;
  final double imageOpacity;
  final Color topColor;
  final Color bottomColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [topColor, bottomColor],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: imageOpacity,
              child: Image.asset(
                'assets/images/bg.png',
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFF0D141E).withValues(alpha: 0.08),
                    const Color(0xFF101722).withValues(alpha: 0.38),
                    const Color(0xFF101722).withValues(alpha: 0.68),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: -130,
            right: -84,
            child: _GlowCircle(
              diameter: 270,
              color: const Color(0xFFF44336).withValues(alpha: 0.18),
            ),
          ),
          Positioned(
            bottom: -120,
            left: -88,
            child: _GlowCircle(
              diameter: 240,
              color: const Color(0xFF1D7A9A).withValues(alpha: 0.14),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _GlowCircle extends StatelessWidget {
  const _GlowCircle({
    required this.diameter,
    required this.color,
  });

  final double diameter;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color, color.withValues(alpha: 0.0)],
        ),
      ),
    );
  }
}
