import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Widget to show snackbar at the top of the screen
class TopSnackBar {
  /// Show snackbar at the top of the screen
  static void show(
    BuildContext context,
    String message, {
    Color backgroundColor = Colors.red,
    Duration duration = const Duration(seconds: 3),
  }) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    late OverlayEntry overlayEntry;
    var removed = false;

    void safeRemove() {
      if (removed) return;
      try {
        overlayEntry.remove();
      } catch (_) {
        // Already removed, route popped, or overlay disposed.
      } finally {
        removed = true;
      }
    }

    overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: MediaQuery.of(context).padding.top + 10.h,
        left: 20.w,
        right: 20.w,
        child: Material(
          color: Colors.transparent,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            builder: (context, value, child) {
              return Transform.translate(
                offset: Offset(0, -50 * (1 - value)),
                child: Opacity(opacity: value, child: child),
              );
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      message,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: safeRemove,
                    child: Icon(Icons.close, color: Colors.white, size: 20.sp),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    overlay.insert(overlayEntry);

    Future.delayed(duration, safeRemove);
  }

  /// Show after the current route is popped. Capture [navigator] **before** calling `pop`.
  static void _showAfterPop(
    NavigatorState navigator,
    String message, {
    required Color backgroundColor,
    Duration duration = const Duration(seconds: 3),
  }) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = navigator.overlay?.context;
      if (ctx == null || !ctx.mounted) return;
      show(ctx, message, backgroundColor: backgroundColor, duration: duration);
    });
  }

  static void showSuccessAfterPop(
    NavigatorState navigator,
    String message, {
    Duration duration = const Duration(seconds: 3),
  }) {
    _showAfterPop(
      navigator,
      message,
      backgroundColor: Colors.green,
      duration: duration,
    );
  }

  static void showErrorAfterPop(
    NavigatorState navigator,
    String message, {
    Duration duration = const Duration(seconds: 3),
  }) {
    _showAfterPop(
      navigator,
      message,
      backgroundColor: Colors.red,
      duration: duration,
    );
  }

  /// Show success snackbar at the top
  static void showSuccess(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 3),
  }) {
    show(context, message, backgroundColor: Colors.green, duration: duration);
  }

  /// Show error snackbar at the top
  static void showError(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 3),
  }) {
    show(context, message, backgroundColor: Colors.red, duration: duration);
  }
}
