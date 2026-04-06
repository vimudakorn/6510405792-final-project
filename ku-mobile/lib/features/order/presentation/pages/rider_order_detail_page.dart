import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';
import 'package:mobile_app/features/order/domain/types/order_cancel_actor_type.dart';
import 'package:mobile_app/features/order/domain/types/order_status.dart';
import 'package:mobile_app/features/order/presentation/widgets/order_cancel/store_rider_order_cancel_bottom_sheet.dart';
import 'package:mobile_app/features/order/presentation/controllers/order_detail_controller.dart';
import 'package:mobile_app/features/order/presentation/controllers/order_tracking_controller.dart';
import 'package:mobile_app/features/order/presentation/widgets/rider_order_detail/rider_order_detail_delivery_earnings_bar_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/rider_order_detail/rider_order_detail_store_section_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/store_order_detail/store_order_detail_customer_info_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/store_order_detail/store_order_detail_header_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/store_order_detail/store_order_detail_order_items_section_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/store_order_detail/store_order_detail_order_type_row_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/store_order_detail/store_order_detail_status_section_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/store_order_detail/store_order_detail_total_row_widget.dart';

/// Rider view: store (with connector to customer when present), customer,
/// items, in-scroll order total row; fixed bottom bar is delivery-fee earnings.
class RiderOrderDetailPage extends ConsumerStatefulWidget {
  const RiderOrderDetailPage({super.key, required this.orderId});

  final String orderId;

  @override
  ConsumerState<RiderOrderDetailPage> createState() =>
      _RiderOrderDetailPageState();
}

class _RiderOrderDetailPageState extends ConsumerState<RiderOrderDetailPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(orderDetailControllerProvider(widget.orderId).notifier)
          .findOrderDetail();
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(orderTrackingControllerProvider(widget.orderId));

    final orderDetailState = ref.watch(
      orderDetailControllerProvider(widget.orderId),
    );
    final orderForCancel = orderDetailState.valueOrNull;
    final showCancelAction =
        orderForCancel != null &&
        orderForCancel.status != OrderStatus.canceled &&
        orderForCancel.status != OrderStatus.completed;
    return Scaffold(
      appBar: AppBar(
        title: const Text('รายละเอียดคำสั่งซื้อ'),
        actions: [
          if (showCancelAction)
            TextButton(
              onPressed: () async {
                final id = int.tryParse(widget.orderId);
                if (id == null || id <= 0) return;
                await showStoreRiderOrderCancelBottomSheet(
                  context: context,
                  orderId: id,
                  actorType: OrderCancelActorType.rider,
                  onSuccess: () {
                    ref
                        .read(
                          orderDetailControllerProvider(
                            widget.orderId,
                          ).notifier,
                        )
                        .findOrderDetail();
                  },
                );
              },
              child: Text(
                'ยกเลิก',
                style: TextStyle(
                  color: AppColors.error,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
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
          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: _buildOrderDetailContent(order),
                ),
              ),
              SafeArea(
                top: false,
                child: RiderOrderDetailDeliveryEarningsBarWidget(order: order),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
      ),
    );
  }

  Widget _buildOrderDetailContent(Order order) {
    return Column(
      children: [
        StoreOrderDetailHeaderWidget(order: order),
        StoreOrderDetailStatusSectionWidget(order: order),
        Divider(color: Colors.grey[200], thickness: 8.h, height: 8.h),
        StoreOrderDetailOrderTypeRowWidget(order: order),
        RiderOrderDetailStoreSectionWidget(
          order: order,
          showConnectorLine: order.customerInfo != null,
        ),
        if (order.customerInfo != null) ...[
          StoreOrderDetailCustomerInfoWidget(
            customerInfo: order.customerInfo!,
            shippingAddressDisplay: order.shippingInfo ?? '-',
          ),
        ],
        StoreOrderDetailOrderItemsSectionWidget(items: order.items),
        StoreOrderDetailTotalRowWidget(order: order, subtle: true),
      ],
    );
  }
}
