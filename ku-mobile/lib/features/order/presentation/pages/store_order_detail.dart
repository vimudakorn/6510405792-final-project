import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/di/service_locator.dart' as di;
import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/core/types/transport_type.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';
import 'package:mobile_app/features/order/domain/repositories/order_repository.dart';
import 'package:mobile_app/features/order/domain/types/order_cancel_actor_type.dart';
import 'package:mobile_app/features/order/domain/types/order_status.dart';
import 'package:mobile_app/features/order/domain/usecases/update_order_status_usecase.dart';
import 'package:mobile_app/features/order/presentation/widgets/order_cancel/store_rider_order_cancel_bottom_sheet.dart';
import 'package:mobile_app/features/order/presentation/controllers/order_detail_controller.dart';
import 'package:mobile_app/features/order/presentation/controllers/order_tracking_controller.dart';
import 'package:mobile_app/features/order/presentation/widgets/store_order_detail/store_order_detail_customer_info_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/store_order_detail/store_order_detail_header_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/store_order_detail/store_order_detail_order_items_section_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/store_order_detail/store_order_detail_order_type_row_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/store_order_detail/store_order_detail_rider_info_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/store_order_detail/store_order_detail_slide_action_bar_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/store_order_detail/store_order_detail_status_section_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/store_order_detail/store_order_detail_total_row_widget.dart';

/// Store view of a single order.
class StoreOrderDetailPage extends ConsumerStatefulWidget {
  const StoreOrderDetailPage({super.key, required this.orderId});

  final String orderId;

  @override
  ConsumerState<StoreOrderDetailPage> createState() =>
      _StoreOrderDetailPageState();
}

class _StoreOrderDetailPageState extends ConsumerState<StoreOrderDetailPage> {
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
    // Join Socket.IO order room while this page is open; backend typically only
    // routes realtime payloads after join. [OrderSocketStateSync] patches
    // [orderDetailControllerProvider] from the same socket events.
    ref.watch(orderTrackingControllerProvider(widget.orderId));

    final orderDetailState = ref.watch(
      orderDetailControllerProvider(widget.orderId),
    );
    final order = orderDetailState.valueOrNull;
    final hideCancelStoreDeliveryLateStage =
        order != null &&
        order.orderType == TransportType.delivery &&
        (order.status == OrderStatus.delivering ||
            order.status == OrderStatus.arrived ||
            order.status == OrderStatus.completed);
    final showCancelAction =
        order != null &&
        order.status != OrderStatus.canceled &&
        order.status != OrderStatus.completed &&
        !hideCancelStoreDeliveryLateStage;
    return Scaffold(
      appBar: AppBar(
        title: Text('รายละเอียดคำสั่งซื้อ'),
        actions: [
          if (showCancelAction)
            TextButton(
              onPressed: _onCancelOrderTapped,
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
          final showSlideBar =
              order.status == OrderStatus.pending ||
              order.status == OrderStatus.preparing;
          if (showSlideBar) {
            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: _buildOrderDetailContent(order),
                  ),
                ),
                StoreOrderDetailTotalRowWidget(order: order),
                SafeArea(
                  top: false,
                  child: StoreOrderDetailSlideActionBarWidget(
                    order: order,
                    onConfirm: _onSlideActionTriggered,
                  ),
                ),
              ],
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
                child: StoreOrderDetailTotalRowWidget(order: order),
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
        if (order.riderInfo != null) ...[
          StoreOrderDetailRiderInfoWidget(
            riderInfo: order.riderInfo!,
            showConnectorLine: order.customerInfo != null,
          ),
        ],
        if (order.customerInfo != null) ...[
          StoreOrderDetailCustomerInfoWidget(
            customerInfo: order.customerInfo!,
            shippingAddressDisplay: order.shippingInfo ?? '-',
          ),
        ],
        StoreOrderDetailOrderItemsSectionWidget(items: order.items),
      ],
    );
  }

  Future<void> _onSlideActionTriggered(OrderStatus nextStatus) async {
    final orderId = int.tryParse(widget.orderId);
    if (orderId == null || orderId <= 0) return;
    final result = await UpdateOrderStatusUseCase(di.sl<OrderRepository>())(
      orderId: orderId,
      status: nextStatus,
    );
    if (!context.mounted) return;
    result.when(
      success: (_) {
        ref
            .read(orderDetailControllerProvider(widget.orderId).notifier)
            .findOrderDetail();
      },
      error: (failure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(failure.userMessage),
            backgroundColor: AppColors.error,
          ),
        );
      },
    );
  }

  Future<void> _onCancelOrderTapped() async {
    final orderId = int.tryParse(widget.orderId);
    if (orderId == null || orderId <= 0) return;
    await showStoreRiderOrderCancelBottomSheet(
      context: context,
      orderId: orderId,
      actorType: OrderCancelActorType.store,
      onSuccess: () {
        ref
            .read(orderDetailControllerProvider(widget.orderId).notifier)
            .findOrderDetail();
      },
    );
  }
}
