import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:latlong2/latlong.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/types/transport_type.dart';
import 'package:mobile_app/features/order/domain/types/order_status.dart';
import 'package:mobile_app/features/order/presentation/widgets/track_order/track_order_stage_bar_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/track_order/track_order_status_chip_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/track_order/track_order_utils.dart';

/// Floating status card and optional route button above the map bottom sheet.
/// Positioned via ValueListenableBuilder based on sheet extent.
class TrackOrderStatusFloatingSectionWidget extends StatelessWidget {
  const TrackOrderStatusFloatingSectionWidget({
    super.key,
    required this.orderStatus,
    required this.orderType,
    required this.sheetExtent,
    required this.screenHeight,
    required this.statusCardGap,
    this.storeLocation,
    this.onRouteToStore,
    this.sheetInitialSize = 0.38,
  });

  final OrderStatus orderStatus;
  final TransportType orderType;
  final LatLng? storeLocation;
  final VoidCallback? onRouteToStore;
  final ValueListenable<double> sheetExtent;
  final double screenHeight;
  final double statusCardGap;
  final double sheetInitialSize;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<double>(
      valueListenable: sheetExtent,
      builder: (context, extent, _) {
        final safeExtent = extent > 0 ? extent : sheetInitialSize;
        final sheetHeight = screenHeight * safeExtent;
        final cardBottom = sheetHeight + statusCardGap;
        return Positioned(
          left: 16.w,
          right: 16.w,
          bottom: cardBottom,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (orderType == TransportType.pickup &&
                  storeLocation != null) ...[
                Align(
                  alignment: Alignment.centerRight,
                  child: _buildRouteButton(context),
                ),
                SizedBox(height: statusCardGap),
              ],
              _buildStatusCard(context),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRouteButton(BuildContext context) {
    final hasLocation = storeLocation != null;
    return Material(
      elevation: 4,
      borderRadius: BorderRadius.circular(8.r),
      color: Theme.of(context).scaffoldBackgroundColor,
      child: InkWell(
        onTap: hasLocation ? onRouteToStore : null,
        borderRadius: BorderRadius.circular(12.r),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 5.h),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Iconsax.route_square,
                size: 22.sp,
                color: hasLocation
                    ? AppColors.primaryTextLight.withValues(alpha: 0.8)
                    : Colors.grey,
              ),
              SizedBox(width: 6.w),
              Text(
                'เส้นทางไปร้าน',
                style: AppText.bodySmall(context).copyWith(
                  color: hasLocation
                      ? AppColors.primaryTextLight.withValues(alpha: 0.8)
                      : Colors.grey,
                  fontWeight: FontWeight.bold,
                  fontSize: 14.sp,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusCard(BuildContext context) {
    return Material(
      elevation: 4,
      borderRadius: BorderRadius.circular(12.r),
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            TrackOrderStatusChipWidget(
              status: orderStatus,
              orderType: orderType,
            ),
            SizedBox(height: 8.h),
            Text(
              statusDescription(orderStatus, orderType),
              style: AppText.bodyMedium(
                context,
              ).copyWith(color: Colors.grey[700]),
            ),
            SizedBox(height: 8.h),
            TrackOrderStageBarWidget(status: orderStatus, orderType: orderType),
          ],
        ),
      ),
    );
  }
}
