import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'top_snackbar.dart';

/// Form image picker widget with support for circle and rectangle shapes
/// This widget supports both local file paths and network URLs
/// Supports both single and multiple image selection
class FormImagePickerWidget extends StatefulWidget {
  final String? imagePath;
  final List<String>? imagePaths; // For multiple selection
  final Function(String)? onImagePicked; // For single selection
  final Function(List<String>)? onImagesPicked; // For multiple selection
  final VoidCallback? onImageRemoved; // For removing image (single)
  final String? label;
  final String? placeholderText; // Placeholder text in container
  final String? hintText; // Text below (default: tap to select image)
  final bool showHintText; // Whether to show hintText
  final IconData? placeholderIcon;
  final double? placeholderIconSize;
  final Color? placeholderIconColor;
  final BoxShape shape;
  final double? size;
  final double? width;
  final double? height;
  final bool isNetworkImage;
  final double? borderRadius;
  final bool allowMultiple; // Whether to allow multiple selection
  final int? maxImages; // Max number of images (for multiple)
  final int maxWidth; // Max width
  final int maxHeight; // Max height
  final int imageQuality; // Image quality (0-100)
  /// When there is no image, replaces the default icon/text placeholder (e.g. initials avatar).
  final Widget Function(BuildContext context)? emptyPlaceholderBuilder;

  const FormImagePickerWidget({
    super.key,
    this.imagePath,
    this.imagePaths,
    this.onImagePicked,
    this.onImagesPicked,
    this.onImageRemoved,
    this.label,
    this.placeholderText,
    this.hintText,
    this.showHintText = true,
    this.placeholderIcon,
    this.placeholderIconSize,
    this.placeholderIconColor,
    this.shape = BoxShape.rectangle,
    this.size,
    this.width,
    this.height,
    this.isNetworkImage = false,
    this.borderRadius,
    this.allowMultiple = false,
    this.maxImages,
    this.maxWidth = 1024,
    this.maxHeight = 1024,
    this.imageQuality = 85,
    this.emptyPlaceholderBuilder,
  });

  @override
  State<FormImagePickerWidget> createState() => _FormImagePickerWidgetState();
}

class _FormImagePickerWidgetState extends State<FormImagePickerWidget> {
  final ImagePicker _imagePicker = ImagePicker();

