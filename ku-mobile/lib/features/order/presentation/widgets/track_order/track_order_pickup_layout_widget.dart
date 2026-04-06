import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:mobile_app/core/di/service_locator.dart' as di;
import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/widget/confirmation_bottom_sheet.dart';
import 'package:mobile_app/core/types/transport_type.dart';
import 'package:mobile_app/core/services/location_service.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';
import 'package:mobile_app/features/order/domain/repositories/order_repository.dart';
import 'package:mobile_app/features/order/domain/types/order_status.dart';
import 'package:mobile_app/features/order/domain/usecases/update_order_status_usecase.dart';
import 'package:mobile_app/features/store/domain/repositories/store_repository.dart';
import 'package:mobile_app/features/store/domain/usecase/get_store_detail_usecase.dart';
import 'package:mobile_app/features/order/presentation/widgets/track_order/track_order_map_bottom_sheet_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/track_order/track_order_pickup_map_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/track_order/track_order_status_floating_section_widget.dart';
import 'package:mobile_app/core/theme/app_text.dart';

/// Layout for pickup orders: map with store (red) and user (blue + accuracy) from the start.
class TrackOrderPickupLayoutWidget extends StatefulWidget {
  const TrackOrderPickupLayoutWidget({
    super.key,
    required this.orderId,
    required this.detail,
    required this.orderStatus,
  });

  final String orderId;
  final Order detail;
  final OrderStatus orderStatus;

  @override
  State<TrackOrderPickupLayoutWidget> createState() =>
      _TrackOrderPickupLayoutWidgetState();
}

class _TrackOrderPickupLayoutWidgetState
    extends State<TrackOrderPickupLayoutWidget> {
  final _sheetExtent = ValueNotifier<double>(0.0);
  final _locationService = LocationService();
  late final GetStoreDetailUseCase _getStoreDetailUseCase;

  LatLng? _storeLocation;
  LatLng? _userLocation;
  double? _userAccuracy;
  bool _isLoading = true;

  Timer? _userLocationTimer;
  static const _userLocationInterval = Duration(seconds: 3);

  @override
  void initState() {
    super.initState();
    _getStoreDetailUseCase = GetStoreDetailUseCase(di.sl<StoreRepository>());
    _loadLocations();
    _startUserLocationTimer();
  }

  @override
  void dispose() {
    _userLocationTimer?.cancel();
    _sheetExtent.dispose();
    super.dispose();
  }

  void _startUserLocationTimer() {
    _userLocationTimer?.cancel();
    _userLocationTimer = Timer.periodic(_userLocationInterval, (_) {
      _refreshUserLocation();
    });
  }

  Future<void> _refreshUserLocation() async {
    if (!mounted) return;
    final position = await _locationService.getCurrentLocation();
    if (!mounted || position == null) return;
    setState(() {
      _userLocation = LatLng(position.latitude, position.longitude);
      _userAccuracy = position.accuracy;
    });
  }

  Future<void> _loadLocations() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    final storeId = widget.detail.storeInfo?.storeId ?? 0;
    final storeFuture = _getStoreDetailUseCase(storeId: storeId);
    final userFuture = _locationService.getCurrentLocation();

    await Future.wait([storeFuture, userFuture]);

    if (!mounted) return;

    LatLng? storeLoc;
    LatLng? userLoc;
    double? accuracy;

    final storeResult = await storeFuture;
    storeResult.when(
      success: (store) {
        storeLoc = LatLng(
          double.parse(store.storeLatitude),
          double.parse(store.storeLongitude),
        );
      },
      error: (_) {},
    );

    final position = await userFuture;
    if (position != null) {
      userLoc = LatLng(position.latitude, position.longitude);
      accuracy = position.accuracy;
    }

    if (mounted) {
      setState(() {
        _storeLocation = storeLoc;
        _userLocation = userLoc;
        _userAccuracy = accuracy;
        _isLoading = false;
      });
    }
  }

  Future<void> _openGoogleMapsToStore() async {
    if (_storeLocation == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ไม่พบตำแหน่งร้านค้า'),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return;
    }
    final url = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=${_storeLocation!.latitude},${_storeLocation!.longitude}',
    );
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ไม่สามารถเปิด Google Maps ได้'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final mapHeight = screenHeight * 0.65;
    const sheetInitialSize = 0.38;
    const sheetMinSize = 0.38;
    final statusCardGap = 16.h;
    final bottomBarReservedHeight = widget.orderStatus == OrderStatus.pickingUp
        ? (MediaQuery.paddingOf(context).bottom + 56.0)
        : null;

    return SizedBox(
      height: screenHeight,
      child: NotificationListener<DraggableScrollableNotification>(
        onNotification: (n) {
          _sheetExtent.value = n.extent;
          return false;
        },
        child: Stack(
          children: [
            SizedBox(
              height: mapHeight,
              child: TrackOrderPickupMapWidget(
                storeLocation: _storeLocation,
                storeName: widget.detail.storeInfo?.storeName ?? '',
                userLocation: _userLocation,
                userAccuracy: _userAccuracy,
                isLoading: _isLoading,
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              top: 0,
              child: TrackOrderMapBottomSheetWidget(
                orderId: widget.orderId,
                detail: widget.detail,
                orderType: TransportType.pickup,
                initialChildSize: sheetInitialSize,
                minChildSize: sheetMinSize,
                maxChildSize: 0.65,
                bottomBarReservedHeight: bottomBarReservedHeight,
              ),
            ),
            TrackOrderStatusFloatingSectionWidget(
              orderStatus: widget.orderStatus,
              orderType: TransportType.pickup,
              storeLocation: _storeLocation,
              onRouteToStore: _openGoogleMapsToStore,
              sheetExtent: _sheetExtent,
              screenHeight: screenHeight,
              statusCardGap: statusCardGap,
              sheetInitialSize: sheetInitialSize,
            ),
            if (widget.orderStatus == OrderStatus.pickingUp)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  width: double.infinity,
                  color: Theme.of(context).scaffoldBackgroundColor,
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: 12.h,
                        horizontal: 16.w,
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => _showConfirmReceivedSheet(context),
                          borderRadius: BorderRadius.circular(12.r),
                          child: Center(
                            child: Padding(
                              padding: EdgeInsets.only(top: 12.h),
                              child: Text(
                                'ได้รับอาหารแล้วใช่ไหม?',
                                style: AppText.bodyMedium(context).copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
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
    );
  }

  Future<void> _showConfirmReceivedSheet(BuildContext context) async {
    final confirmed = await ConfirmationBottomSheet.show(
      context: context,
      title: 'ยืนยันรับอาหาร',
      description: 'หากรับอาหารแล้ว กรุณายืนยันเพื่อจบคำสั่งซื้อ',
      confirmText: 'ยืนยัน',
      cancelText: 'ย้อนกลับ',
      isDestructive: false,
      buttonsInRow: true,
    );
    if (!mounted || confirmed != true) return;
    final orderIdInt = int.tryParse(widget.orderId);
    if (orderIdInt == null || orderIdInt <= 0) return;
    final result = await UpdateOrderStatusUseCase(di.sl<OrderRepository>())(
      orderId: orderIdInt,
      status: OrderStatus.completed,
    );
    if (!mounted) return;
    result.when(
      success: (_) {
        // TrackOrderPage ref.listen will redirect to review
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
