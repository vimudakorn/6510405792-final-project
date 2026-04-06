import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/types/transport_type.dart';
import 'package:mobile_app/features/order/domain/types/order_status.dart';
import 'package:mobile_app/features/order/presentation/controllers/order_tracking_controller.dart';
import 'package:mobile_app/features/order/presentation/state/order_tracking_state.dart';
import 'package:mobile_app/features/order/presentation/widgets/track_order/track_order_body_widget.dart';

/// Page for live order tracking via Socket.IO.
/// Uses [OrderTrackingController] for socket state; joins/leaves room via provider lifecycle.
class TrackOrderPage extends ConsumerWidget {
  const TrackOrderPage({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(orderTrackingControllerProvider(orderId));

    ref.listen<OrderTrackingState>(orderTrackingControllerProvider(orderId), (
      prev,
      next,
    ) {
      final status = next.status ?? next.detail?.status;
      if (status == OrderStatus.completed && context.mounted) {
        final isPickup = next.detail?.orderType == TransportType.pickup;
        if (isPickup) {
          context.go('/order/$orderId/store-review');
        } else {
          context.go('/order/$orderId/review?autoRoute=true');
        }
      }
    });

    final currentStatus = state.status ?? state.detail?.status;
    if (currentStatus == OrderStatus.completed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        final isPickup = state.detail?.orderType == TransportType.pickup;
        if (isPickup) {
          context.go('/order/$orderId/store-review');
        } else {
          context.go('/order/$orderId/review?autoRoute=true');
        }
      });
      return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leadingWidth: 70.w,
        title: null,
        centerTitle: true,
        leading: Center(
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => context.pop(),
              borderRadius: BorderRadius.circular(24.r),
              child: Container(
                padding: EdgeInsets.all(0.w),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.keyboard_arrow_down,
                  size: 32.sp,
                  color: AppText.primaryTextColor(context),
                ),
              ),
            ),
          ),
        ),
      ),
      body: TrackOrderBodyWidget(orderId: orderId, state: state),
    );
  }
}
