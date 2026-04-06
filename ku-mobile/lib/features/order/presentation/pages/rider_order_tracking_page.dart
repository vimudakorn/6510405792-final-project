import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:mobile_app/core/di/service_locator.dart' as di;
import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/features/order/domain/repositories/order_repository.dart';
import 'package:mobile_app/features/order/domain/types/order_cancel_actor_type.dart';
import 'package:mobile_app/features/order/domain/usecases/update_order_status_usecase.dart';
import 'package:mobile_app/features/order/presentation/widgets/order_cancel/store_rider_order_cancel_bottom_sheet.dart';
import 'package:mobile_app/features/order/presentation/providers/mock_rider_active_order_provider.dart';
import 'package:mobile_app/core/services/location_service.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/widget/drag_handle_sliver_delegate.dart';
import 'package:mobile_app/core/widget/slide_confirm_bar_widget.dart';
import 'package:mobile_app/core/utils/date_time_utils.dart';
import 'package:mobile_app/core/utils/order_utils.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';
import 'package:mobile_app/features/order/domain/types/order_status.dart';
import 'package:mobile_app/features/order/presentation/controllers/order_tracking_controller.dart';
import 'package:mobile_app/features/order/presentation/state/order_tracking_state.dart';
import 'package:mobile_app/features/order/presentation/providers/rider_active_order_provider.dart';
import 'package:mobile_app/features/order/presentation/widgets/rider_order_tracking/rider_order_tracking_map_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/rider_order_tracking/rider_tracking_status_content_widget.dart';
import 'package:mobile_app/features/store/domain/repositories/store_repository.dart';
import 'package:mobile_app/features/store/domain/usecase/get_store_detail_usecase.dart';

/// Page for rider to track and manage their active order.
/// Shows map with route from rider location to store.
class RiderOrderTrackingPage extends ConsumerStatefulWidget {
  final String orderId;

  const RiderOrderTrackingPage({super.key, required this.orderId});

  @override
  ConsumerState<RiderOrderTrackingPage> createState() =>
      _RiderOrderTrackingPageState();
}

