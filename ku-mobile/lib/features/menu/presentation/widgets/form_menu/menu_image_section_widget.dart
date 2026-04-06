import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/widget/resolved_media_image_picker_widget.dart';

class MenuImageSectionWidget extends StatelessWidget {
  final String? imagePath;
  final Function(String) onImagePicked;
  final VoidCallback onImageRemoved;

  const MenuImageSectionWidget({
    super.key,
    required this.imagePath,
    required this.onImagePicked,
    required this.onImageRemoved,
  });

  @override
  Widget build(BuildContext context) {
    return ResolvedMediaImagePickerWidget(
      imagePath: imagePath,
      onImagePicked: onImagePicked,
      onImageRemoved: onImageRemoved,
      showHintText: false,
      shape: BoxShape.rectangle,
      size: 200.w,
    );
  }
}
