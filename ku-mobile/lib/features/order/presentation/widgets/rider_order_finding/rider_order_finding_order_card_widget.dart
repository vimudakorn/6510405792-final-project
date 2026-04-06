import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/utils/currency_utils.dart';
import 'package:mobile_app/features/order/domain/entities/job_offer_expiry.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';
import 'package:mobile_app/features/order/domain/types/order_status.dart';
import 'package:mobile_app/features/order/presentation/controllers/rider_finding_order_controller.dart';
import 'package:mobile_app/features/order/presentation/controllers/rider_finding_socket_controller.dart';
import 'package:mobile_app/features/order/presentation/providers/mock_rider_active_order_provider.dart';
import 'package:mobile_app/features/order/presentation/providers/rider_active_order_provider.dart';
import 'package:mobile_app/features/order/presentation/widgets/rider_order_finding/rider_order_finding_address_row_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/rider_order_finding/rider_order_finding_utils.dart';

/// Single order card: left = connector + store/delivery addresses; right = pay store, receive, accept button.
/// Shows a primary-colored expiry bar at the bottom that shrinks as time runs out.
class RiderOrderFindingOrderCardWidget extends ConsumerWidget {
  final Order order;

  const RiderOrderFindingOrderCardWidget({super.key, required this.order});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storeTitle = order.storeInfo?.storeName ?? order.storeName ?? '—';
    final storeAddress = order.storeInfo?.address ?? '—';
    final deliveryTitle = order.customerInfo?.customerFullName ?? '—';
    final deliveryAddress =
        order.customerInfo?.shippingAddress ?? order.shippingInfo ?? '—';
    final socketState = ref.watch(riderFindingSocketControllerProvider);
    final jobOfferExpiry = socketState.pendingJobOffers[order.orderId];
    final expiryBar = jobOfferExpiry != null
        ? _ExpiryBar(
            expiry: jobOfferExpiry,
            onExpired: () => ref
                .read(riderFindingSocketControllerProvider.notifier)
                .clearJobOffer(order.orderId),
          )
        : const SizedBox.shrink();

    final cardContent = Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.w),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 6,
              child: Stack(
                children: [
                  Positioned(
                    left: 10.sp - 1,
                    top: 5.h + 10.sp,
                    width: 2,
                    height: connectorLineHeight(context),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.grey[400],
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RiderOrderFindingAddressRowWidget(
                        icon: Iconsax.record_circle,
                        iconColor: Theme.of(context).primaryColor,
                        title: storeTitle,
                        address: storeAddress,
                      ),
                      SizedBox(height: 16.h),
                      RiderOrderFindingAddressRowWidget(
                        icon: Iconsax.location,
                        iconColor: AppColors.error,
                        title: deliveryTitle,
                        address: deliveryAddress,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(width: 5.w),
            Expanded(
              flex: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.max,
                spacing: 5.h,
                children: [
                  Expanded(
                    flex: 1,
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(5.r),
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 4.h,
                      ),
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Iconsax.money_4,
                            size: 17.sp,
                            color: Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            'จ่ายร้าน',
                            style: AppText.bodyMedium(context).copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 14.sp,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              formatCurrency(
                                order.totalPrice,
                                showCurrencySymbol: false,
                                decimalDigits: 0,
                              ),
                              style: AppText.bodyMedium(context).copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 14.sp,
                              ),
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.end,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(5.r),
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 4.h,
                      ),
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Iconsax.receive_square,
                            size: 17.sp,
                            color: Theme.of(context).primaryColor,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            'ได้รับ',
                            style: AppText.bodyMedium(context).copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 14.sp,
                              color: Theme.of(context).primaryColor,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              formatCurrency(
                                order.transportPrice,
                                showCurrencySymbol: false,
                                decimalDigits: 0,
                              ),
                              style: AppText.bodyMedium(context).copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 14.sp,
                                color: Theme.of(context).primaryColor,
                              ),
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.end,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        onPressed: () async {
                          final socketState = ref.read(
                            riderFindingSocketControllerProvider,
                          );
                          if (socketState.isOfferExpired(order.orderId)) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('งานหมดอายุแล้ว')),
                              );
                            }
                            return;
                          }
                          final notifier = ref.read(
                            riderFindingOrderControllerProvider.notifier,
                          );
                          await notifier.updateOrderStatus(
                            orderId: order.orderId,
                            status: OrderStatus.preparing,
                          );
                          ref
                              .read(
                                riderFindingSocketControllerProvider.notifier,
                              )
                              .clearJobOffer(order.orderId);
                          if (isMockModeEnabled()) {
                            ref
                                .read(mockRiderActiveOrderProvider.notifier)
                                .state = order.copyWith(
                              status: OrderStatus.preparing,
                            );
                          }
                          ref.invalidate(riderActiveOrderProvider);
                          if (context.mounted) {
                            context.pop();
                          }
                        },
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(5.r),
                          ),
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 4.h,
                          ),
                          child: Center(
                            child: Text(
                              'รับออเดอร์',
                              style: AppText.bodyMedium(context).copyWith(
                                color: AppColors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 15.sp,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: Colors.grey[300]!, width: 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [cardContent, expiryBar],
      ),
    );
  }
}

/// Bottom bar: primary color fills remaining time ratio; shrinks as time runs out.
/// Calls [onExpired] once when time runs out so the card can be removed from the list.
class _ExpiryBar extends StatefulWidget {
  const _ExpiryBar({required this.expiry, this.onExpired});

  final JobOfferExpiry expiry;
  final VoidCallback? onExpired;

  @override
  State<_ExpiryBar> createState() => _ExpiryBarState();
}

class _ExpiryBarState extends State<_ExpiryBar> {
  int _nowUnix = 0;
  bool _expiredNotified = false;

  @override
  void initState() {
    super.initState();
    _tick();
  }

  void _tick() {
    if (!mounted) return;
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    setState(() => _nowUnix = now);
    final remaining = widget.expiry.secondsUntilFromUnix(now);
    if (remaining == 0 && !_expiredNotified) {
      _expiredNotified = true;
      widget.onExpired?.call();
    }
    Future.delayed(const Duration(seconds: 1), _tick);
  }

  @override
  Widget build(BuildContext context) {
    final remaining = widget.expiry.secondsUntilFromUnix(_nowUnix);
    final total = widget.expiry.expiresInSeconds;
    final ratio = total > 0 ? (remaining / total).clamp(0.0, 1.0) : 0.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final fullWidth = constraints.maxWidth;
        final primaryWidth = ratio * fullWidth;
        final primaryFull = primaryWidth >= fullWidth - 1;
        return SizedBox(
          height: 4.h,
          child: Row(
            children: [
              if (primaryWidth > 0)
                Container(
                  width: primaryWidth,
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).primaryColor.withValues(alpha: 0.75),
                    borderRadius: primaryFull
                        ? BorderRadius.circular(2.r)
                        : BorderRadius.only(
                            topLeft: Radius.circular(2.r),
                            bottomLeft: Radius.circular(2.r),
                          ),
                  ),
                ),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: primaryFull
                        ? BorderRadius.zero
                        : BorderRadius.only(
                            topRight: Radius.circular(2.r),
                            bottomRight: Radius.circular(2.r),
                          ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
