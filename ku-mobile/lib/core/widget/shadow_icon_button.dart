import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ShadowIconButton extends StatelessWidget {
  final IconData icon;
  final double? size;
  final Color? color;
  final Color? shadowColor;
  final VoidCallback? onPressed;
  final EdgeInsetsGeometry? padding;
  final String? tooltip;
  final bool showBadge;

  const ShadowIconButton({
    super.key,
    required this.icon,
    this.size,
    this.color,
    this.shadowColor,
    this.onPressed,
    this.padding,
    this.tooltip,
    this.showBadge = false,
  });

  @override
  Widget build(BuildContext context) {
    final iconSize = size ?? 26.sp;
    final iconColor = color ?? const Color.fromARGB(255, 93, 93, 93);
    final shadowColorValue = shadowColor ?? Colors.white;

    return Stack(
      children: [
        IconButton(
          onPressed: onPressed,
          icon: Icon(
            icon,
            size: iconSize,
            color: iconColor,
            shadows: [
              Shadow(
                color: shadowColorValue,
                offset: const Offset(2, 0),
                blurRadius: 0,
              ),
              Shadow(
                color: shadowColorValue,
                offset: const Offset(-2, 0),
                blurRadius: 0,
              ),
              Shadow(
                color: shadowColorValue,
                offset: const Offset(0, 2),
                blurRadius: 0,
              ),
              Shadow(
                color: shadowColorValue,
                offset: const Offset(0, -2),
                blurRadius: 0,
              ),
            ],
          ),
          padding: padding,
          tooltip: tooltip,
        ),
        if (showBadge)
          Positioned(
            right:
                (48.w - iconSize) / 2 -
                (iconSize * 0.05)
                    .w, // From container right edge minus offset
            top:
                (48.h - iconSize) / 2 -
                (iconSize * 0.28).h, // From container top edge minus offset
            child: Container(
              width:
                  (iconSize * 0.27).w, // Scale with icon size (27% of iconSize)
              height:
                  (iconSize * 0.27).h, // Scale with icon size (27% of iconSize)
              decoration: BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
            ),
          ),
      ],
    );
  }
}
