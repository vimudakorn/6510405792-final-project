import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/types/transport_type.dart';
import 'package:mobile_app/core/utils/currency_utils.dart';
import 'package:mobile_app/features/cart/domain/entities/cart_item.dart';

class CheckoutCartItemCardWidget extends StatelessWidget {
  final CartItem item;
  final String storeId;
  final TransportType orderType;
  /// When editing from checkout, pass cartId so menu detail can save with PUT /cart/:cart_id.
  final int? cartId;

  const CheckoutCartItemCardWidget({
    super.key,
    required this.item,
    required this.storeId,
    required this.orderType,
    this.cartId,
  });

  @override
  Widget build(BuildContext context) {
    // Calculate total attribute price from active attribute values
    final attributeValuePrice = item.attributeValues.fold<double>(
      0.0,
      (sum, attr) => sum + (attr.isActive ? attr.attributeValuePrice : 0.0),
    );
    // Calculate price at purchase: (menuPrice + attributeValuePrice) * quantity
    final itemTotal = (item.menuPrice + attributeValuePrice) * item.quantity;
    
    // Build attribute value string
    final attributeValueString = item.attributeValues
        .where((attr) => attr.isActive)
        .map((attr) => attr.attributeValueTopic)
        .join(', ');
    
    final textStyle = AppText.bodyMedium(
      context,
    ).copyWith(fontWeight: FontWeight.w600);

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 12.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // First column: quantity number with border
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
              // Next column: menu name, attribute values, edit button
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.menuName, style: textStyle),
                    if (attributeValueString.isNotEmpty) ...[
                      SizedBox(height: 1.h),
                      Text(
                        attributeValueString,
                        style: AppText.bodyMedium(context).copyWith(
                          fontWeight: FontWeight.normal,
                          color: Colors.grey[600],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    SizedBox(height: 1.h),
                    TextButton(
                      onPressed: () {
                        final initialAttributeValueIds = item.attributeValues
                            .where((a) => a.isActive)
                            .map((a) => a.attributeValueId)
                            .toList();
                        context.push(
                          '/menu/${item.menuId}',
                          extra: <String, dynamic>{
                            'storeId': storeId,
                            'orderType': orderType.value,
                            if (cartId != null) 'cartId': cartId,
                            if (cartId != null) 'cartItemId': item.cartItemId,
                            if (cartId != null) 'initialQuantity': item.quantity,
                            if (cartId != null)
                              'initialAttributeValueIds': initialAttributeValueIds,
                          },
                        );
                      },
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'แก้ไข',
                        style: textStyle.copyWith(color: AppColors.primary),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 12.w),
              // Last column: price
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
        // Bottom divider
        Divider(
          height: 1,
          thickness: 1,
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.borderDark
              : AppColors.borderLight,
        ),
      ],
    );
  }
}
