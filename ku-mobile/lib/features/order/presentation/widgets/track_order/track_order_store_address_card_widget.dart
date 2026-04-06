import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/utils/currency_utils.dart';
import 'package:mobile_app/core/utils/media_url_resolver.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';
import 'package:url_launcher/url_launcher.dart';

/// Card: optional rider row (icon + name + phone) when riderInfo is set; then store name, address, total, "View order details".
class TrackOrderStoreAddressCardWidget extends StatelessWidget {
  final Order? detail;
  final String orderId;

  const TrackOrderStoreAddressCardWidget({
    super.key,
    this.detail,
    required this.orderId,
  });

  @override
  Widget build(BuildContext context) {
    final storeName = detail?.storeInfo?.storeName ?? '—';
    final addressName = detail?.customerInfo?.shippingAddress ?? '—';
    final totalPrice = detail != null
        ? (detail!.items ?? []).fold<double>(
                0.0,
                (sum, item) => sum + (item.priceAtPurchase * item.quantity),
              ) +
              detail!.transportPrice
        : 0.0;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (detail?.riderInfo != null) ...[
              Padding(
                padding: EdgeInsets.all(12.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          radius: 18.r,
                          backgroundColor: Colors.grey[300],
                          backgroundImage:
                              detail!.riderInfo!.riderImageUrl != null &&
                                  detail!.riderInfo!.riderImageUrl!.isNotEmpty
                              ? NetworkImage(
                                  resolveMediaUrl(
                                        detail!.riderInfo!.riderImageUrl,
                                      ) ??
                                      '',
                                )
                              : null,
                          child:
                              detail!.riderInfo!.riderImageUrl == null ||
                                  detail!.riderInfo!.riderImageUrl!.isEmpty
                              ? Text(
                                  detail!.riderInfo!.riderFullName.isNotEmpty
                                      ? detail!.riderInfo!.riderFullName[0]
                                            .toUpperCase()
                                      : '?',
                                  style: AppText.bodyMedium(context).copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey[700],
                                  ),
                                )
                              : null,
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Text(
                            detail!.riderInfo!.riderFullName.isNotEmpty
                                ? detail!.riderInfo!.riderFullName
                                : 'คนขับ',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.bodyMedium(
                              context,
                            ).copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                        if (detail!.riderInfo!.riderPhoneNumber.isNotEmpty)
                          Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () async {
                                final tel = detail!.riderInfo!.riderPhoneNumber;
                                final uri = Uri(scheme: 'tel', path: tel);
                                if (await canLaunchUrl(uri)) {
                                  await launchUrl(
                                    uri,
                                    mode: LaunchMode.externalApplication,
                                  );
                                }
                              },
                              borderRadius: BorderRadius.circular(24.r),
                              child: Container(
                                padding: EdgeInsets.all(6.w),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.phone_outlined,
                                  size: 18.sp,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              Divider(height: 1, thickness: 1, color: Colors.grey[300]),
            ],
            Padding(
              padding: EdgeInsets.all(12.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Icon(Icons.store, size: 20.sp, color: Colors.grey[700]),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          storeName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.bodyMedium(
                            context,
                          ).copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                      if (detail?.storeInfo?.phoneNumber != null &&
                          detail!.storeInfo!.phoneNumber.isNotEmpty)
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () async {
                              final tel = detail!.storeInfo!.phoneNumber;
                              final uri = Uri(scheme: 'tel', path: tel);
                              if (await canLaunchUrl(uri)) {
                                await launchUrl(
                                  uri,
                                  mode: LaunchMode.externalApplication,
                                );
                              }
                            },
                            borderRadius: BorderRadius.circular(24.r),
                            child: Container(
                              padding: EdgeInsets.all(6.w),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.phone_outlined,
                                size: 18.sp,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    children: [
                      SizedBox(
                        width: 20.sp,
                        child: Center(
                          child: Container(
                            width: 2.w,
                            height: 8.h,
                            color: Colors.grey[400],
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.location_on,
                        size: 20.sp,
                        color: Colors.grey[700],
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          addressName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.bodyMedium(
                            context,
                          ).copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Divider(height: 1, thickness: 1, color: Colors.grey[300]),
            Padding(
              padding: EdgeInsets.all(12.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'ทั้งหมด',
                    style: AppText.bodyMedium(
                      context,
                    ).copyWith(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    formatCurrency(totalPrice, decimalDigits: 0),
                    style: AppText.bodyMedium(
                      context,
                    ).copyWith(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            Divider(height: 1, thickness: 1, color: Colors.grey[300]),
            InkWell(
              onTap: () => context.push('/order/$orderId'),
              borderRadius: BorderRadius.circular(12.r),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 12.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'ดูรายละเอียดคำสั่ง',
                      style: AppText.bodyMedium(context).copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(width: 4.w),
                    Icon(
                      Icons.chevron_right,
                      size: 20.sp,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
