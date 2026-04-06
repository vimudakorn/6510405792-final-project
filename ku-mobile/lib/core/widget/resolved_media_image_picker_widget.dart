import 'package:flutter/material.dart';
import 'package:mobile_app/core/utils/media_url_resolver.dart';
import 'package:mobile_app/core/widget/form_image_picker_widget.dart';

/// Wraps [FormImagePickerWidget] with the same rules as the menu form:
/// - API / relative media paths → [resolveMediaUrl] + network image
/// - Gallery / camera / `file:` / `content:` / absolute paths → local preview
class ResolvedMediaImagePickerWidget extends StatelessWidget {
  const ResolvedMediaImagePickerWidget({
    super.key,
    required this.imagePath,
    required this.onImagePicked,
    required this.onImageRemoved,
    this.label,
    this.placeholderText,
    this.hintText,
    this.showHintText = true,
    this.shape = BoxShape.rectangle,
    this.size,
    this.width,
    this.height,
    this.borderRadius,
    this.placeholderIcon,
    this.placeholderIconSize,
    this.placeholderIconColor,
    this.emptyPlaceholderBuilder,
  });

  final String? imagePath;
  final void Function(String path) onImagePicked;
  final VoidCallback onImageRemoved;
  final String? label;
  final String? placeholderText;
  final String? hintText;
  final bool showHintText;
  final BoxShape shape;
  final double? size;
  final double? width;
  final double? height;
  final double? borderRadius;
  final IconData? placeholderIcon;
  final double? placeholderIconSize;
  final Color? placeholderIconColor;
  final Widget Function(BuildContext context)? emptyPlaceholderBuilder;

  @override
  Widget build(BuildContext context) {
    final raw = imagePath;
    if (raw == null || raw.trim().isEmpty) {
      return FormImagePickerWidget(
        label: label,
        imagePath: null,
        onImagePicked: onImagePicked,
        onImageRemoved: onImageRemoved,
        placeholderText: placeholderText,
        hintText: hintText,
        showHintText: showHintText,
        shape: shape,
        size: size,
        width: width,
        height: height,
        borderRadius: borderRadius,
        placeholderIcon: placeholderIcon,
        placeholderIconSize: placeholderIconSize,
        placeholderIconColor: placeholderIconColor,
        isNetworkImage: false,
        emptyPlaceholderBuilder: emptyPlaceholderBuilder,
      );
    }

    final isLocal = isDeviceLocalImagePath(raw);
    final resolvedUrl = isLocal ? null : resolveMediaUrl(raw);
    final displayPath = resolvedUrl ?? deviceLocalImagePathForFile(raw);

    return FormImagePickerWidget(
      label: label,
      imagePath: displayPath,
      onImagePicked: onImagePicked,
      onImageRemoved: onImageRemoved,
      placeholderText: placeholderText,
      hintText: hintText,
      showHintText: showHintText,
      shape: shape,
      size: size,
      width: width,
      height: height,
      borderRadius: borderRadius,
      placeholderIcon: placeholderIcon,
      placeholderIconSize: placeholderIconSize,
      placeholderIconColor: placeholderIconColor,
      isNetworkImage: resolvedUrl != null && resolvedUrl.isNotEmpty,
      emptyPlaceholderBuilder: emptyPlaceholderBuilder,
    );
  }
}
