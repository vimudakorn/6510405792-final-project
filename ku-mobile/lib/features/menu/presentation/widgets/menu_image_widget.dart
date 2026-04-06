import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Widget สำหรับแสดงรูปภาพเมนู
class MenuImageWidget extends StatelessWidget {
  final String? imagePath;
  static const double imageSize = 80.0;

  const MenuImageWidget({super.key, this.imagePath});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final placeholderColor = isDark ? Colors.grey[800] : Colors.grey[200];
    final iconColor = isDark ? Colors.grey[600] : Colors.grey[400];

    if (imagePath == null || imagePath!.isEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8.r),
        child: Container(
          width: imageSize,
          height: imageSize,
          decoration: BoxDecoration(color: placeholderColor),
          child: Icon(Icons.restaurant, color: iconColor, size: 32.sp),
        ),
      );
    }

    // ตรวจสอบว่าเป็น URL หรือ asset path
    final isNetworkImage =
        imagePath!.startsWith('http://') || imagePath!.startsWith('https://');

    return ClipRRect(
      borderRadius: BorderRadius.circular(8.r),
      child: Container(
        width: imageSize,
        height: imageSize,
        decoration: BoxDecoration(color: placeholderColor),
        child: isNetworkImage
            ? Image.network(
                imagePath!,
                fit: BoxFit.cover,
                width: imageSize,
                height: imageSize,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: placeholderColor,
                    child: Icon(
                      Icons.broken_image,
                      color: iconColor,
                      size: 32.sp,
                    ),
                  );
                },
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    color: placeholderColor,
                    child: Center(
                      child: CircularProgressIndicator(
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded /
                                  loadingProgress.expectedTotalBytes!
                            : null,
                        strokeWidth: 2,
                      ),
                    ),
                  );
                },
              )
            : Image.asset(
                imagePath!,
                fit: BoxFit.cover,
                width: imageSize,
                height: imageSize,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: placeholderColor,
                    child: Icon(
                      Icons.broken_image,
                      color: iconColor,
                      size: 32.sp,
                    ),
                  );
                },
              ),
      ),
    );
  }
}
