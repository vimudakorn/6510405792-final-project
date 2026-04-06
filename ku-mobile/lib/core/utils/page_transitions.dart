import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

enum PageTransitionType {
  none,
  slideRight,
  slideLeft,
  slideBottom,
  slideTop,
  fade,
  scale,
  fadeScale,
}

class PageTransitions {
  PageTransitions._();

  static const Duration defaultDuration = Duration(milliseconds: 300);

  static Page<T> createTransitionPage<T>({
    required BuildContext context,
    required GoRouterState state,
    required Widget child,
    required PageTransitionType transitionType,
    Duration? transitionDuration,
    Duration? reverseTransitionDuration,
    Curve? curve,
  }) {
    // For none transition use CustomTransitionPage that supports secondaryAnimation
    // so the current page can slide out when an external route enters ShellRoute
    // but there is no enter animation (animation has no effect)
    return CustomTransitionPage<T>(
      key: state.pageKey,
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return _buildTransition(
          context: context,
          animation: animation,
          secondaryAnimation:
              secondaryAnimation, // Pass secondaryAnimation
          child: child,
          transitionType: transitionType,
          curve: curve ?? Curves.easeInOut,
        );
      },
      transitionDuration: transitionDuration ?? defaultDuration,
      reverseTransitionDuration: reverseTransitionDuration ?? defaultDuration,
    );
  }

  static Widget _buildTransition({
    required BuildContext context,
    required Animation<double> animation,
    required Animation<double> secondaryAnimation, // Receive for use
    required Widget child,
    required PageTransitionType transitionType,
    required Curve curve,
  }) {
    switch (transitionType) {
      case PageTransitionType.slideRight:
        return _slideTransition(
          animation: animation,
          secondaryAnimation: secondaryAnimation,
          child: child,
          begin: const Offset(1.0, 0.0), // Enter from right
          curve: curve,
        );

      case PageTransitionType.slideLeft:
        return _slideTransition(
          animation: animation,
          secondaryAnimation: secondaryAnimation,
          child: child,
          begin: const Offset(-1.0, 0.0), // Enter from left
          curve: curve,
        );

      case PageTransitionType.slideBottom:
        return _slideTransition(
          animation: animation,
          secondaryAnimation: secondaryAnimation,
          child: child,
          begin: const Offset(0.0, 1.0), // Enter from bottom
          curve: curve,
        );

      case PageTransitionType.slideTop:
        return _slideTransition(
          animation: animation,
          secondaryAnimation: secondaryAnimation,
          child: child,
          begin: const Offset(0.0, -1.0), // Enter from top
          curve: curve,
        );

      // Fade/Scale generally don't need Secondary; customize if special effect needed
      case PageTransitionType.fade:
        return FadeTransition(
          opacity: animation.drive(
            Tween(begin: 0.0, end: 1.0).chain(CurveTween(curve: curve)),
          ),
          child: child,
        );

      case PageTransitionType.scale:
        return ScaleTransition(
          scale: animation.drive(
            Tween(begin: 0.0, end: 1.0).chain(CurveTween(curve: curve)),
          ),
          child: child,
        );

      case PageTransitionType.fadeScale:
        return FadeTransition(
          opacity: animation.drive(
            Tween(begin: 0.0, end: 1.0).chain(CurveTween(curve: curve)),
          ),
          child: ScaleTransition(
            scale: animation.drive(
              Tween(begin: 0.8, end: 1.0).chain(CurveTween(curve: curve)),
            ),
            child: child,
          ),
        );

      case PageTransitionType.none:
        // No enter animation (animation has no effect)
        // Support secondaryAnimation only when external route enters ShellRoute
        // If secondaryAnimation inactive (value = 0.0 and status = dismissed)
        // then same ShellRoute - should not use transition
        if (secondaryAnimation.value == 0.0 &&
            secondaryAnimation.status == AnimationStatus.dismissed) {
          // Same ShellRoute - no transition
          return child;
        }

        // Route to external ShellRoute - use secondaryAnimation to slide out
        return SlideTransition(
          position: secondaryAnimation.drive(
            Tween(
              begin: Offset.zero,
              end: const Offset(-1.0, 0.0), // Slide out to left
            ).chain(CurveTween(curve: curve)),
          ),
          child: child, // No enter animation (show immediately)
        );
    }
  }

  /// Helper: handles both enter and exit animations
  static Widget _slideTransition({
    required Animation<double> animation,
    required Animation<double> secondaryAnimation,
    required Widget child,
    required Offset begin,
    required Curve curve,
  }) {
    // 1. Enter animation (for current page)
    final entryTween = Tween(
      begin: begin,
      end: Offset.zero,
    ).chain(CurveTween(curve: curve));

    // 2. Exit animation (when this page is being covered)
    // Slide in opposite direction of enter (Inverse Direction)
    // e.g. if enter from right (1,0), exit slides left (-1,0) or slight (-0.3) like iOS
    final exitTween = Tween(
      begin: Offset.zero,
      end: Offset(-begin.dx, -begin.dy), // Negate
    ).chain(CurveTween(curve: curve));

    return SlideTransition(
      position: secondaryAnimation.drive(
        exitTween,
      ), // Slide this page out when new page covers
      child: SlideTransition(
        position: animation.drive(
          entryTween,
        ), // Slide this page in when pushed
        child: child,
      ),
    );
  }
}
