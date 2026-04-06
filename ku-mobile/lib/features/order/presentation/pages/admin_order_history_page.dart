import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';
import 'package:mobile_app/features/order/presentation/controllers/order_controller.dart';
import 'package:mobile_app/features/order/presentation/widgets/order_history/order_history_list_widget.dart';

class AdminOrderHistoryPage extends ConsumerStatefulWidget {
  const AdminOrderHistoryPage({super.key});

  @override
  ConsumerState<AdminOrderHistoryPage> createState() =>
      _AdminOrderHistoryPageState();
}

class _AdminOrderHistoryPageState extends ConsumerState<AdminOrderHistoryPage> {
  static const double _loadMoreThreshold = 200;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await ref
          .read(orderControllerProvider.notifier)
          .findOrderHistoryPagination(
            page: 1,
            pageSize: 10,
            search: '',
            sortField: 'created_at',
            sortType: 'desc',
            includeDetail: true,
            type: 'admin',
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: Text(
            'ประวัติคำสั่งซื้อ',
            style: AppText.h5(context).copyWith(fontWeight: FontWeight.bold),
          ),
        ),
      ),
      body: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          final metrics = notification.metrics;
          if (metrics.pixels >= metrics.maxScrollExtent - _loadMoreThreshold) {
            ref.read(orderControllerProvider.notifier).loadMoreOrders();
          }
          return false;
        },
        child: CustomScrollView(
          slivers: [
            OrderHistoryListWidget(
              showReorderButton: false,
              orderTapRouteBuilder: _adminOrderDetailRoute,
            ),
          ],
        ),
      ),
    );
  }

  String _adminOrderDetailRoute(Order order) => '/order/admin/${order.orderId}';
}
