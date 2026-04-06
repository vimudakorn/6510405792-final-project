import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/utils/currency_utils.dart';
import 'package:mobile_app/features/order/domain/entities/order_item.dart';

/// Order detail menu item row: same layout as CheckoutCartItemCardWidget without edit button
class OrderDetailMenuItemCardWidget extends StatelessWidget {
  final OrderItem item;

  const OrderDetailMenuItemCardWidget({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final itemTotal = item.priceAtPurchase * item.quantity;
    final textStyle = AppText.bodyMedium(
      context,
    ).copyWith(fontWeight: FontWeight.w600);
    final attrValue = item.snapshotMenuAttrValue?.trim() ?? '';

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 8.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 24.w,
                height: 24.w,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[400]!, width: 1),
                  borderRadius: BorderRadius.circular(4.r),
                ),
                child: Center(
                  child: Text(item.quantity.toString(), style: textStyle),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.snapshotMenuName, style: textStyle),
                    if (attrValue.isNotEmpty) ...[
                      SizedBox(height: 1.h),
                      Text(
                        attrValue,
                        style: AppText.bodyMedium(context).copyWith(
                          fontWeight: FontWeight.normal,
                          color: Colors.grey[600],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(width: 12.w),
              Text(
                formatCurrency(itemTotal),
                style: AppText.bodyMedium(context).copyWith(
                  fontWeight: FontWeight.normal,
                  color: AppText.primaryTextColor(context),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
