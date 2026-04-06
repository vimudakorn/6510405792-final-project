import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/features/order/domain/entities/order_item.dart';
import 'package:mobile_app/features/order/presentation/widgets/store_order_detail/store_order_detail_order_item_row_widget.dart';

/// Section title for order items and list of order items.
class StoreOrderDetailOrderItemsSectionWidget extends StatelessWidget {
  const StoreOrderDetailOrderItemsSectionWidget({
    super.key,
    required this.items,
  });

  final List<OrderItem>? items;

  @override
  Widget build(BuildContext context) {
    final list = items ?? [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          child: Row(
            children: [
              Text(
                'รายการสั่งซื้อ',
                style: AppText.bodyLarge(context).copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 16.sp,
                ),
              ),
            ],
          ),
        ),
        ...list.map((item) => StoreOrderDetailOrderItemRowWidget(item: item)),
        SizedBox(height: 8.h),
      ],
    );
  }
}
