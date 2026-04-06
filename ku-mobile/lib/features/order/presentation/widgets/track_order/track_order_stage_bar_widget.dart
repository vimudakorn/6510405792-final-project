import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/types/transport_type.dart';
import 'package:mobile_app/features/order/domain/types/order_status.dart';
import 'package:mobile_app/features/order/presentation/widgets/track_order/track_order_utils.dart';

/// Horizontal stage bar: schedule → restaurant → two_wheeler/bag → location_on/record_circle
/// with animated segments between icons.
/// For pickup: bag (index 2), record_circle (index 3).
class TrackOrderStageBarWidget extends StatefulWidget {
  final OrderStatus status;
  final TransportType? orderType;

  const TrackOrderStageBarWidget({
    super.key,
    required this.status,
    this.orderType,
  });

  @override
  State<TrackOrderStageBarWidget> createState() =>
      _TrackOrderStageBarWidgetState();
}

class _TrackOrderStageBarWidgetState extends State<TrackOrderStageBarWidget>
    with SingleTickerProviderStateMixin {
  static const _iconsDelivery = [
    Icons.schedule,
    Icons.restaurant,
    Icons.two_wheeler,
    Icons.location_on,
  ];

  static const _iconsPickup = [
    Icons.schedule,
    Icons.restaurant,
    Iconsax.bag_2,
    Iconsax.tick_circle,
  ];

  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
    _animation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<IconData> get _icons =>
      widget.orderType == TransportType.pickup ? _iconsPickup : _iconsDelivery;

  @override
  Widget build(BuildContext context) {
    final current = stageIndexForStatus(widget.status);
    final isCanceled = widget.status == OrderStatus.canceled;
    final icons = _icons;

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, _) {
        return Row(
          children: [
            for (var i = 0; i < icons.length; i++) ...[
              if (i > 0)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.w),
                    child: _SegmentTrack(
                      segmentIndex: i - 1,
                      current: current,
                      isCanceled: isCanceled,
                      progressValue: _animation.value,
                    ),
                  ),
                ),
              Icon(
                icons[i],
                size: 18.sp,
                color: _colorForStage(i, current, isCanceled),
              ),
            ],
          ],
        );
      },
    );
  }

  Color _colorForStage(int index, int current, bool isCanceled) {
    if (isCanceled || current < 0) return Colors.grey[400]!;
    if (index < current) return AppColors.primary.withOpacity(0.7);
    if (index == current) return AppColors.primary;
    return Colors.grey[400]!;
  }
}

class _SegmentTrack extends StatelessWidget {
  final int segmentIndex;
  final int current;
  final bool isCanceled;
  final double progressValue;

  const _SegmentTrack({
    required this.segmentIndex,
    required this.current,
    required this.isCanceled,
    required this.progressValue,
  });

  @override
  Widget build(BuildContext context) {
    final isCompletedSegment =
        !isCanceled && current >= 0 && segmentIndex < current;
    final isActiveSegment =
        !isCanceled && current >= 0 && segmentIndex == current && current < 3;

    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              height: 2.h,
              width: double.infinity,
              color: Colors.grey[400],
            ),
            if (isCompletedSegment)
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: constraints.maxWidth,
                child: Container(color: AppColors.primary),
              ),
            if (isActiveSegment)
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: constraints.maxWidth * progressValue,
                child: Container(color: AppColors.primary.withOpacity(0.5)),
              ),
          ],
        );
      },
    );
  }
}
