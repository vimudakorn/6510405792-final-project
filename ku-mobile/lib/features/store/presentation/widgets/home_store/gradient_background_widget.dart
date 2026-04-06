import 'package:flutter/material.dart';
import 'package:mobile_app/core/theme/app_colors.dart';

class GradientBackgroundWidget extends StatelessWidget {
  final double opacity;
  final double height;
  /// Top stop of the gradient; defaults to [AppColors.primary].
  final Color? topGradientColor;

  const GradientBackgroundWidget({
    super.key,
    required this.opacity,
    required this.height,
    this.topGradientColor,
  });

  @override
  Widget build(BuildContext context) {
    final top = topGradientColor ?? AppColors.primary;
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      height: height,
      child: Opacity(
        opacity: opacity,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0.0, 1.0, 1.0],
              colors: [
                top,
                AppColors.backgroundLight,
                AppColors.backgroundLight,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
