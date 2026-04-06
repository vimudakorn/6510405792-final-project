import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:latlong2/latlong.dart';
import 'package:mobile_app/core/extensions/string_extensions.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/features/order/presentation/widgets/order_detail/order_detail_store_action_badge_widget.dart';
import 'package:mobile_app/features/store/domain/entities/open_time.dart';
import 'package:mobile_app/features/store/domain/entities/store.dart';
import 'package:url_launcher/url_launcher.dart';

// NOTE: This file is generated from the previous in-page private implementation.

const List<String> _dayNames = [
  'จันทร์',
  'อังคาร',
  'พุธ',
  'พฤหัสบดี',
  'ศุกร์',
  'เสาร์',
  'อาทิตย์',
];

List<Widget> _buildOpenTimesRows(
  BuildContext context,
  List<OpenTime> openTimes,
) {
  final byDay = {for (final ot in openTimes) ot.dayOfWeek: ot};
  return [
    for (int day = 1; day <= 7; day++) ...[
      SizedBox(height: 4.h),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 14.r + 18.sp + 8.w),
          SizedBox(
            width: 92.w,
            child: Text(_dayNames[day - 1], style: AppText.bodyMedium(context)),
          ),
          Expanded(
            child: Text(
              _formatOpenTime(byDay[day]),
              style: AppText.bodyMedium(context).copyWith(
                color:
                    byDay[day] != null &&
                        byDay[day]!.openTime != null &&
                        byDay[day]!.closeTime != null
                    ? null
                    : AppColors.secondaryTextLight,
              ),
            ),
          ),
        ],
      ),
    ],
  ];
}

String _formatOpenTime(OpenTime? ot) {
  if (ot == null || ot.openTime == null || ot.closeTime == null) {
    return 'ปิดทำการ';
  }
  final openStr = ot.openTime!.toTimeString();
  final closeStr = ot.closeTime!.toTimeString();
  return '$openStr - $closeStr';
}

class StoreOverviewStoreInfoSectionWidget extends StatelessWidget {
  const StoreOverviewStoreInfoSectionWidget({super.key, required this.store});

  final Store store;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final mapHeight = screenWidth / 2.5;
    final lat = double.tryParse(store.storeLatitude);
    final lng = double.tryParse(store.storeLongitude);
    final hasLocation = lat != null && lng != null;

    final mapWidget = ClipRRect(
      borderRadius: BorderRadius.circular(8.r),
      child: SizedBox(
        width: double.infinity,
        height: mapHeight,
        child: IgnorePointer(
          child: hasLocation
              ? _StoreOverviewMap(
                  center: LatLng(lat, lng),
                  storeName: store.storeName,
                )
              : ColoredBox(
                  color: Colors.grey.shade200,
                  child: Center(
                    child: Icon(
                      Icons.location_off,
                      size: 40.sp,
                      color: Colors.grey,
                    ),
                  ),
                ),
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: hasLocation
              ? () async {
                  final googleMapsUrl = Uri.parse(
                    'https://www.google.com/maps/search/?api=1&query=$lat,$lng',
                  );
                  final geoUrl = Uri.parse('geo:$lat,$lng');
                  try {
                    final launched = await launchUrl(
                      googleMapsUrl,
                      mode: LaunchMode.externalApplication,
                    );
                    if (!launched) throw Exception('Launch returned false');
                  } catch (_) {
                    try {
                      final launched = await launchUrl(
                        geoUrl,
                        mode: LaunchMode.externalApplication,
                      );
                      if (!launched) throw Exception('Launch returned false');
                    } catch (__) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('ไม่สามารถเปิดแผนที่ได้'),
                          ),
                        );
                      }
                    }
                  }
                }
              : null,
          child: mapWidget,
        ),
        SizedBox(height: 16.h),
        Text(
          store.storeName,
          style: AppText.h5(context).copyWith(fontWeight: FontWeight.w600),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        SizedBox(height: 12.h),
        OrderDetailStoreActionBadgeWidget(
          icon: Iconsax.call,
          label: 'โทรหาร้านค้า',
        ),
        SizedBox(height: 12.h),
        Divider(height: 1, thickness: 1, color: Colors.grey[300]),
        SizedBox(height: 12.h),
        Row(
          children: [
            Container(
              padding: EdgeInsets.all(7.r),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Iconsax.location_copy,
                color: AppColors.primary,
                size: 18.sp,
              ),
            ),
            SizedBox(width: 8.w),
            Text(
              'ข้อมูลที่อยู่ร้าน',
              style: AppText.bodyMedium(context).copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 16.sp,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
        Row(
          children: [
            SizedBox(width: 14.r + 18.sp + 8.w),
            Expanded(
              child: Text(
                store.storeAddress,
                style: AppText.bodyMedium(context),
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Container(
              padding: EdgeInsets.all(7.r),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Iconsax.clock_copy,
                color: AppColors.primary,
                size: 18.sp,
              ),
            ),
            SizedBox(width: 8.w),
            Text(
              'เวลาทำการ',
              style: AppText.bodyMedium(context).copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 16.sp,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
        ..._buildOpenTimesRows(context, store.openTimes),
        SizedBox(height: 12.h),
      ],
    );
  }
}

class _StoreOverviewMap extends StatelessWidget {
  const _StoreOverviewMap({required this.center, required this.storeName});

  final LatLng center;
  final String storeName;

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      options: MapOptions(
        initialCenter: center,
        initialZoom: 15.0,
        minZoom: 5.0,
        maxZoom: 18.0,
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.none,
        ),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.mobile_app',
        ),
        MarkerLayer(
          markers: [
            Marker(
              point: center,
              width: 44,
              height: 44,
              alignment: Alignment.center,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.location_on,
                  color: AppColors.primary,
                  size: 28.sp,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
