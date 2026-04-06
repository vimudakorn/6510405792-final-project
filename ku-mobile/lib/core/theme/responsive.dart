import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_framework.dart';

class ResponsiveConfig {
  static const double mobileBreakpoint = 450;
  static const double tabletBreakpoint = 800;
  static const double desktopBreakpoint = 1920;

  static List<Breakpoint> get breakpoints => [
    const Breakpoint(start: 0, end: mobileBreakpoint, name: MOBILE),
    const Breakpoint(
      start: mobileBreakpoint + 1,
      end: tabletBreakpoint,
      name: TABLET,
    ),
    const Breakpoint(
      start: tabletBreakpoint + 1,
      end: desktopBreakpoint,
      name: DESKTOP,
    ),
    const Breakpoint(
      start: desktopBreakpoint + 1,
      end: double.infinity,
      name: '4K',
    ),
  ];

  static bool isMobile(BuildContext context) =>
      ResponsiveBreakpoints.of(context).smallerThan(TABLET);

  static bool isTablet(BuildContext context) =>
      ResponsiveBreakpoints.of(context).between(TABLET, DESKTOP);

  static bool isDesktop(BuildContext context) =>
      ResponsiveBreakpoints.of(context).largerThan(DESKTOP);

  static double getScreenWidth(BuildContext context) =>
      MediaQuery.of(context).size.width;

  static double getScreenHeight(BuildContext context) =>
      MediaQuery.of(context).size.height;
}
