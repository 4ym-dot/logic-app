import 'package:flutter/material.dart';

import '../../theme/aero_colors.dart';

class AeroBackground extends StatelessWidget {
  const AeroBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            AeroColors.backgroundTop,
            AeroColors.backgroundMid,
            AeroColors.backgroundBottom,
          ],
        ),
      ),
      child: Stack(
        children: <Widget>[
          Positioned(
            top: -80,
            right: -40,
            child: _GlowOrb(
              size: 220,
              color: Colors.white.withValues(alpha: 0.35),
            ),
          ),
          Positioned(
            top: 180,
            left: -60,
            child: _GlowOrb(
              size: 180,
              color: Colors.white.withValues(alpha: 0.25),
            ),
          ),
          Positioned(
            bottom: -30,
            right: 20,
            child: _GlowOrb(
              size: 140,
              color: AeroColors.primary.withValues(alpha: 0.18),
            ),
          ),
          SafeArea(child: child),
        ],
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: <Color>[
              color,
              color.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
  }
}
