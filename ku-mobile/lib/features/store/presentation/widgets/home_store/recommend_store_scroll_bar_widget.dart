import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_app/core/providers/browse_transport_type_provider.dart';
import 'package:mobile_app/core/routes/store_navigation_utils.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/utils/currency_utils.dart';
import 'package:mobile_app/core/utils/media_url_resolver.dart';
import 'package:mobile_app/features/store/domain/entities/store.dart';
import 'package:mobile_app/features/store/presentation/providers/recommendations_store_provider.dart';
import 'package:mobile_app/features/store/utils/delivery_time_utils.dart';

class RecommendStoreScrollBarWidget extends ConsumerWidget {
  const RecommendStoreScrollBarWidget({
    super.key,
    required this.latitude,
    required this.longitude,
  });

  final double latitude;
  final double longitude;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const double horizontalPadding = 16.0;
    final recommendationsAsync = ref.watch(
      recommendationsStoreProvider((latitude, longitude)),
    );

    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: horizontalPadding, bottom: 8.0),
          child: Text(
            'ร้านแนะนำ',
            style: AppText.h4Default.copyWith(
              color: AppColors.primaryTextDark,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        SizedBox(
          height: _imageHeight + 48.h,
          child: recommendationsAsync.when(
            data: (stores) {
              if (stores.isEmpty) {
                return const SizedBox.shrink();
              }
              return ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                ),
                scrollDirection: Axis.horizontal,
                itemCount: stores.length,
                itemBuilder: (context, index) {
                  return _buildStoreCard(context, ref, stores[index]);
                },
              );
            },
            loading: () => ListView.separated(
              padding: const EdgeInsets.symmetric(
                horizontal: horizontalPadding,
              ),
              scrollDirection: Axis.horizontal,
              itemCount: 5,
              separatorBuilder: (_, __) => SizedBox(width: 12.w),
              itemBuilder: (context, index) => _buildStoreCardShimmer(context),
            ),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }

  static double get _cardWidth => 150.w;
  static double get _imageHeight => 115.w;

  Widget _buildStoreCardShimmer(BuildContext context) {
    final width = _cardWidth;
    final backgroundColor = Theme.of(context).scaffoldBackgroundColor;
    return Container(
      width: width,
      margin: EdgeInsets.only(right: 4.w),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        color: backgroundColor,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: width,
              height: _imageHeight,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(10),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 12.h,
                    width: 100.w,
                    color: Colors.grey[300],
                  ),
                  SizedBox(height: 4.h),
                  Container(height: 10.h, width: 80.w, color: Colors.grey[200]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStoreCard(BuildContext context, WidgetRef ref, Store store) {
    final imageUrl = resolveMediaUrl(store.storeImage);
    final width = _cardWidth;
    final minutes = DeliveryTimeUtils.estimatedDeliveryMinutes(
      store.distanceInKm,
      maxMinutes: 99,
    );
    final deliveryText = store.deliveryPriceInThb != null
        ? formatCurrency(store.deliveryPriceInThb!, decimalDigits: 0)
        : '—';
    final timeText = minutes != null ? '$minutes นาที' : '— นาที';
    final backgroundColor = Theme.of(context).scaffoldBackgroundColor;
    return Container(
      width: width,
      margin: EdgeInsets.only(right: 4.w),
      child: Card(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        elevation: 2,
        shadowColor: Colors.black.withOpacity(0.55),
        color: backgroundColor,
        child: InkWell(
          onTap: () {
            final orderType = ref.read(browseTransportTypeNotifierProvider);
            context.push(storeMenuListLocation(store.storeId, orderType));
          },
          borderRadius: BorderRadius.circular(10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: width,
                height: _imageHeight,
                child: imageUrl != null
                    ? Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        alignment: Alignment.center,
                        errorBuilder: (context, error, stackTrace) =>
                            const Center(
                              child: Icon(Icons.store, color: Colors.grey),
                            ),
                      )
                    : Container(
                        color: Colors.grey[200],
                        child: const Center(
                          child: Icon(Icons.store, color: Colors.grey),
                        ),
                      ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      store.storeName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.h6Default.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 13.sp,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Row(
                      children: [
                        Text(
                          deliveryText,
                          style: AppText.caption(
                            context,
                          ).copyWith(color: AppText.primaryTextColor(context)),
                        ),
                        Text(
                          ' | ',
                          style: AppText.caption(
                            context,
                          ).copyWith(color: Colors.grey),
                        ),
                        Text(
                          timeText,
                          style: AppText.caption(
                            context,
                          ).copyWith(color: AppText.primaryTextColor(context)),
                        ),
                        Text(
                          ' | ',
                          style: AppText.caption(
                            context,
                          ).copyWith(color: Colors.grey),
                        ),
                        Icon(Icons.star, color: Colors.amber[700], size: 12.sp),
                        SizedBox(width: 2.w),
                        Text(
                          store.rating.toStringAsFixed(1),
                          style: AppText.caption(
                            context,
                          ).copyWith(color: AppText.primaryTextColor(context)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
