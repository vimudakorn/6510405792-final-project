import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'app_colors.dart';

class AppText {
  AppText._();

  // Text colors (delegated from AppColors)
  static const Color _primaryTextLight = AppColors.primaryTextLight;
  static const Color _secondaryTextLight = AppColors.secondaryTextLight;

  // Context-aware color getters
  static Color primaryTextColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? AppColors.primaryTextDark
        : AppColors.primaryTextLight;
  }

  static Color secondaryTextColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? AppColors.secondaryTextDark
        : AppColors.secondaryTextLight;
  }

  /// Slightly darker than secondary text color (for better contrast on secondary content).
  static Color secondaryTextColorDarker(BuildContext context) {
    final secondary = secondaryTextColor(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Color.lerp(
          secondary,
          isDark ? Colors.black : AppColors.primaryTextLight,
          0.35,
        ) ??
        secondary;
  }

  // Headers
  static TextStyle h1([BuildContext? context]) => TextStyle(
    fontSize: 32.sp,
    fontWeight: FontWeight.bold,
    color: context != null ? primaryTextColor(context) : _primaryTextLight,
    height: 1.2,
  );

  static TextStyle h2([BuildContext? context]) => TextStyle(
    fontSize: 28.sp,
    fontWeight: FontWeight.bold,
    color: context != null ? primaryTextColor(context) : _primaryTextLight,
    height: 1.3,
  );

  static TextStyle h3([BuildContext? context]) => TextStyle(
    fontSize: 24.sp,
    fontWeight: FontWeight.w900,
    color: context != null ? primaryTextColor(context) : _primaryTextLight,
    height: 1.3,
  );

  static TextStyle h4([BuildContext? context]) => TextStyle(
    fontSize: 20.sp,
    fontWeight: FontWeight.w600,
    color: context != null ? primaryTextColor(context) : _primaryTextLight,
    height: 1.4,
  );

  static TextStyle h5([BuildContext? context]) => TextStyle(
    fontSize: 18.sp,
    fontWeight: FontWeight.w500,
    color: context != null ? primaryTextColor(context) : _primaryTextLight,
    height: 1.4,
  );

  static TextStyle h6([BuildContext? context]) => TextStyle(
    fontSize: 15.sp,
    fontWeight: FontWeight.w500,
    color: context != null ? primaryTextColor(context) : _primaryTextLight,
    height: 1.4,
  );

  // Body Text
  static TextStyle bodyLarge([BuildContext? context]) => TextStyle(
    fontSize: 16.sp,
    fontWeight: FontWeight.normal,
    color: context != null ? primaryTextColor(context) : _primaryTextLight,
    height: 1.5,
  );

  static TextStyle bodyMedium([BuildContext? context]) => TextStyle(
    fontSize: 14.sp,
    fontWeight: FontWeight.normal,
    color: context != null ? primaryTextColor(context) : _primaryTextLight,
    height: 1.5,
  );

  static TextStyle bodySmall([BuildContext? context]) => TextStyle(
    fontSize: 12.sp,
    fontWeight: FontWeight.normal,
    color: context != null ? secondaryTextColor(context) : _secondaryTextLight,
    height: 1.4,
  );

  // Label Text
  static TextStyle labelLarge([BuildContext? context]) => TextStyle(
    fontSize: 14.sp,
    fontWeight: FontWeight.w500,
    color: context != null ? secondaryTextColor(context) : _secondaryTextLight,
    height: 1.3,
  );

  static TextStyle labelMedium([BuildContext? context]) => TextStyle(
    fontSize: 12.sp,
    fontWeight: FontWeight.w500,
    color: context != null ? secondaryTextColor(context) : _secondaryTextLight,
    height: 1.3,
  );

  static TextStyle labelSmall([BuildContext? context]) => TextStyle(
    fontSize: 10.sp,
    fontWeight: FontWeight.w500,
    color: context != null ? secondaryTextColor(context) : _secondaryTextLight,
    height: 1.2,
  );

  // Display Text (for large text like welcome messages)
  static TextStyle displayLarge([BuildContext? context]) => TextStyle(
    fontSize: 40.sp,
    fontWeight: FontWeight.bold,
    color: context != null ? primaryTextColor(context) : _primaryTextLight,
    height: 1.1,
  );

  static TextStyle displayMedium([BuildContext? context]) => TextStyle(
    fontSize: 36.sp,
    fontWeight: FontWeight.bold,
    color: context != null ? primaryTextColor(context) : _primaryTextLight,
    height: 1.2,
  );

  static TextStyle displaySmall([BuildContext? context]) => TextStyle(
    fontSize: 32.sp,
    fontWeight: FontWeight.w600,
    color: context != null ? primaryTextColor(context) : _primaryTextLight,
    height: 1.2,
  );

  // Button Text
  static TextStyle button([Color? color]) => TextStyle(
    fontSize: 14.sp,
    fontWeight: FontWeight.w500,
    color: color ?? Colors.white,
    height: 1.2,
  );

  static TextStyle buttonSmall([Color? color]) => TextStyle(
    fontSize: 14.sp,
    fontWeight: FontWeight.w500,
    color: color ?? Colors.white,
    height: 1.2,
  );

  // Caption and Helper Text
  static TextStyle caption([BuildContext? context]) => TextStyle(
    fontSize: 12.sp,
    fontWeight: FontWeight.normal,
    color: context != null ? secondaryTextColor(context) : _secondaryTextLight,
    height: 1.3,
  );

  static TextStyle overline([BuildContext? context]) => TextStyle(
    fontSize: 10.sp,
    fontWeight: FontWeight.w500,
    color: context != null ? secondaryTextColor(context) : _secondaryTextLight,
    height: 1.2,
    letterSpacing: 1.5,
  );

  // Form Text
  static TextStyle inputLabel([BuildContext? context]) => TextStyle(
    fontSize: 14.sp,
    fontWeight: FontWeight.w500,
    color: context != null ? primaryTextColor(context) : _primaryTextLight,
    height: 1.3,
  );

  static TextStyle inputText([BuildContext? context]) => TextStyle(
    fontSize: 16.sp,
    fontWeight: FontWeight.normal,
    color: context != null ? primaryTextColor(context) : _primaryTextLight,
    height: 1.4,
  );

  static TextStyle inputHint([BuildContext? context]) => TextStyle(
    fontSize: 16.sp,
    fontWeight: FontWeight.normal,
    color: context != null ? secondaryTextColor(context) : _secondaryTextLight,
    height: 1.4,
  );

  static TextStyle get inputError => TextStyle(
    fontSize: 12.sp,
    fontWeight: FontWeight.normal,
    color: Colors.red,
    height: 1.3,
  );

  // Special styles
  static TextStyle get link => TextStyle(
    fontSize: 14.sp,
    fontWeight: FontWeight.w500,
    color: AppColors.primary,
    height: 1.3,
    decoration: TextDecoration.underline,
  );

  static TextStyle get linkButton => TextStyle(
    fontSize: 14.sp,
    fontWeight: FontWeight.w600,
    color: AppColors.primary,
    height: 1.3,
  );

  // Status Text
  static TextStyle get success => TextStyle(
    fontSize: 14.sp,
    fontWeight: FontWeight.w500,
    color: Colors.green,
    height: 1.3,
  );

  static TextStyle get warning => TextStyle(
    fontSize: 14.sp,
    fontWeight: FontWeight.w500,
    color: Colors.orange,
    height: 1.3,
  );

  static TextStyle get error => TextStyle(
    fontSize: 14.sp,
    fontWeight: FontWeight.w500,
    color: Colors.red,
    height: 1.3,
  );

  static TextStyle get info => TextStyle(
    fontSize: 14.sp,
    fontWeight: FontWeight.w500,
    color: Colors.blue,
    height: 1.3,
  );

  // Logo and brand text
  static TextStyle get logoTitle => TextStyle(
    fontSize: 28.sp,
    fontWeight: FontWeight.bold,
    color: AppColors.primary,
    height: 1.2,
    letterSpacing: -0.5,
  );

  static TextStyle logoSubtitle([BuildContext? context]) => TextStyle(
    fontSize: 14.sp,
    fontWeight: FontWeight.normal,
    color: context != null ? secondaryTextColor(context) : _secondaryTextLight,
    height: 1.3,
    letterSpacing: 0.5,
  );

  // Helper methods for customization
  static TextStyle withColor(TextStyle style, Color color) {
    return style.copyWith(color: color);
  }

  static TextStyle withWeight(TextStyle style, FontWeight weight) {
    return style.copyWith(fontWeight: weight);
  }

  static TextStyle withSize(TextStyle style, double size) {
    return style.copyWith(fontSize: size.sp);
  }

  static TextStyle withHeight(TextStyle style, double height) {
    return style.copyWith(height: height);
  }

  // Convenience getters for common styles without context
  static TextStyle get h1Default => h1();
  static TextStyle get h2Default => h2();
  static TextStyle get h3Default => h3();
  static TextStyle get h4Default => h4();
  static TextStyle get h5Default => h5();
  static TextStyle get h6Default => h6();
  static TextStyle get bodyLargeDefault => bodyLarge();
  static TextStyle get bodyMediumDefault => bodyMedium();
  static TextStyle get bodySmallDefault => bodySmall();
  static TextStyle get labelLargeDefault => labelLarge();
  static TextStyle get labelMediumDefault => labelMedium();
  static TextStyle get labelSmallDefault => labelSmall();
  static TextStyle get displayLargeDefault => displayLarge();
  static TextStyle get displayMediumDefault => displayMedium();
  static TextStyle get displaySmallDefault => displaySmall();
  static TextStyle get captionDefault => caption();
  static TextStyle get overlineDefault => overline();
  static TextStyle get inputLabelDefault => inputLabel();
  static TextStyle get inputTextDefault => inputText();
  static TextStyle get inputHintDefault => inputHint();
  static TextStyle get logoSubtitleDefault => logoSubtitle();
}
