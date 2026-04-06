import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/utils/currency_utils.dart';
import 'package:mobile_app/features/order/domain/entities/order_item.dart';

/// Single order item row: quantity box, name, option, price.
class StoreOrderDetailOrderItemRowWidget extends StatelessWidget {
  const StoreOrderDetailOrderItemRowWidget({super.key, required this.item});

  final OrderItem item;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 12.w, right: 12.w, bottom: 8.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28.w,
            height: 28.w,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[400]!, width: 1),
              borderRadius: BorderRadius.circular(6.r),
            ),
            alignment: Alignment.center,
            child: Text(
              '${item.quantity}',
              style: AppText.bodyMedium(context).copyWith(
                fontWeight: FontWeight.w600,
                color: Colors.grey[800],
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.snapshotMenuName,
                  style: AppText.bodyMedium(context).copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 15.sp,
                    color: Colors.grey[800],
                  ),
                ),
                if (item.snapshotMenuAttrValue?.isNotEmpty ?? false) ...[
                  SizedBox(height: 2.h),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      return SizedBox(
                        width: constraints.maxWidth,
                        child: Text(
                          item.snapshotMenuAttrValue ?? '',
                          style: AppText.bodySmall(context).copyWith(
                            color: Colors.grey[600],
                            fontSize: 14.sp,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
          SizedBox(width: 8.w),
          Text(
            formatCurrency(item.priceAtPurchase * item.quantity),
            style: AppText.bodyMedium(context).copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
