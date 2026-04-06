import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:latlong2/latlong.dart';
import 'package:mobile_app/core/types/transport_type.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';
import 'package:mobile_app/features/order/domain/types/order_status.dart';
import 'package:mobile_app/features/order/presentation/widgets/track_order/track_order_map_bottom_sheet_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/track_order/track_order_map_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/track_order/track_order_status_floating_section_widget.dart';

/// Layout when status is delivering: map on top, status card above bottom sheet,
/// bottom sheet with store address + ad.
class TrackOrderDeliveringLayoutWidget extends StatefulWidget {
  const TrackOrderDeliveringLayoutWidget({
    super.key,
    required this.orderId,
    required this.detail,
    required this.orderStatus,
  });

  final String orderId;
  final Order? detail;
  final OrderStatus orderStatus;

  @override
  State<TrackOrderDeliveringLayoutWidget> createState() =>
      _TrackOrderDeliveringLayoutWidgetState();
}

class _TrackOrderDeliveringLayoutWidgetState
    extends State<TrackOrderDeliveringLayoutWidget> {
  final _sheetExtent = ValueNotifier<double>(0.0);

  @override
  void dispose() {
    _sheetExtent.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final mapHeight = screenHeight * 0.65;
    const sheetInitialSize = 0.38;
    const sheetMinSize = 0.38;
    final statusCardGap = 16.h;

    final riderLocation =
        widget.detail != null &&
            widget.detail!.riderLatitude != null &&
            widget.detail!.riderLongitude != null
        ? LatLng(widget.detail!.riderLatitude!, widget.detail!.riderLongitude!)
        : null;
    final customerLocation =
        widget.detail != null &&
            widget.detail!.snapshotLatitude != null &&
            widget.detail!.snapshotLongitude != null
        ? LatLng(
            widget.detail!.snapshotLatitude!,
            widget.detail!.snapshotLongitude!,
          )
        : null;

    return SizedBox(
      height: screenHeight,
      child: NotificationListener<DraggableScrollableNotification>(
        onNotification: (n) {
          _sheetExtent.value = n.extent;
          return false;
        },
        child: Stack(
          children: [
            SizedBox(
              height: mapHeight,
              child: TrackOrderMapWidget(
                riderLocation: riderLocation,
                customerLocation: customerLocation,
                isLoading: false,
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              top: 0,
              child: TrackOrderMapBottomSheetWidget(
                orderId: widget.orderId,
                detail: widget.detail,
                orderType: TransportType.delivery,
                initialChildSize: sheetInitialSize,
                minChildSize: sheetMinSize,
                maxChildSize: 0.65,
              ),
            ),
            TrackOrderStatusFloatingSectionWidget(
              orderStatus: widget.orderStatus,
              orderType: TransportType.delivery,
              sheetExtent: _sheetExtent,
              screenHeight: screenHeight,
              statusCardGap: statusCardGap,
              sheetInitialSize: sheetInitialSize,
            ),
          ],
        ),
      ),
    );
  }
}