  Future<void> _pickImage() async {
    try {
      final hasImage = widget.imagePath != null && widget.imagePath!.isNotEmpty;
      final hasImages =
          widget.imagePaths != null && widget.imagePaths!.isNotEmpty;
      final showDeleteOption =
          (hasImage || hasImages) && widget.onImageRemoved != null;

      // Show native OS modal bottom sheet
      if (Platform.isIOS) {
        // iOS: Use CupertinoActionSheet
        final result = await showCupertinoModalPopup<String>(
          context: context,
          builder: (context) => CupertinoActionSheet(
            title: const Text('เลือกรูปภาพ'),
            actions: [
              CupertinoActionSheetAction(
                onPressed: () => Navigator.pop(context, 'gallery'),
                child: const Text('เลือกรูปจากแกลเลอรี'),
              ),
              CupertinoActionSheetAction(
                onPressed: () => Navigator.pop(context, 'camera'),
                child: const Text('ถ่ายรูป'),
              ),
              if (showDeleteOption)
                CupertinoActionSheetAction(
                  isDestructiveAction: true,
                  onPressed: () => Navigator.pop(context, 'delete'),
                  child: const Text('ลบรูป'),
                ),
            ],
            cancelButton: CupertinoActionSheetAction(
              onPressed: () => Navigator.pop(context),
              child: const Text('ยกเลิก'),
            ),
          ),
        );

        if (result == null) return;

        if (result == 'delete') {
          widget.onImageRemoved?.call();
          return;
        }

        final source = result == 'gallery'
            ? ImageSource.gallery
            : ImageSource.camera;

        if (widget.allowMultiple) {
          // Multiple selection
          final List<XFile> images = await _imagePicker.pickMultiImage(
            maxWidth: widget.maxWidth.toDouble(),
            maxHeight: widget.maxHeight.toDouble(),
            imageQuality: widget.imageQuality,
          );

          if (images.isNotEmpty) {
            final List<String> paths = images.map((e) => e.path).toList();
            if (widget.maxImages != null && paths.length > widget.maxImages!) {
              if (mounted) {
                TopSnackBar.showError(
                  context,
                  'สามารถเลือกรูปได้สูงสุด ${widget.maxImages} รูป',
                );
              }
              return;
            }
            widget.onImagesPicked?.call(paths);
          }
        } else {
          // Single selection
          final XFile? image = await _imagePicker.pickImage(
            source: source,
            maxWidth: widget.maxWidth.toDouble(),
            maxHeight: widget.maxHeight.toDouble(),
            imageQuality: widget.imageQuality,
          );

          if (image != null) {
            widget.onImagePicked?.call(image.path);
          }
        }
      } else {
        // Android: Use native Material bottom sheet
        final result = await showModalBottomSheet<String>(
          context: context,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          builder: (context) => SafeArea(
            child: Wrap(
              children: [
                ListTile(
                  leading: const Icon(Icons.photo_library),
                  title: const Text('เลือกรูปจากแกลเลอรี'),
                  onTap: () => Navigator.pop(context, 'gallery'),
                ),
                ListTile(
                  leading: const Icon(Icons.camera_alt),
                  title: const Text('ถ่ายรูป'),
                  onTap: () => Navigator.pop(context, 'camera'),
                ),
                if (showDeleteOption) ...[
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.delete, color: Colors.red),
                    title: const Text(
                      'ลบรูป',
                      style: TextStyle(color: Colors.red),
                    ),
                    onTap: () => Navigator.pop(context, 'delete'),
                  ),
                ],
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.cancel),
                  title: const Text('ยกเลิก'),
                  onTap: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        );

        if (result == null) return;

        if (result == 'delete') {
          widget.onImageRemoved?.call();
          return;
        }

        final source = result == 'gallery'
            ? ImageSource.gallery
            : ImageSource.camera;

        if (widget.allowMultiple) {
          // Multiple selection
          final List<XFile> images = await _imagePicker.pickMultiImage(
            maxWidth: widget.maxWidth.toDouble(),
            maxHeight: widget.maxHeight.toDouble(),
            imageQuality: widget.imageQuality,
          );

          if (images.isNotEmpty) {
            final List<String> paths = images.map((e) => e.path).toList();
            if (widget.maxImages != null && paths.length > widget.maxImages!) {
              if (mounted) {
                TopSnackBar.showError(
                  context,
                  'สามารถเลือกรูปได้สูงสุด ${widget.maxImages} รูป',
                );
              }
              return;
            }
            widget.onImagesPicked?.call(paths);
          }
        } else {
          // Single selection
          final XFile? image = await _imagePicker.pickImage(
            source: source,
            maxWidth: widget.maxWidth.toDouble(),
            maxHeight: widget.maxHeight.toDouble(),
            imageQuality: widget.imageQuality,
          );

          if (image != null) {
            widget.onImagePicked?.call(image.path);
          }
        }
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
      if (mounted) {
        TopSnackBar.showError(
          context,
          'เกิดข้อผิดพลาดในการเลือกรูปภาพ: ${e.toString()}',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final hasImage = widget.imagePath != null && widget.imagePath!.isNotEmpty;
    final hasImages =
        widget.imagePaths != null && widget.imagePaths!.isNotEmpty;

    // Set size according to shape
    final double resolvedWidth = widget.shape == BoxShape.circle
        ? (widget.size ?? 100.w)
        : (widget.width ?? (widget.size ?? double.infinity));
    final double resolvedHeight = widget.shape == BoxShape.circle
        ? (widget.size ?? 100.w)
        : (widget.height ?? (widget.size ?? 200.h));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null) ...[
          Text(
            widget.label!,
            style: AppText.h6(context).copyWith(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 12.h),
        ],
        Center(
          child: Container(
            width: resolvedWidth,
            height: resolvedHeight,
            decoration: BoxDecoration(
              color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
              shape: widget.shape,
              borderRadius: widget.shape == BoxShape.rectangle
                  ? BorderRadius.circular(widget.borderRadius ?? 12.r)
                  : null,
              border: Border.all(
                color: isDark ? AppColors.borderDark : AppColors.borderLight,
              ),
            ),
            child: (hasImage || hasImages)
                ? Stack(
                    children: [
                      // Image widget - wrap with GestureDetector to allow tap
                      GestureDetector(
                        onTap: _pickImage,
                        child: _buildImage(
                          context,
                          isDark,
                          resolvedWidth,
                          resolvedHeight,
                        ),
                      ),
                      // Edit button overlay (rectangle only)
                      if (widget.shape == BoxShape.rectangle)
                        Positioned(
                          top: 8.h,
                          right: 8.w,
                          child: IconButton(
                            icon: const Icon(Icons.edit, color: Colors.white),
                            onPressed: _pickImage,
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.black54,
                            ),
                          ),
                        ),
                    ],
                  )
                : InkWell(
                    onTap: _pickImage,
                    borderRadius: widget.shape == BoxShape.rectangle
                        ? BorderRadius.circular(widget.borderRadius ?? 12.r)
                        : null,
                    child: widget.emptyPlaceholderBuilder != null
                        ? widget.emptyPlaceholderBuilder!(context)
                        : _buildPlaceholder(context, isDark),
                  ),
          ),
        ),
        if (widget.showHintText) ...[
          SizedBox(height: 8.h),
          Center(
            child: Text(
              widget.hintText ?? 'แตะเพื่อเลือกรูป',
              style: AppText.bodySmall(
                context,
              ).copyWith(color: AppColors.secondaryTextLight),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildImage(
    BuildContext context,
    bool isDark,
    double width,
    double height,
  ) {
    // If multiple images, show first one
    final String? pathToShow =
        widget.imagePath ??
        (widget.imagePaths != null && widget.imagePaths!.isNotEmpty
            ? widget.imagePaths!.first
            : null);

    if (pathToShow == null) {
      return _buildPlaceholder(context, isDark);
    }

    if (widget.isNetworkImage) {
      return _buildNetworkImage(context, isDark, width, height, pathToShow);
    } else {
      return _buildLocalImage(context, isDark, width, height, pathToShow);
    }
  }

  Widget _buildNetworkImage(
    BuildContext context,
    bool isDark,
    double width,
    double height,
    String imagePath,
  ) {
    final imageWidget = widget.shape == BoxShape.circle
        ? ClipOval(
            child: Image.network(
              imagePath,
              fit: BoxFit.cover,
              width: width,
              height: height,
              errorBuilder: (context, error, stackTrace) {
                return _buildPlaceholder(context, isDark);
              },
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Center(
                  child: CircularProgressIndicator(
                    value: loadingProgress.expectedTotalBytes != null
                        ? loadingProgress.cumulativeBytesLoaded /
                              loadingProgress.expectedTotalBytes!
                        : null,
                  ),
                );
              },
            ),
          )
        : ClipRRect(
            borderRadius: BorderRadius.circular(widget.borderRadius ?? 12.r),
            child: Image.network(
              imagePath,
              fit: BoxFit.cover,
              width: width,
              height: height,
              errorBuilder: (context, error, stackTrace) {
                return _buildPlaceholder(context, isDark);
              },
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Center(
                  child: CircularProgressIndicator(
                    value: loadingProgress.expectedTotalBytes != null
                        ? loadingProgress.cumulativeBytesLoaded /
                              loadingProgress.expectedTotalBytes!
                        : null,
                  ),
                );
              },
            ),
          );

    return imageWidget;
  }

  Widget _buildLocalImage(
    BuildContext context,
    bool isDark,
    double width,
    double height,
    String imagePath,
  ) {
    var pathForFile = imagePath;
    if (pathForFile.startsWith('file://')) {
      pathForFile = Uri.parse(pathForFile).toFilePath();
    }

    if (pathForFile.startsWith('content://')) {
      return _ContentUriImage(
        uri: pathForFile,
        shape: widget.shape,
        borderRadius: widget.borderRadius ?? 12.r,
        width: width,
        height: height,
        placeholder: _buildPlaceholder(context, isDark),
      );
    }

    final file = File(pathForFile);
    if (!file.existsSync()) {
      return _buildPlaceholder(context, isDark);
    }

    final imageWidget = widget.shape == BoxShape.circle
        ? ClipOval(
            child: Image.file(
              file,
              fit: BoxFit.cover,
              width: width,
              height: height,
              errorBuilder: (context, error, stackTrace) {
                return _buildPlaceholder(context, isDark);
              },
            ),
          )
        : ClipRRect(
            borderRadius: BorderRadius.circular(widget.borderRadius ?? 12.r),
            child: Image.file(
              file,
              fit: BoxFit.cover,
              width: width,
              height: height,
              errorBuilder: (context, error, stackTrace) {
                return _buildPlaceholder(context, isDark);
              },
            ),
          );

    return imageWidget;
  }

  Widget _buildPlaceholder(BuildContext context, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        shape: widget.shape,
        borderRadius: widget.shape == BoxShape.rectangle
            ? BorderRadius.circular(widget.borderRadius ?? 12.r)
            : null,
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              widget.placeholderIcon ?? Icons.add_photo_alternate,
              size: (widget.placeholderIconSize ?? 48).sp,
              color:
                  widget.placeholderIconColor ?? AppColors.secondaryTextLight,
            ),
            SizedBox(height: 8.h),
            Text(
              widget.placeholderText ?? widget.label ?? 'เพิ่มรูปภาพ',
              style: AppText.bodySmall(
                context,
              ).copyWith(color: AppColors.secondaryTextLight),
            ),
          ],
        ),
      ),
    );
  }
}

/// Android gallery may return `content://` URIs; [Image.file] cannot load them.
class _ContentUriImage extends StatefulWidget {
  const _ContentUriImage({
    required this.uri,
    required this.shape,
    required this.borderRadius,
    required this.width,
    required this.height,
    required this.placeholder,
  });

  final String uri;
  final BoxShape shape;
  final double borderRadius;
  final double width;
  final double height;
  final Widget placeholder;

  @override
  State<_ContentUriImage> createState() => _ContentUriImageState();
}

class _ContentUriImageState extends State<_ContentUriImage> {
  late final Future<Uint8List> _bytesFuture =
      XFile(widget.uri).readAsBytes();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List>(
      future: _bytesFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          debugPrint('Content URI image: ${snapshot.error}');
          return widget.placeholder;
        }
        if (!snapshot.hasData) {
          return Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        }
        final image = Image.memory(
          snapshot.data!,
          fit: BoxFit.cover,
          width: widget.width,
          height: widget.height,
        );
        if (widget.shape == BoxShape.circle) {
          return ClipOval(child: image);
        }
        return ClipRRect(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          child: image,
        );
      },
    );
  }
}
