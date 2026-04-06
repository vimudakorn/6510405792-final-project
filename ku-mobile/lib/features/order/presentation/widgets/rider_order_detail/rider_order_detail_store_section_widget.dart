import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';

/// Pickup point (store) for rider — layout aligned with
/// [StoreOrderDetailCustomerInfoWidget].
///
/// When [showConnectorLine] is true, draws the same vertical segment as
/// [StoreOrderDetailRiderInfoWidget] before the customer card (no divider).
class RiderOrderDetailStoreSectionWidget extends StatelessWidget {
  const RiderOrderDetailStoreSectionWidget({
    super.key,
    required this.order,
    this.showConnectorLine = false,
  });

  final Order order;
  final bool showConnectorLine;

  @override
  Widget build(BuildContext context) {
    final info = order.storeInfo;
    final name = info?.storeName ?? order.storeName;
    if (name == null || name.isEmpty) {
      return const SizedBox.shrink();
    }
    final address = info?.address ?? '-';
    final phone = info?.phoneNumber ?? '';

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
                backgroundColor: Colors.transparent,
                child: Icon(
                  Icons.store,
                  size: 24.sp,
                  color: AppColors.info,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      name,
                      style: AppText.bodyLarge(context).copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      address,
                      style: AppText.bodySmall(context).copyWith(
                        color: Colors.grey[700],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              SizedBox(width: 12.w),
              if (phone.isNotEmpty)
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      final uri = Uri.parse('tel:$phone');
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
        ] else
          SizedBox(height: 18.h),
      ],
    );
  }
}
