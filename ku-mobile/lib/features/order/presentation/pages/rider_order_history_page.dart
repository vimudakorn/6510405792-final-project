import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/providers/order_provider.dart';
import 'package:mobile_app/core/providers/rider_provider.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/features/order/presentation/widgets/order_history/rider_order_history_list_widget.dart';

/// Rider-only order history: all statuses, no filter tabs, same paging as
/// [OrderHistoryListWidget] via [RiderOrderHistoryListWidget] + rider home card.
class RiderOrderHistoryPage extends ConsumerStatefulWidget {
  const RiderOrderHistoryPage({super.key});

  @override
  ConsumerState<RiderOrderHistoryPage> createState() =>
      _RiderOrderHistoryPageState();
}

class _RiderOrderHistoryPageState extends ConsumerState<RiderOrderHistoryPage> {
  static const double _loadMoreThreshold = 200;

  bool _bootstrapDone = false;
  bool _noRiderId = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  Future<void> _bootstrap() async {
    var rider = ref.read(getRiderDetailControllerProvider).valueOrNull;
    if (rider?.riderId == null) {
      await ref
          .read(getRiderDetailControllerProvider.notifier)
          .loadRiderDetail();
    }
    final id = ref.read(getRiderDetailControllerProvider).valueOrNull?.riderId;
    if (!mounted) return;
    if (id == null) {
      setState(() {
        _bootstrapDone = true;
        _noRiderId = true;
      });
      return;
    }

    await ref
        .read(orderControllerProvider.notifier)
        .findOrderHistoryPagination(
          page: 1,
          pageSize: 10,
          search: 'rider_id=$id',
          sortField: 'created_at',
          sortType: 'desc',
          includeDetail: true,
          type: 'rider',
        );
    if (!mounted) return;
    setState(() => _bootstrapDone = true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: Text(
            'ประวัติการรับงาน',
            style: AppText.h5(context).copyWith(fontWeight: FontWeight.bold),
          ),
        ),
      ),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (!_bootstrapDone) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_noRiderId) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(24.w),
          child: Text(
            'ไม่พบข้อมูลไรเดอร์ กรุณาลองใหม่อีกครั้ง',
            textAlign: TextAlign.center,
            style: AppText.bodyMedium(
              context,
            ).copyWith(color: AppText.secondaryTextColor(context)),
          ),
        ),
      );
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        final metrics = notification.metrics;
        if (metrics.pixels >= metrics.maxScrollExtent - _loadMoreThreshold) {
          ref.read(orderControllerProvider.notifier).loadMoreOrders();
        }
        return false;
      },
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            sliver: const RiderOrderHistoryListWidget(),
          ),
        ],
      ),
    );
  }
}
