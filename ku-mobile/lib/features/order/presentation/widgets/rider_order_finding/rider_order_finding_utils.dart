import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Height of two lines of body text; used for address text and connector layout.
double twoLineHeight(BuildContext context) {
  final style = Theme.of(context).textTheme.bodyMedium ?? const TextStyle();
  final fontSize = style.fontSize ?? 14.0;
  final height = style.height ?? 1.2;
  return fontSize * height * 2;
}

/// Height of the first row (icon + text), used to compute the connector line.
double firstRowHeight(BuildContext context) {
  return 2.h + 20.sp + twoLineHeight(context);
}

/// Height of the connector line from the center of record_circle to the center of location icon.
double connectorLineHeight(BuildContext context) {
  final firstIconCenterY = 10.sp;
  final secondIconCenterY = firstRowHeight(context) + 9.h + 2.h + 10.sp;
  return secondIconCenterY - firstIconCenterY;
}
