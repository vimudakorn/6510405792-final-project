import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';
import 'package:mobile_app/features/order/presentation/controllers/order_detail_controller.dart';
import 'package:mobile_app/features/order/presentation/controllers/order_tracking_controller.dart';
import 'package:mobile_app/features/order/presentation/widgets/rider_order_detail/rider_order_detail_store_section_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/store_order_detail/store_order_detail_customer_info_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/store_order_detail/store_order_detail_header_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/store_order_detail/store_order_detail_order_items_section_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/store_order_detail/store_order_detail_order_type_row_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/store_order_detail/store_order_detail_rider_info_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/store_order_detail/store_order_detail_status_section_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/store_order_detail/store_order_detail_total_row_widget.dart';

/// Admin view of order detail using rider-style layout.
class AdminOrderDetailPage extends ConsumerStatefulWidget {
  const AdminOrderDetailPage({super.key, required this.orderId});

  final String orderId;

  @override
  ConsumerState<AdminOrderDetailPage> createState() =>
      _AdminOrderDetailPageState();
}

class _AdminOrderDetailPageState extends ConsumerState<AdminOrderDetailPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(orderDetailControllerProvider(widget.orderId).notifier)
          .findOrderDetail(type: 'admin');
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(orderTrackingControllerProvider(widget.orderId));

    final orderDetailState = ref.watch(
      orderDetailControllerProvider(widget.orderId),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('รายละเอียดคำสั่งซื้อ')),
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
          return SingleChildScrollView(child: _buildOrderDetailContent(order));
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
          showConnectorLine:
              order.riderInfo != null || order.customerInfo != null,
        ),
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
        StoreOrderDetailTotalRowWidget(order: order, subtle: true),
      ],
    );
  }
}
