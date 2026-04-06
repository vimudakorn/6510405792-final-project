import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/utils/media_url_resolver.dart';
import 'package:mobile_app/features/order/domain/entities/rider_info.dart' as entity;

/// Rider card: avatar, name, rating, phone button.
/// Optionally shows a connector line below (e.g. when customer info is shown next).
class StoreOrderDetailRiderInfoWidget extends StatelessWidget {
  const StoreOrderDetailRiderInfoWidget({
    super.key,
    required this.riderInfo,
    this.showConnectorLine = false,
  });

  final entity.RiderInfo riderInfo;
  final bool showConnectorLine;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          color: Colors.grey[100],
          child: Row(
            children: [
              CircleAvatar(
                radius: 22.r,
                backgroundColor: Colors.grey[300],
                backgroundImage: riderInfo.riderImageUrl != null
                    ? NetworkImage(
                        resolveMediaUrl(riderInfo.riderImageUrl) ?? '',
                      )
                    : null,
                child: riderInfo.riderImageUrl == null
                    ? Text(
                        riderInfo.riderFullName.isNotEmpty
                            ? riderInfo.riderFullName[0].toUpperCase()
                            : '?',
                        style: AppText.bodyLarge(context).copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    : null,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      riderInfo.riderFullName,
                      style: AppText.bodyLarge(context).copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.star,
                          size: 18.sp,
                          color: Colors.amber[700],
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          riderInfo.rating != null
                              ? riderInfo.rating!.toStringAsFixed(1)
                              : '0.0',
                          style: AppText.bodySmall(context).copyWith(
                            color: Colors.grey[700],
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (riderInfo.riderPhoneNumber.isNotEmpty)
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      final uri = Uri.parse('tel:${riderInfo.riderPhoneNumber}');
                      launchUrl(uri, mode: LaunchMode.externalApplication);
                    },
                    borderRadius: BorderRadius.circular(24.r),
                    child: Container(
                      width: 32.w,
                      height: 32.w,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.phone,
                        size: 18.sp,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (showConnectorLine) ...[
          SizedBox(height: 5.r),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 12.w),
              SizedBox(width: 22.r - 1),
              Container(width: 2, height: 18.h, color: Colors.grey[400]),
              const Expanded(child: SizedBox.shrink()),
            ],
          ),
        ],
      ],
    );
  }
}
