import 'package:flutter/material.dart';
import 'package:mobile_app/core/utils/media_url_resolver.dart';

/// Shared circle avatar with image + initials fallback.
class AppCircleAvatar extends StatelessWidget {
  const AppCircleAvatar({
    super.key,
    required this.displayName,
    this.imageUrl,
    required this.radius,
    this.backgroundColor,
    this.textStyle,
  });

  final String displayName;
  final String? imageUrl;
  final double radius;
  final Color? backgroundColor;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final resolvedUrl = resolveMediaUrl(imageUrl);
    final hasImage = resolvedUrl != null && resolvedUrl.isNotEmpty;
    final initial = _avatarInitial(displayName);

    return CircleAvatar(
      radius: radius,
      backgroundColor: backgroundColor ?? Colors.grey.shade200,
      backgroundImage: hasImage ? NetworkImage(resolvedUrl) : null,
      child: hasImage
          ? null
          : (initial.isNotEmpty
                ? Text(
                    initial,
                    style: textStyle ?? Theme.of(context).textTheme.bodySmall,
                  )
                : Icon(
                    Icons.person_outline,
                    size: radius,
                    color: Colors.grey[600],
                  )),
    );
  }

  static String _avatarInitial(String text) {
    final normalized = text.trim();
    if (normalized.isEmpty) return '';

    // Thai: pick first consonant (skip leading vowels/marks).
    final thaiConsonant = RegExp(r'[ก-ฮ]');
    for (final rune in normalized.runes) {
      final char = String.fromCharCode(rune);
      if (thaiConsonant.hasMatch(char)) {
        return char;
      }
    }

    // Non-Thai: pick first letter/number.
    final latinOrDigit = RegExp(r'[A-Za-z0-9]');
    for (final rune in normalized.runes) {
      final char = String.fromCharCode(rune);
      if (latinOrDigit.hasMatch(char)) {
        return char.toUpperCase();
      }
    }

    return normalized.characters.first;
  }
}
