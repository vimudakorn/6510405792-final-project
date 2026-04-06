import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Animation patterns for shimmer effects
enum ShimmerAnimationPattern {
  /// Standard shimmer effect (left to right)
  shimmerLtr,

  /// Shimmer effect (right to left)
  shimmerRtl,

  /// Shimmer effect (top to bottom)
  shimmerTtb,

  /// Shimmer effect (bottom to top)
  shimmerBtt,

  /// Fast shimmer effect
  shimmerFast,

  /// Slow shimmer effect
  shimmerSlow,
}

/// Centralized shimmer configuration for consistent loading animations
class AppShimmer {
  AppShimmer._();

  /// Default shimmer period duration
  static const Duration defaultPeriod = Duration(milliseconds: 1200);

  /// Fast shimmer animation (for quick loading states)
  static const Duration fastPeriod = Duration(milliseconds: 800);

  /// Slow shimmer animation (for longer loading states)
  static const Duration slowPeriod = Duration(milliseconds: 1800);

  /// Pulse animation duration
  static const Duration pulsePeriod = Duration(milliseconds: 1500);

  /// Get base color for shimmer based on theme brightness
  static Color baseColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? Colors.grey[800]! : Colors.grey[300]!;
  }

  /// Get highlight color for shimmer based on theme brightness
  static Color highlightColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? Colors.grey[700]! : Colors.grey[100]!;
  }

  /// Get skeleton placeholder color based on theme brightness
  static Color skeletonColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? Colors.grey[700]! : Colors.white;
  }

  /// Create a Shimmer widget with app-standard configuration
  static Widget fromColors({
    required BuildContext context,
    required Widget child,
    Duration? period,
    Color? baseColor,
    Color? highlightColor,
    ShimmerDirection? direction,
  }) {
    return Shimmer.fromColors(
      baseColor: baseColor ?? AppShimmer.baseColor(context),
      highlightColor: highlightColor ?? AppShimmer.highlightColor(context),
      period: period ?? defaultPeriod,
      direction: direction ?? ShimmerDirection.ltr,
      child: child,
    );
  }

  /// Create a Shimmer widget with fast animation
  static Widget fast({
    required BuildContext context,
    required Widget child,
    Color? baseColor,
    Color? highlightColor,
    ShimmerDirection? direction,
  }) {
    return fromColors(
      context: context,
      child: child,
      period: fastPeriod,
      baseColor: baseColor,
      highlightColor: highlightColor,
      direction: direction,
    );
  }

  /// Create a Shimmer widget with slow animation
  static Widget slow({
    required BuildContext context,
    required Widget child,
    Color? baseColor,
    Color? highlightColor,
    ShimmerDirection? direction,
  }) {
    return fromColors(
      context: context,
      child: child,
      period: slowPeriod,
      baseColor: baseColor,
      highlightColor: highlightColor,
      direction: direction,
    );
  }

  /// Get shimmer colors as a tuple for custom usage
  static ({Color base, Color highlight, Color skeleton}) colors(
    BuildContext context,
  ) {
    return (
      base: baseColor(context),
      highlight: highlightColor(context),
      skeleton: skeletonColor(context),
    );
  }

  /// Get shimmer animation configuration as a tuple
  static ({Duration period, ShimmerDirection direction}) animation({
    Duration? period,
    ShimmerDirection? direction,
  }) {
    return (
      period: period ?? defaultPeriod,
      direction: direction ?? ShimmerDirection.ltr,
    );
  }

  /// Get animation configuration for a specific pattern
  static ({Duration period, ShimmerDirection direction}) patternConfig(
    ShimmerAnimationPattern pattern,
  ) {
    switch (pattern) {
      case ShimmerAnimationPattern.shimmerLtr:
        return (period: defaultPeriod, direction: ShimmerDirection.ltr);
      case ShimmerAnimationPattern.shimmerRtl:
        return (period: defaultPeriod, direction: ShimmerDirection.rtl);
      case ShimmerAnimationPattern.shimmerTtb:
        return (period: defaultPeriod, direction: ShimmerDirection.ttb);
      case ShimmerAnimationPattern.shimmerBtt:
        return (period: defaultPeriod, direction: ShimmerDirection.btt);
      case ShimmerAnimationPattern.shimmerFast:
        return (period: fastPeriod, direction: ShimmerDirection.ltr);
      case ShimmerAnimationPattern.shimmerSlow:
        return (period: slowPeriod, direction: ShimmerDirection.ltr);
    }
  }

  /// Create a Shimmer widget with a specific animation pattern
  static Widget pattern({
    required BuildContext context,
    required Widget child,
    ShimmerAnimationPattern pattern = ShimmerAnimationPattern.shimmerLtr,
    Color? baseColor,
    Color? highlightColor,
  }) {
    final config = patternConfig(pattern);

    return Shimmer.fromColors(
      baseColor: baseColor ?? AppShimmer.baseColor(context),
      highlightColor: highlightColor ?? AppShimmer.highlightColor(context),
      period: config.period,
      direction: config.direction,
      child: child,
    );
  }

  /// Create a pulse animation widget (fade in/out effect)
  static Widget pulse({
    required BuildContext context,
    required Widget child,
    Duration? period,
    Color? baseColor,
    Color? highlightColor,
  }) {
    return _PulseWidget(
      period: period ?? pulsePeriod,
      baseColor: baseColor ?? AppShimmer.baseColor(context),
      highlightColor: highlightColor ?? AppShimmer.highlightColor(context),
      child: child,
    );
  }
}

/// Internal widget for pulse animation effect
class _PulseWidget extends StatefulWidget {
  final Widget child;
  final Duration period;
  final Color baseColor;
  final Color highlightColor;

  const _PulseWidget({
    required this.child,
    required this.period,
    required this.baseColor,
    required this.highlightColor,
  });

  @override
  State<_PulseWidget> createState() => _PulseWidgetState();
}

class _PulseWidgetState extends State<_PulseWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: widget.period, vsync: this)
      ..repeat(reverse: true);

    _animation = Tween<double>(
      begin: 0.3,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final opacity = _animation.value;
        // Create pulse effect by changing color opacity
        final pulseColor =
            Color.lerp(widget.baseColor, widget.highlightColor, opacity) ??
            widget.baseColor;

        return Shimmer.fromColors(
          baseColor: widget.baseColor,
          highlightColor: pulseColor,
          period: widget.period,
          child: widget.child,
        );
      },
    );
  }
}
