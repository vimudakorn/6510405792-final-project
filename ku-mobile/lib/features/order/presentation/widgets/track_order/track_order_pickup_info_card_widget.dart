import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/utils/currency_utils.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';
import 'package:mobile_app/features/order/domain/entities/order_item.dart';
import 'package:url_launcher/url_launcher.dart';

/// Card for pickup orders: shows order number, store name, and store address.
class TrackOrderPickupInfoCardWidget extends StatefulWidget {
  const TrackOrderPickupInfoCardWidget({
    super.key,
    required this.orderId,
    required this.detail,
  });

  final String orderId;
  final Order detail;

  @override
  State<TrackOrderPickupInfoCardWidget> createState() =>
      _TrackOrderPickupInfoCardWidgetState();
}

class _TrackOrderPickupInfoCardWidgetState
    extends State<TrackOrderPickupInfoCardWidget> {
  static const int _maxVisibleItems = 2;
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final items = widget.detail.items ?? [];
    final hasMore = items.length > _maxVisibleItems;
    final visibleItems = _expanded
        ? items
        : items.take(_maxVisibleItems).toList();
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
          children: [
            Padding(
              padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 16.w),
              child: Center(
                child: Column(
                  children: [
                    Text(
                      'เลขคำสั่งซื้อ',
                      style: AppText.bodySmall(
                        context,
                      ).copyWith(color: Colors.grey[700], fontSize: 13.sp),
                    ),
                    SizedBox(height: 3.h),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8.r),
                        color: Colors.grey[300]!,
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 4.h,
                      ),
                      child: Text(
                        widget.orderId,
                        style: AppText.bodyMedium(context).copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 20.sp,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Divider(color: Colors.grey[300]!),
            Padding(
              padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 16.w),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.store, color: Colors.grey[600], size: 22.sp),
                  SizedBox(width: 6.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.detail.storeInfo?.storeName ?? '',
                          style: AppText.bodyMedium(
                            context,
                          ).copyWith(fontWeight: FontWeight.w600),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 1.h),
                        Text(
                          widget.detail.storeInfo?.address ?? '',
                          style: AppText.bodySmall(
                            context,
                          ).copyWith(color: Colors.grey[700]),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 25.w),
                  if (widget.detail.storeInfo?.phoneNumber.isNotEmpty ?? false)
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () async {
                          final tel =
                              widget.detail.storeInfo?.phoneNumber ?? '';
                          if (tel.isNotEmpty) {
                            final uri = Uri(scheme: 'tel', path: tel);
                            if (await canLaunchUrl(uri)) {
                              await launchUrl(
                                uri,
                                mode: LaunchMode.externalApplication,
                              );
                            }
                          }
                        },
                        borderRadius: BorderRadius.circular(24.r),
                        child: Container(
                          padding: EdgeInsets.all(6.w),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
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
            ),
            Divider(color: Colors.grey[300]!),
            AnimatedSize(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              alignment: Alignment.topCenter,
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ...visibleItems.map(
                      (item) => _buildOrderItem(context, item),
                    ),
                    if (hasMore && !_expanded)
                      _buildMoreButton(context, items.length),
                  ],
                ),
              ),
            ),
            Divider(color: Colors.grey[300]!),
            Padding(
              padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 16.w),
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
                    formatCurrency(widget.detail.totalPrice, decimalDigits: 0),
                    style: AppText.bodyMedium(
                      context,
                    ).copyWith(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            Divider(color: Colors.grey[300]!),
            InkWell(
              onTap: () => context.push('/order/${widget.orderId}'),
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

  Widget _buildOrderItem(BuildContext context, OrderItem item) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 25.w,
            height: 25.w,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(3.r)),
              color: Colors.grey[200]!,
            ),
            child: Center(
              child: Text(
                item.quantity.toString(),
                style: TextStyle(fontSize: 12.sp),
              ),
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.snapshotMenuName,
                  style: AppText.bodyMedium(
                    context,
                  ).copyWith(fontWeight: FontWeight.w600),
                ),
                Text(
                  item.snapshotMenuAttrValue ?? '',
                  style: AppText.bodySmall(
                    context,
                  ).copyWith(color: Colors.grey[700], fontSize: 13.sp),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMoreButton(BuildContext context, int totalCount) {
    return Padding(
      padding: EdgeInsets.only(top: 4.h),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => setState(() => _expanded = true),
          borderRadius: BorderRadius.circular(8.r),
          child: SizedBox(
            width: double.infinity,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 8.w),
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'เพิ่มเติม',
                      style: AppText.bodySmall(context).copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 4.w),
                    Icon(
                      Icons.keyboard_arrow_down,
                      size: 20.sp,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
