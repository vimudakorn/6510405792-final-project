import 'package:flutter/material.dart';

/// Extension methods for BuildContext
extension ContextExtensions on BuildContext {
  // Navigation
  
  /// Pop current route
  void pop<T>([T? result]) => Navigator.of(this).pop(result);
  
  /// Push new route
  Future<T?> push<T>(Widget page) => Navigator.of(this).push<T>(
        MaterialPageRoute(builder: (_) => page),
      );
  
  /// Push and remove until
  Future<T?> pushAndRemoveUntil<T>(
    Widget page,
    bool Function(Route<dynamic>) predicate,
  ) =>
      Navigator.of(this).pushAndRemoveUntil<T>(
        MaterialPageRoute(builder: (_) => page),
        predicate,
      );
  
  /// Push replacement
  Future<T?> pushReplacement<T, TO>(Widget page, {TO? result}) =>
      Navigator.of(this).pushReplacement<T, TO>(
        MaterialPageRoute(builder: (_) => page),
        result: result,
      );
  
  /// Push named route
  Future<T?> pushNamed<T>(String routeName, {Object? arguments}) =>
      Navigator.of(this).pushNamed<T>(routeName, arguments: arguments);
  
  // Theme
  
  /// Get current theme
  ThemeData get theme => Theme.of(this);
  
  /// Get text theme
  TextTheme get textTheme => Theme.of(this).textTheme;
  
  /// Get color scheme
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  
  /// Check if dark mode
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
  
  /// Get primary color
  Color get primaryColor => Theme.of(this).primaryColor;
  
  /// Get background color
  Color get backgroundColor => Theme.of(this).scaffoldBackgroundColor;
  
  // MediaQuery
  
  /// Get screen size
  Size get screenSize => MediaQuery.of(this).size;
  
  /// Get screen width
  double get screenWidth => MediaQuery.of(this).size.width;
  
  /// Get screen height
  double get screenHeight => MediaQuery.of(this).size.height;
  
  /// Get device pixel ratio
  double get devicePixelRatio => MediaQuery.of(this).devicePixelRatio;
  
  /// Get text scale factor
  double get textScaleFactor => MediaQuery.of(this).textScaleFactor;
  
  /// Get safe area padding
  EdgeInsets get padding => MediaQuery.of(this).padding;
  
  /// Get view insets (keyboard height, etc.)
  EdgeInsets get viewInsets => MediaQuery.of(this).viewInsets;
  
  /// Check if keyboard is visible
  bool get isKeyboardVisible => MediaQuery.of(this).viewInsets.bottom > 0;
  
  /// Get status bar height
  double get statusBarHeight => MediaQuery.of(this).padding.top;
  
  /// Get bottom navigation bar height
  double get bottomBarHeight => MediaQuery.of(this).padding.bottom;
  
  // Screen size helpers
  
  /// Check if screen is small (width < 600)
  bool get isSmallScreen => screenWidth < 600;
  
  /// Check if screen is medium (600 <= width < 900)
  bool get isMediumScreen => screenWidth >= 600 && screenWidth < 900;
  
  /// Check if screen is large (width >= 900)
  bool get isLargeScreen => screenWidth >= 900;
  
  /// Check if portrait orientation
  bool get isPortrait => screenHeight > screenWidth;
  
  /// Check if landscape orientation
  bool get isLandscape => screenWidth > screenHeight;
  
  // Dialogs & Snackbars
  
  /// Show snackbar
  void showSnackBar(
    String message, {
    Duration duration = const Duration(seconds: 3),
    SnackBarAction? action,
    Color? backgroundColor,
  }) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: duration,
        action: action,
        backgroundColor: backgroundColor,
      ),
    );
  }
  
  /// Show error snackbar
  void showErrorSnackBar(String message) {
    showSnackBar(
      message,
      backgroundColor: colorScheme.error,
    );
  }
  
  /// Show success snackbar
  void showSuccessSnackBar(String message) {
    showSnackBar(
      message,
      backgroundColor: Colors.green,
    );
  }
  
  /// Show dialog
  Future<T?> showAppDialog<T>({
    required Widget child,
    bool barrierDismissible = true,
  }) {
    return showDialog<T>(
      context: this,
      barrierDismissible: barrierDismissible,
      builder: (_) => child,
    );
  }
  
  /// Show confirmation dialog
  Future<bool> showConfirmDialog({
    required String title,
    required String message,
    String confirmText = 'Confirm',
    String cancelText = 'Cancel',
  }) async {
    final result = await showDialog<bool>(
      context: this,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(cancelText),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(confirmText),
          ),
        ],
      ),
    );
    
    return result ?? false;
  }
  
  /// Hide keyboard
  void hideKeyboard() {
    FocusScope.of(this).unfocus();
  }
  
  /// Request focus
  void requestFocus(FocusNode node) {
    FocusScope.of(this).requestFocus(node);
  }
}

