import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/types/transport_type.dart';
import 'package:mobile_app/core/utils/currency_utils.dart';
import 'package:mobile_app/features/cart/domain/entities/cart.dart';
import 'package:mobile_app/features/cart/domain/entities/cart_item.dart';

class CheckoutSummarySectionWidget extends StatelessWidget {
  final Cart cart;
  final List<CartItem> cartItems;
  final TransportType transportType;

  const CheckoutSummarySectionWidget({
    super.key,
    required this.cart,
    required this.cartItems,
    required this.transportType,
  });

  @override
  Widget build(BuildContext context) {
    // Calculate food total: sum of (menuPrice + sum of active attribute prices) * quantity for each item
    final foodTotal = cartItems.fold(0.0, (sum, item) {
      final attributeValuePrice = item.attributeValues.fold<double>(
        0.0,
        (attrSum, attr) =>
            attrSum + (attr.isActive ? attr.attributeValuePrice : 0.0),
      );
      return sum + ((item.menuPrice + attributeValuePrice) * item.quantity);
    });

    final transportPrice = cart.transportPrice;
    final grandTotal = foodTotal +
        (transportType == TransportType.delivery ? transportPrice : 0);
    
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('ค่าอาหาร', style: AppText.bodyMedium(context)),
            Text(formatCurrency(foodTotal), style: AppText.bodyMedium(context)),
          ],
        ),
        if (transportType == TransportType.delivery && transportPrice > 0) ...[
          SizedBox(height: 1.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('ค่าจัดส่ง', style: AppText.bodyMedium(context)),
              Text(
                formatCurrency(transportPrice),
                style: AppText.bodyMedium(context),
              ),
            ],
          ),
        ],
        SizedBox(height: 6.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'ทั้งหมด',
              style: AppText.bodyLarge(
                context,
              ).copyWith(fontWeight: FontWeight.bold, color: AppColors.primary),
            ),
            Text(
              formatCurrency(grandTotal),
              style: AppText.bodyLarge(
                context,
              ).copyWith(fontWeight: FontWeight.bold, color: AppColors.primary),
            ),
          ],
        ),
      ],
    );
  }
}
