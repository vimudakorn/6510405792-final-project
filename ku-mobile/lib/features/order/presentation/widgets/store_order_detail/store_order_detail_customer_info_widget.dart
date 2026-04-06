import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/features/order/domain/entities/customer_info.dart';

/// Customer card: location icon, name, address, phone button.
class StoreOrderDetailCustomerInfoWidget extends StatelessWidget {
  const StoreOrderDetailCustomerInfoWidget({
    super.key,
    required this.customerInfo,
    required this.shippingAddressDisplay,
  });

  final CustomerInfo customerInfo;

  /// Fallback address string (e.g. from order.shippingInfo).
  final String shippingAddressDisplay;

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
                backgroundColor: Colors.transparent,
                child: Icon(
                  Icons.location_on,
                  size: 24.sp,
                  color: AppColors.error,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      customerInfo.customerFullName,
                      style: AppText.bodyLarge(context).copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      customerInfo.shippingAddress ?? shippingAddressDisplay,
                      style: AppText.bodySmall(context).copyWith(
                        color: Colors.grey[700],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              SizedBox(width: 12.w),
              if (customerInfo.customerPhoneNumber.isNotEmpty)
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      final uri = Uri.parse(
                        'tel:${customerInfo.customerPhoneNumber}',
                      );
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
        SizedBox(height: 18.h),
        Divider(color: Colors.grey[300], thickness: 1, height: 1),
      ],
    );
  }
}
