import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/features/order/domain/types/order_status.dart';
import 'package:mobile_app/features/order/presentation/controllers/order_controller.dart';
import 'package:mobile_app/features/order/presentation/widgets/order_history/order_history_filter_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/order_history/order_history_list_widget.dart';

class OrderHistoryPage extends ConsumerStatefulWidget {
  const OrderHistoryPage({super.key});

  @override
  ConsumerState<OrderHistoryPage> createState() => _OrderHistoryPageState();
}

class _OrderHistoryPageState extends ConsumerState<OrderHistoryPage> {
  static const double _loadMoreThreshold = 200;

  OrderHistoryFilter _selectedFilter = OrderHistoryFilter.inProgress;

  Future<void> _refetchForFilter(OrderHistoryFilter filter) async {
    final search = switch (filter) {
      OrderHistoryFilter.inProgress =>
        OrderStatus.values
            .where(
              (s) => s != OrderStatus.completed && s != OrderStatus.canceled,
            )
            .map((s) => 'status=${s.value}')
            .join('|'),
      OrderHistoryFilter.completed => 'status=${OrderStatus.completed.value}',
      OrderHistoryFilter.cancelled => 'status=${OrderStatus.canceled.value}',
    };

    await ref
        .read(orderControllerProvider.notifier)
        .findOrderHistoryPagination(
          page: 1,
          pageSize: 10,
          search: search,
          sortField: 'created_at',
          sortType: 'desc',
          includeDetail: true,
        );
  }

  @override
  void initState() {
    super.initState();
    // Fetch order history when page initializes
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _refetchForFilter(_selectedFilter);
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
            'ประวัติการสั่งซื้อ',
            style: AppText.h5(context).copyWith(fontWeight: FontWeight.bold),
          ),
        ),
      ),
      body: Column(
        children: [
          OrderHistoryFilterWidget(
            selectedFilter: _selectedFilter,
            onFilterChanged: (filter) {
              setState(() => _selectedFilter = filter);
              _refetchForFilter(filter);
            },
          ),
          Expanded(
            child: NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                final metrics = notification.metrics;
                if (metrics.pixels >=
                    metrics.maxScrollExtent - _loadMoreThreshold) {
                  ref.read(orderControllerProvider.notifier).loadMoreOrders();
                }
                return false;
              },
              child: CustomScrollView(
                slivers: const [OrderHistoryListWidget()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
