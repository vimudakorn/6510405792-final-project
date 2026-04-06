import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/types/transport_type.dart';
import 'package:mobile_app/core/widget/drag_handle_sliver_delegate.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';
import 'package:mobile_app/features/order/presentation/widgets/track_order/track_order_pickup_info_card_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/track_order/track_order_store_address_card_widget.dart';

/// Shared bottom sheet for track order map layouts (delivering + pickup).
/// Wraps DraggableScrollableSheet with drag handle, info card (delivery or pickup), and ad section.
class TrackOrderMapBottomSheetWidget extends StatelessWidget {
  const TrackOrderMapBottomSheetWidget({
    super.key,
    required this.orderId,
    required this.detail,
    required this.orderType,
    this.initialChildSize = 0.38,
    this.minChildSize = 0.38,
    this.maxChildSize = 0.65,
    this.dragHandleExtent = 26,
    this.dragHandleMargin = const EdgeInsets.only(top: 12, bottom: 10),
    this.bottomBarReservedHeight,
  });

  final String orderId;
  final Order? detail;
  final TransportType orderType;
  final double initialChildSize;
  final double minChildSize;
  final double maxChildSize;
  final double dragHandleExtent;
  final EdgeInsets dragHandleMargin;
  /// When set, adds this height to bottom padding so content is not covered by a bottom bar (e.g. "Received food?").
  final double? bottomBarReservedHeight;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: initialChildSize,
      minChildSize: minChildSize,
      maxChildSize: maxChildSize,
      builder: (context, scrollController) =>
          _buildContent(context, scrollController),
    );
  }

  Widget _buildContent(
    BuildContext context,
    ScrollController scrollController,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.r),
          topRight: Radius.circular(20.r),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: CustomScrollView(
        controller: scrollController,
        slivers: [
          SliverPersistentHeader(
            pinned: true,
            delegate: DragHandleSliverDelegate(
              extent: dragHandleExtent,
              margin: dragHandleMargin,
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              16.w,
              2.h,
              16.w,
              16.h + (bottomBarReservedHeight ?? 0),
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (orderType == TransportType.pickup)
                    TrackOrderPickupInfoCardWidget(
                      orderId: orderId,
                      detail: detail!,
                    )
                  else
                    TrackOrderStoreAddressCardWidget(
                      detail: detail,
                      orderId: orderId,
                    ),
                  SizedBox(height: 30.h),
                  _buildAdvertisementSection(context),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _buildAdvertisementSection(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'Advertisement',
          style: AppText.bodySmall(
            context,
          ).copyWith(color: Colors.grey[700], fontWeight: FontWeight.bold),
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
    );
  }
}
