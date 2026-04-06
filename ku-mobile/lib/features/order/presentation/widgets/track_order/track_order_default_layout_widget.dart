import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';
import 'package:mobile_app/features/order/domain/types/order_status.dart';
import 'package:mobile_app/features/order/presentation/widgets/track_order/track_order_stage_bar_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/track_order/track_order_status_chip_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/track_order/track_order_store_address_card_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/track_order/track_order_utils.dart';

/// Non-map layout: gradient + status chip/stage bar + store address + ad.
/// Used when order is not in delivering/arrived (delivery) or pickup.
class TrackOrderDefaultLayoutWidget extends StatelessWidget {
  const TrackOrderDefaultLayoutWidget({
    super.key,
    required this.detail,
    required this.orderId,
    required this.orderStatus,
  });

  final Order? detail;
  final String orderId;
  final OrderStatus orderStatus;

  @override
  Widget build(BuildContext context) {
    final coverImageHeight = MediaQuery.sizeOf(context).width * (2.5 / 5);
    final topInset = MediaQuery.paddingOf(context).top + kToolbarHeight;
    final statusColor = orderStatus.displayColor;

    return SingleChildScrollView(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          SizedBox(
            width: double.infinity,
            height: coverImageHeight,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    statusColor.withOpacity(0.095),
                    statusColor.withOpacity(0),
                  ],
                ),
              ),
            ),
          ),
          Container(
            margin: EdgeInsets.only(top: topInset),
            padding: EdgeInsets.only(
              top: 0.h,
              left: 16.w,
              right: 16.w,
              bottom: 16.h,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TrackOrderStatusChipWidget(status: orderStatus),
                      Text(
                        statusDescription(orderStatus),
                        style: AppText.bodyMedium(context)
                            .copyWith(color: Colors.grey[700]),
                      ),
                      SizedBox(height: 8.h),
                      TrackOrderStageBarWidget(status: orderStatus),
                    ],
                  ),
                ),
                SizedBox(height: 25.h),
                TrackOrderStoreAddressCardWidget(
                  detail: detail,
                  orderId: orderId,
                ),
                SizedBox(height: 30.h),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      'Advertisement',
                      style: AppText.bodySmall(context).copyWith(
                        color: Colors.grey[700],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Center(
                      child: SizedBox(
                        width: MediaQuery.sizeOf(context).width * 0.65,
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: Image.asset(
                            'assets/images/advertisement_mock.jpg',
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
