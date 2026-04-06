import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LogoWidget extends ConsumerWidget {
  const LogoWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Check if dark mode is enabled (including system mode)
    // final themeMode = ref.watch(themeNotifierProvider);
    final themeMode = ThemeMode.light;
    final isDarkMode =
        themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system &&
            MediaQuery.of(context).platformBrightness == Brightness.dark);

    // Choose appropriate image based on theme
    final imagePath = isDarkMode
        ? 'assets/images/logo.png'
        : 'assets/images/logo.png';

    return Column(
      children: [
        SizedBox(
          height: 90.h,
          width: 90.w,
          child: Image.asset(imagePath, fit: BoxFit.contain),
        ),
      ],
    );
  }
}
