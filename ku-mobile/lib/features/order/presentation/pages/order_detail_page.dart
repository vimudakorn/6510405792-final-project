import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/utils/currency_utils.dart';
import 'package:mobile_app/core/utils/date_time_utils.dart';
import 'package:mobile_app/core/utils/order_utils.dart';
import 'package:mobile_app/core/types/transport_type.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';
import 'package:mobile_app/features/order/domain/types/order_status.dart';
import 'package:mobile_app/features/order/presentation/controllers/order_detail_controller.dart';
import 'package:mobile_app/features/order/presentation/widgets/order_detail/order_detail_bottom_bar_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/order_detail/order_detail_canceled_banner_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/order_detail/order_detail_header_bar_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/order_detail/order_detail_menu_item_card_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/order_detail/order_detail_store_action_badge_widget.dart';

/// Page for displaying order detail
/// Receives orderId from route parameter
class OrderDetailPage extends ConsumerStatefulWidget {
  final String orderId;

  const OrderDetailPage({super.key, required this.orderId});

  @override
  ConsumerState<OrderDetailPage> createState() => _OrderDetailPageState();
}

class _OrderDetailPageState extends ConsumerState<OrderDetailPage> {
  @override
  void initState() {
    super.initState();
    // Fetch order detail from API using widget.orderId
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(orderDetailControllerProvider(widget.orderId).notifier)
          .findOrderDetail();
    });
  }

  @override
  void didUpdateWidget(covariant OrderDetailPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.orderId != widget.orderId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(orderDetailControllerProvider(widget.orderId).notifier)
            .findOrderDetail();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final orderDetailState = ref.watch(
      orderDetailControllerProvider(widget.orderId),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'รายละเอียดคำสั่ง',
          style:
              Theme.of(context).appBarTheme.titleTextStyle?.copyWith(
                fontWeight: FontWeight.bold,
              ) ??
              TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
      ),
      bottomNavigationBar: orderDetailState.when(
        data: (order) {
          if (order == null) return const SizedBox.shrink();
          final isCompletedOrCanceled =
              order.status == OrderStatus.completed ||
              order.status == OrderStatus.canceled;
          return isCompletedOrCanceled
              ? OrderDetailBottomBarWidget(order: order)
              : const SizedBox.shrink();
        },
        loading: () => const SizedBox.shrink(),
        error: (error, stackTrace) => const SizedBox.shrink(),
      ),
      body: orderDetailState.when(
        data: (order) {
          if (order == null) {
            return Center(
              child: Text(
                'ไม่พบข้อมูลออเดอร์',
                style: AppText.bodyMedium(context),
              ),
            );
          }

          final orderCode = OrderUtils.formatOrderCode(
            order.orderId,
            order.orderedAt,
          );
          final horizontalPadding = 16.w;

          final isWithin3Days =
              DateTime.now().difference(order.orderedAt).inDays <= 3;
          return SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.only(bottom: 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  OrderDetailHeaderBarWidget(orderCode: orderCode),
                  if (order.status == OrderStatus.canceled) ...[
                    OrderDetailCanceledBannerWidget(
                      horizontalPadding: horizontalPadding,
                    ),
                    SizedBox(height: 12.h),
                    Container(
                      width: double.infinity,
                      height: 6.h,
                      color: Colors.grey[200],
                    ),
                  ],
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      16.h,
                      horizontalPadding,
                      16.h,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Store section
                        Builder(
                          builder: (context) {
                            final storeName =
                                order.storeInfo?.storeName ??
                                order.storeName ??
                                'ร้านค้า';
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Row 1: store name + chevron circle
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        storeName,
                                        style: AppText.h5(
                                          context,
                                        ).copyWith(fontWeight: FontWeight.bold),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Container(
                                      padding: EdgeInsets.all(6.w),
                                      decoration: BoxDecoration(
                                        color: Colors.grey[200],
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        Icons.chevron_right,
                                        size: 18.sp,
                                        color: AppText.primaryTextColor(
                                          context,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 8.h),
                                // Row 2: order created date (short format)
                                Text(
                                  DateTimeUtils.formatOrderCreatedAt(
                                    order.orderedAt,
                                  ),
                                  style: AppText.bodyMedium(
                                    context,
                                  ).copyWith(color: Colors.grey[700]),
                                ),
                                SizedBox(height: 12.h),
                                // Row 3: two action badges
                                Row(
                                  children: [
                                    OrderDetailStoreActionBadgeWidget(
                                      icon: Iconsax.call,
                                      label: 'โทรหาร้านค้า',
                                      useEnabledStyle: true,
                                    ),
                                    // if (order.status ==
                                    //     OrderStatus.completed) ...[
                                    //   SizedBox(width: 8.w),
                                    //   OrderDetailStoreActionBadgeWidget(
                                    //     icon: Iconsax.shop,
                                    //     label: 'ให้คะแนนร้าน',
                                    //     onTap: () {
                                    //       context.go('/order/${widget.orderId}/store-review');
                                    //     },
                                    //   ),
                                    // ],
                                    if (order.status == OrderStatus.completed &&
                                        !(order.isStoreReviewed ?? false)) ...[
                                      SizedBox(width: 8.w),
                                      OrderDetailStoreActionBadgeWidget(
                                        icon: Iconsax.shop,
                                        label: isWithin3Days
                                            ? 'ให้คะแนนร้าน'
                                            : 'หมดเวลาให้คะแนน',
                                        onTap: isWithin3Days
                                            ? () async {
                                                await context.push(
                                                  '/order/${widget.orderId}/store-review',
                                                );
                                                if (!mounted) return;
                                                ref
                                                    .read(
                                                      orderDetailControllerProvider(
                                                        widget.orderId,
                                                      ).notifier,
                                                    )
                                                    .findOrderDetail();
                                              }
                                            : null,
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            );
                          },
                        ),
                        SizedBox(height: 16.h),
                        Divider(
                          height: 1,
                          thickness: 1,
                          color: Colors.grey[300],
                        ),
                        SizedBox(height: 16.h),
                        // Delivery / pickup section
                        Text(
                          order.orderType == TransportType.delivery
                              ? 'จัดส่ง'
                              : 'รับที่ร้าน',
                          style: AppText.h6(
                            context,
                          ).copyWith(fontWeight: FontWeight.bold),
                        ),
                        if (order.orderType == TransportType.delivery) ...[
                          SizedBox(height: 12.h),
                          // Rider rating badge (same style as store action badges)
                          // if (order.status == OrderStatus.completed) ...[
                          //   OrderDetailStoreActionBadgeWidget(
                          //     icon: Icons.star,
                          //     label: 'ให้คะแนนไรเดอร์',
                          //     onTap: () {
                          //       context.go('/order/${widget.orderId}/review');
                          //     },
                          //   ),
                          // ],
                          if (order.status == OrderStatus.completed &&
                              !(order.isRiderReviewed ?? false)) ...[
                            OrderDetailStoreActionBadgeWidget(
                              icon: isWithin3Days ? Icons.star : null,
                              label: isWithin3Days
                                  ? 'ให้คะแนนไรเดอร์'
                                  : 'หมดเวลาให้คะแนน',
                              onTap: isWithin3Days
                                  ? () async {
                                      await context.push(
                                        '/order/${widget.orderId}/review',
                                      );
                                      if (!mounted) return;
                                      ref
                                          .read(
                                            orderDetailControllerProvider(
                                              widget.orderId,
                                            ).notifier,
                                          )
                                          .findOrderDetail();
                                    }
                                  : null,
                            ),
                          ],
                          SizedBox(height: 18.h),
                          // CustomerName
                          Text(
                            order.customerInfo?.customerFullName ?? '',
                            style: AppText.bodyMedium(
                              context,
                            ).copyWith(fontWeight: FontWeight.w600),
                          ),
                          SizedBox(height: 4.h),
                          // CustomerPhoneNumber
                          Text(
                            order.customerInfo?.customerPhoneNumber ?? '',
                            style: AppText.bodyMedium(
                              context,
                            ).copyWith(color: Colors.grey[700]),
                          ),
                          SizedBox(height: 12.h),
                          // Store address (red pin)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.location_on,
                                size: 18.sp,
                                color: Colors.red,
                              ),
                              SizedBox(width: 8.w),
                              Expanded(
                                child: Text(
                                  order.storeInfo?.address ?? '-',
                                  style: AppText.bodyMedium(context),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 8.h),
                          // Customer address (primary pin)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.location_on,
                                size: 18.sp,
                                color: AppColors.primary,
                              ),
                              SizedBox(width: 8.w),
                              Expanded(
                                child: Text(
                                  order.customerInfo?.shippingAddress ?? '-',
                                  style: AppText.bodyMedium(context),
                                ),
                              ),
                            ],
                          ),
                        ],
                        if (order.orderType == TransportType.pickup) ...[
                          SizedBox(height: 16.h),
                          // CustomerName
                          Text(
                            order.customerInfo?.customerFullName ?? '',
                            style: AppText.bodyMedium(
                              context,
                            ).copyWith(fontWeight: FontWeight.w600),
                          ),
                          SizedBox(height: 4.h),
                          // CustomerPhoneNumber
                          Text(
                            order.customerInfo?.customerPhoneNumber ?? '',
                            style: AppText.bodyMedium(context),
                          ),
                          SizedBox(height: 12.h),
                          // Store address
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.location_on,
                                size: 18.sp,
                                color: Colors.red,
                              ),
                              SizedBox(width: 8.w),
                              Expanded(
                                child: Text(
                                  order.storeInfo?.address ?? '-',
                                  style: AppText.bodyMedium(context),
                                ),
                              ),
                            ],
                          ),
                        ],
                        SizedBox(height: 16.h),
                        Divider(
                          height: 1,
                          thickness: 1,
                          color: Colors.grey[300],
                        ),
                        SizedBox(height: 16.h),
                        // Menu items
                        if (order.items != null && order.items!.isNotEmpty) ...[
                          Text(
                            'เมนู',
                            style: AppText.h6(
                              context,
                            ).copyWith(fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 12.h),
                          ...order.items!.map(
                            (item) => OrderDetailMenuItemCardWidget(item: item),
                          ),
                          SizedBox(height: 16.h),
                          Divider(
                            height: 1,
                            thickness: 1,
                            color: Colors.grey[300],
                          ),
                          SizedBox(height: 16.h),
                        ],
                        // Price summary (same style as checkout)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'ค่าอาหาร',
                              style: AppText.bodyMedium(context),
                            ),
                            Text(
                              formatCurrency(_foodTotal(order)),
                              style: AppText.bodyMedium(context),
                            ),
                          ],
                        ),
                        if (order.transportPrice > 0 &&
                            order.orderType == TransportType.delivery) ...[
                          SizedBox(height: 1.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'ค่าจัดส่ง',
                                style: AppText.bodyMedium(context),
                              ),
                              Text(
                                formatCurrency(order.transportPrice),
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
                              style: AppText.bodyLarge(context).copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                            Text(
                              formatCurrency(order.totalPrice),
                              style: AppText.bodyLarge(context).copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12.h),
                        // Payment method + display label
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'วิธีการชำระเงิน',
                              style: AppText.bodyLarge(
                                context,
                              ).copyWith(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              order.paymentType?.displayLabel ?? '-',
                              style: AppText.bodyMedium(context),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64.sp, color: AppColors.error),
              SizedBox(height: 16.h),
              Text('เกิดข้อผิดพลาด', style: AppText.bodyLarge(context)),
              SizedBox(height: 8.h),
              Text(
                error.toString(),
                style: AppText.bodySmall(context),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 24.h),
              ElevatedButton(
                onPressed: () {
                  ref
                      .read(
                        orderDetailControllerProvider(widget.orderId).notifier,
                      )
                      .findOrderDetail();
                },
                child: const Text('ลองอีกครั้ง'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

double _foodTotal(Order order) {
  if (order.subTotal != null) return order.subTotal!;
  if (order.items == null || order.items!.isEmpty) return 0.0;
  return order.items!.fold(
    0.0,
    (sum, item) => sum + item.priceAtPurchase * item.quantity,
  );
}