class _RiderOrderTrackingPageState
    extends ConsumerState<RiderOrderTrackingPage> {
  final LocationService _locationService = LocationService();
  final GetStoreDetailUseCase _getStoreDetailUseCase = GetStoreDetailUseCase(
    di.sl<StoreRepository>(),
  );

  // Location states (rider-specific; tracking state comes from OrderTrackingController)
  Position? _riderPosition;
  LatLng? _riderLocation;
  LatLng? _storeLocation;
  bool _isLoadingLocation = true;
  bool _isLoadingStore = false;

  // Rider location sync: send to API every 3s when position changed
  Timer? _locationSyncTimer;
  double? _lastSentLat;
  double? _lastSentLng;
  static const _locationSyncInterval = Duration(seconds: 3);

  @override
  void initState() {
    super.initState();
    _loadRiderLocation();
    _startLocationSyncTimer();
  }

  @override
  void dispose() {
    _locationSyncTimer?.cancel();
    super.dispose();
  }

  void _startLocationSyncTimer() {
    _locationSyncTimer?.cancel();
    _locationSyncTimer = Timer.periodic(_locationSyncInterval, (_) {
      _syncRiderLocationIfChanged();
    });
  }

  Future<void> _syncRiderLocationIfChanged() async {
    if (!mounted) return;
    final position = await _locationService.getCurrentLocation();
    if (!mounted || position == null) return;

    final lat = position.latitude;
    final lng = position.longitude;

    // Update map as soon as a new location is received
    if (mounted) {
      setState(() {
        _riderPosition = position;
        _riderLocation = LatLng(lat, lng);
      });
    }

    final hasChanged = _lastSentLat != lat || _lastSentLng != lng;
    if (!hasChanged) return;

    final orderIdInt = int.tryParse(widget.orderId);
    if (orderIdInt == null || orderIdInt <= 0) return;

    final result = await di.sl<OrderRepository>().updateRiderLocation(
      orderId: widget.orderId,
      latitude: lat,
      longitude: lng,
    );

    if (mounted && result.isSuccess) {
      _lastSentLat = lat;
      _lastSentLng = lng;
    } else if (result.isFailure) {
      debugPrint('Rider location sync failed: ${result.failure.message}');
    }
  }

  Future<void> _loadRiderLocation() async {
    setState(() {
      _isLoadingLocation = true;
    });

    try {
      final position = await _locationService.getCurrentLocation();
      if (mounted && position != null) {
        setState(() {
          _riderPosition = position;
          _riderLocation = LatLng(position.latitude, position.longitude);
          _isLoadingLocation = false;
        });
        final detail = ref
            .read(orderTrackingControllerProvider(widget.orderId))
            .detail;
        if (detail != null) {
          _loadStoreLocation(detail);
        }
      } else {
        if (mounted) {
          setState(() {
            _isLoadingLocation = false;
          });
        }
      }
    } catch (e) {
      debugPrint('Error loading rider location: $e');
      if (mounted) {
        setState(() {
          _isLoadingLocation = false;
        });
      }
    }
  }

  Future<void> _loadStoreLocation(Order detail) async {
    final storeInfo = detail.storeInfo;
    if (storeInfo == null) {
      setState(() => _isLoadingStore = false);
      return;
    }
    setState(() {
      _isLoadingStore = true;
    });

    try {
      final storeId = storeInfo.storeId;
      final result = await _getStoreDetailUseCase(
        storeId: storeId,
        latitude: _riderPosition?.latitude,
        longitude: _riderPosition?.longitude,
      );

      result.when(
        success: (store) {
          if (mounted) {
            setState(() {
              _storeLocation = LatLng(
                double.parse(store.storeLatitude),
                double.parse(store.storeLongitude),
              );
              _isLoadingStore = false;
            });
          }
        },
        error: (failure) {
          debugPrint('Error loading store location: ${failure.message}');
          if (mounted) {
            setState(() {
              _isLoadingStore = false;
            });
          }
        },
      );
    } catch (e) {
      debugPrint('Error loading store location: $e');
      if (mounted) {
        setState(() {
          _isLoadingStore = false;
        });
      }
    }
  }

  Future<void> _onRiderCancelOrderPressed() async {
    final orderIdInt = int.tryParse(widget.orderId);
    if (orderIdInt == null || orderIdInt <= 0) {
      if (mounted) context.go('/page/rider/order');
      return;
    }
    await showStoreRiderOrderCancelBottomSheet(
      context: context,
      orderId: orderIdInt,
      actorType: OrderCancelActorType.rider,
      onSuccess: () {
        if (di.isMockModeEnabled()) {
          ref.read(mockRiderActiveOrderProvider.notifier).state = null;
          ref.invalidate(riderActiveOrderProvider);
        }
        if (mounted) context.go('/page/rider/order');
      },
    );
  }

  Future<void> _openGoogleMapsToDestination() async {
    final trackingState = ref.read(
      orderTrackingControllerProvider(widget.orderId),
    );
    final status = trackingState.status;
    final detail = trackingState.detail;
    final isDeliveringOrArrived =
        status == OrderStatus.delivering || status == OrderStatus.arrived;
    final hasCustomerLocation =
        detail?.snapshotLatitude != null && detail?.snapshotLongitude != null;
    double? lat;
    double? lon;
    if (isDeliveringOrArrived && hasCustomerLocation && detail != null) {
      lat = detail.snapshotLatitude;
      lon = detail.snapshotLongitude;
    } else if (_storeLocation != null) {
      lat = _storeLocation!.latitude;
      lon = _storeLocation!.longitude;
    }
    if (lat == null || lon == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ไม่พบตำแหน่งปลายทาง'),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return;
    }
    final url = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$lat,$lon',
    );
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ไม่สามารถเปิด Google Maps ได้'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final trackingState = ref.watch(
      orderTrackingControllerProvider(widget.orderId),
    );

    ref.listen<OrderTrackingState>(
      orderTrackingControllerProvider(widget.orderId),
      (prev, next) {
        if (next.detail != null &&
            next.detail != prev?.detail &&
            _riderLocation != null) {
          _loadStoreLocation(next.detail!);
        }
        if (next.status != prev?.status) {
          ref.invalidate(riderActiveOrderProvider);
        }
      },
    );

    final trackingStatus = trackingState.status;
    final showCancelAction = trackingStatus != null &&
        trackingStatus != OrderStatus.canceled &&
        trackingStatus != OrderStatus.completed;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        leadingWidth: 120.w,
        leading: Padding(
          padding: EdgeInsets.only(left: 16.w),
          child: Center(
            child: showCancelAction
                ? ElevatedButton(
                    onPressed: _onRiderCancelOrderPressed,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black87,
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 4.h,
                      ),
                      minimumSize: Size(0, 36.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      elevation: 2,
                    ),
                    child: Text(
                      'ยกเลิกออเดอร์',
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  )
                : IconButton(
                    onPressed: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/page/rider/order');
                      }
                    },
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black87,
                      elevation: 2,
                      padding: EdgeInsets.all(8.r),
                    ),
                    icon: Icon(Icons.arrow_back, size: 22.sp),
                  ),
          ),
        ),
      ),
      body: _buildBody(trackingState),
    );
  }

  Widget _buildBody(OrderTrackingState trackingState) {
    if (trackingState.error != null) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(24.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 48.sp, color: AppColors.error),
              SizedBox(height: 16.h),
              Text(trackingState.error!, style: AppText.bodyLarge(context)),
              SizedBox(height: 24.h),
              OutlinedButton(
                onPressed: () {
                  if (di.isMockModeEnabled()) {
                    ref.read(mockRiderActiveOrderProvider.notifier).state =
                        null;
                    ref.invalidate(riderActiveOrderProvider);
                  }
                  context.pop();
                },
                child: const Text('กลับ'),
              ),
            ],
          ),
        ),
      );
    }

    if (!trackingState.joinedRoom || _isLoadingLocation) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            SizedBox(height: 16.h),
            Text(
              _isLoadingLocation ? 'กำลังโหลดตำแหน่ง...' : 'กำลังเชื่อมต่อ...',
              style: AppText.bodyMedium(
                context,
              ).copyWith(color: Colors.grey[700]),
            ),
          ],
        ),
      );
    }

    if (trackingState.detail == null && trackingState.status == null) {
      return Center(
        child: Text(
          'รอข้อมูลออเดอร์',
          style: AppText.bodyMedium(context).copyWith(color: Colors.grey[700]),
        ),
      );
    }

    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final mapHeight = screenWidth;
    final remainingHeight = screenHeight - mapHeight;
    final minChildSizeRatio = remainingHeight / screenHeight;

    final detail = trackingState.detail;
    final status = trackingState.status;
    final isDeliveringOrArrived =
        status == OrderStatus.delivering || status == OrderStatus.arrived;
    final hasCustomerLocation =
        detail?.snapshotLatitude != null && detail?.snapshotLongitude != null;
    final destinationLocation =
        (isDeliveringOrArrived && hasCustomerLocation && detail != null)
        ? LatLng(detail.snapshotLatitude!, detail.snapshotLongitude!)
        : _storeLocation;

    return SizedBox(
      height: screenHeight,
      child: Stack(
        children: [
          // Map View
          SizedBox(
            height: mapHeight,
            child: RiderOrderTrackingMapWidget(
              riderLocation: _riderLocation,
              storeLocation: destinationLocation,
              isLoading:
                  _isLoadingStore && destinationLocation == _storeLocation,
            ),
          ),
          // Bottom Sheet
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            top: 0,
            child: _buildBottomSheet(minChildSizeRatio),
          ),
        ],
      ),
    );
  }

  /// Maps order status to rider stage index (0-3)
  /// Returns -1 if status doesn't match any stage
  int _getRiderStageIndex(OrderStatus status) {
    switch (status) {
      case OrderStatus.preparing:
        return 0; // Waiting for food
      case OrderStatus.pickingUp:
        return 1; // Pick up food
      case OrderStatus.delivering:
        return 2; // Delivering
      case OrderStatus.arrived:
        return 3; // Confirm
      default:
        return -1; // No active stage
    }
  }

  Widget _buildRiderStageBar(OrderStatus status) {
    final currentStage = _getRiderStageIndex(status);
    final stages = [
      {'name': 'รออาหาร', 'number': 1},
      {'name': 'รับอาหาร', 'number': 2},
      {'name': 'จัดส่ง', 'number': 3},
      {'name': 'ยืนยัน', 'number': 4},
    ];

    return Stack(
      children: [
        // Connector lines (behind circles, centered)
        // Center vertically with circle (half of 48.w)
        Positioned(
          left: 0,
          right: 0,
          top: 17.w,
          child: Row(
            children: [
              // Space for first circle (half circle width)
              SizedBox(width: 24.w),
              // Connector lines between circles
              Expanded(
                child: Container(
                  height: 2.h,
                  decoration: BoxDecoration(
                    color: currentStage > 0
                        ? AppColors.primaryTextLight
                        : Colors.grey[300],
                    borderRadius: BorderRadius.circular(1.r),
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  height: 2.h,
                  decoration: BoxDecoration(
                    color: currentStage > 1
                        ? AppColors.primaryTextLight
                        : Colors.grey[300],
                    borderRadius: BorderRadius.circular(1.r),
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  height: 2.h,
                  decoration: BoxDecoration(
                    color: currentStage > 2
                        ? AppColors.primaryTextLight
                        : Colors.grey[300],
                    borderRadius: BorderRadius.circular(1.r),
                  ),
                ),
              ),
              // Space for last circle (half circle width)
              SizedBox(width: 24.w),
            ],
          ),
        ),
        // Stage circles and labels
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (int i = 0; i < stages.length; i++)
              Column(
                children: [
                  Container(
                    width: 35.w,
                    height: 35.w,
                    decoration: BoxDecoration(
                      color: currentStage >= i
                          ? AppColors.primaryTextLight
                          : Colors.grey[300],
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        stages[i]['number'].toString(),
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                          color: currentStage >= i
                              ? Colors.white
                              : Colors.grey[500],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    stages[i]['name'] as String,
                    style: AppText.bodySmall(context).copyWith(
                      color: currentStage >= i
                          ? AppColors.primaryTextLight
                          : Colors.grey[600],
                      fontWeight: currentStage >= i
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildBottomSheet(double minChildSizeRatio) {
    final trackingState = ref.read(
      orderTrackingControllerProvider(widget.orderId),
    );
    final detail = trackingState.detail;
    final orderStatus =
        trackingState.status ?? detail?.status ?? OrderStatus.pending;

    return LayoutBuilder(
      builder: (context, constraints) {
        return DraggableScrollableSheet(
          initialChildSize: minChildSizeRatio,
          minChildSize: minChildSizeRatio,
          maxChildSize: 0.8,
          builder: (context, scrollController) {
            return Container(
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20.r),
                  topRight: Radius.circular(20.r),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Expanded(
                    child: CustomScrollView(
                      controller: scrollController,
                      slivers: [
                        SliverPersistentHeader(
                          pinned: true,
                          delegate: DragHandleSliverDelegate(
                            extent: 40,
                            margin: const EdgeInsets.only(top: 12, bottom: 24),
                          ),
                        ),
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(16.w, 2.h, 16.w, 16.h),
                          sliver: SliverToBoxAdapter(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Stage Bar
                                _buildRiderStageBar(orderStatus),
                                SizedBox(height: 16.h),
                                // Divider
                                Divider(height: 1, color: Colors.grey[300]),
                                SizedBox(height: 12.h),
                                // Order ID and Date/Time
                                if (detail != null)
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        '#${OrderUtils.formatOrderCode(detail.orderId, detail.orderedAt)}',
                                        style: AppText.bodyMedium(
                                          context,
                                        ).copyWith(fontWeight: FontWeight.w600),
                                      ),
                                      Text(
                                        DateTimeUtils.formatOrderLocalDateTime(
                                          detail.orderedAt,
                                        ),
                                        style: AppText.bodySmall(
                                          context,
                                        ).copyWith(color: Colors.grey[600]),
                                      ),
                                    ],
                                  ),
                                SizedBox(height: 8.h),
                                // Action Buttons
                                if (detail != null)
                                  Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton(
                                          onPressed:
                                              _openGoogleMapsToDestination,
                                          style: OutlinedButton.styleFrom(
                                            backgroundColor: Colors.transparent,
                                            foregroundColor:
                                                AppColors.primaryTextLight,
                                            side: BorderSide(
                                              color: AppColors.primaryTextLight,
                                              width: 1.5,
                                            ),
                                            padding: EdgeInsets.symmetric(
                                              vertical: 6.h,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8.r),
                                            ),
                                          ),
                                          child: Text(
                                            'ดูแผนที่',
                                            style: AppText.bodyMedium(context)
                                                .copyWith(
                                                  color: AppColors
                                                      .primaryTextLight,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 12.w),
                                      Expanded(
                                        child: OutlinedButton(
                                          onPressed: () {
                                            context.push(
                                              '/order/rider/${widget.orderId}',
                                            );
                                          },
                                          style: OutlinedButton.styleFrom(
                                            backgroundColor: Colors.transparent,
                                            foregroundColor:
                                                AppColors.primaryTextLight,
                                            side: BorderSide(
                                              color: AppColors.primaryTextLight,
                                              width: 1.5,
                                            ),
                                            padding: EdgeInsets.symmetric(
                                              vertical: 6.h,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8.r),
                                            ),
                                          ),
                                          child: Text(
                                            'รายละเอียดออเดอร์',
                                            style: AppText.bodyMedium(context)
                                                .copyWith(
                                                  color: AppColors
                                                      .primaryTextLight,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                SizedBox(height: 12.h),
                                Divider(height: 1, color: Colors.grey[300]),
                                SizedBox(height: 10.h),
                                if (orderStatus == OrderStatus.preparing ||
                                    orderStatus == OrderStatus.pickingUp ||
                                    orderStatus == OrderStatus.delivering ||
                                    orderStatus == OrderStatus.arrived)
                                  RiderTrackingStatusContentWidget(
                                    orderStatus: orderStatus,
                                    detail: detail,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (orderStatus == OrderStatus.pickingUp ||
                      orderStatus == OrderStatus.delivering ||
                      orderStatus == OrderStatus.arrived)
                    SafeArea(
                      top: false,
                      child: _buildSlideActionBar(orderStatus),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  /// Bottom bar: slide to trigger, then confirm/cancel via overlay.
  Widget _buildSlideActionBar(OrderStatus orderStatus) {
    final String label;
    final String confirmTitle;
    final String confirmMessage;
    final OrderStatus nextStatus;
    switch (orderStatus) {
      case OrderStatus.pickingUp:
        label = 'ยืนยันการรับอาหาร';
        confirmTitle = 'ยืนยันการรับอาหารแล้ว?';
        confirmMessage =
            'กรุณากดยืนยันเมื่อคุณรับอาหารจากร้านค้าเรียบร้อยแล้ว และพร้อมออกเดินทางไปส่งมอบให้ลูกค้า';
        nextStatus = OrderStatus.delivering;
        break;
      case OrderStatus.delivering:
        label = 'ยืนยันถึงที่หมายแล้ว';
        confirmTitle = 'ยืนยันถึงที่หมายแล้ว?';
        confirmMessage =
            'กรุณากดยืนยันเมื่อคุณเดินทางถึงสถานที่ส่งมอบลูกค้าแล้ว';
        nextStatus = OrderStatus.arrived;
        break;
      case OrderStatus.arrived:
        label = 'ยืนยันส่งมอบออเดอร์';
        confirmTitle = 'ยืนยันส่งมอบออเดอร์แล้ว?';
        confirmMessage =
            'กรุณากดยืนยันเมื่อคุณส่งมอบคำสั่งซื้อให้ลูกค้าเรียบร้อยแล้ว ออเดอร์นี้จะถูกปิดและถือว่าเสร็จสิ้น';
        nextStatus = OrderStatus.completed;
        break;
      default:
        label = '';
        confirmTitle = 'ยืนยันการเปลี่ยนสถานะ';
        confirmMessage = label;
        nextStatus = orderStatus;
    }
    return SlideConfirmBarWidget(
      label: label,
      confirmTitle: confirmTitle,
      confirmMessage: confirmMessage,
      onConfirm: () => _onSlideActionTriggered(nextStatus),
    );
  }

  Future<void> _onSlideActionTriggered(OrderStatus nextStatus) async {
    final orderIdInt = int.tryParse(widget.orderId);
    if (orderIdInt == null || orderIdInt <= 0) return;
    final result = await UpdateOrderStatusUseCase(di.sl<OrderRepository>())(
      orderId: orderIdInt,
      status: nextStatus,
    );
    // if (!context.mounted) return;
    result.when(
      success: (_) {
        // UI will update from socket / state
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
}
