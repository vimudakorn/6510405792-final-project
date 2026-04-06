import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';
import 'package:mobile_app/features/order/presentation/widgets/rider_order_finding/rider_order_finding_order_card_widget.dart';

/// Body for rider order-finding page: shows only orders from job_offer events.
class RiderOrderFindingBodyWidget extends StatelessWidget {
  const RiderOrderFindingBodyWidget({super.key, required this.offeredOrders});

  final List<Order> offeredOrders;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        child: offeredOrders.isEmpty
            ? Center(
                child: Padding(
                  padding: EdgeInsets.all(24.w),
                  child: Text(
                    'ไม่มีออเดอร์ที่กำลังค้นหาไรเดอร์ในขณะนี้',
                    style: AppText.bodyLarge(context),
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            : Column(
                spacing: 5.h,
                children: [
                  for (var order in offeredOrders)
                    RiderOrderFindingOrderCardWidget(order: order),
                ],
              ),
      ),
    );
  }
}
