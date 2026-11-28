import 'package:flutter/material.dart';

import 'package:getlead_hq/core/constants/app_colors.dart';

/// Web login background: a soft pink → white → mint gradient with large,
/// very faint circles (pink on the left, grey at the top right).
class LoginBackground extends StatelessWidget {
  final Widget child;

  const LoginBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final unit = size.shortestSide;

    return Stack(
      children: [
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.gradientStart, AppColors.white, AppColors.gradientEnd],
                stops: [0, 0.5, 1],
              ),
            ),
          ),
        ),
        // Circles scale with the screen so they look the same on any phone.
        _Circle(
          color: AppColors.loginCircleGrey,
          diameter: unit * 0.9,
          right: -unit * 0.35,
          top: -unit * 0.25,
        ),
        _Circle(
          color: AppColors.loginCirclePink,
          diameter: unit * 0.6,
          left: -unit * 0.15,
          bottom: size.height * 0.22,
        ),
        _Circle(
          color: AppColors.loginCirclePink,
          diameter: unit * 0.85,
          left: -unit * 0.45,
          bottom: -unit * 0.35,
        ),
        Positioned.fill(child: child),
      ],
    );
  }
}

class _Circle extends StatelessWidget {
  final Color color;
  final double diameter;
  final double? left;
  final double? right;
  final double? top;
  final double? bottom;

  const _Circle({
    required this.color,
    required this.diameter,
    this.left,
    this.right,
    this.top,
    this.bottom,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left,
      right: right,
      top: top,
      bottom: bottom,
      child: IgnorePointer(
        child: Container(
          width: diameter,
          height: diameter,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
      ),
    );
  }
}
