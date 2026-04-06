import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_app/core/providers/browse_transport_type_provider.dart';
import 'package:mobile_app/core/routes/store_navigation_utils.dart';
import 'package:mobile_app/core/theme/app_shimmer.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/utils/currency_utils.dart';
import 'package:mobile_app/core/utils/media_url_resolver.dart';
import 'package:mobile_app/features/favorite_store/presentation/controllers/favorite_store_ids_controller.dart';
import 'package:mobile_app/features/store/domain/entities/store.dart';
import 'package:mobile_app/features/store/utils/delivery_time_utils.dart';

class StoreCardWidget extends ConsumerWidget {
  final Store? store; // nullable - when null shows skeleton
  final bool showFavoriteToggle;
  final VoidCallback? onAfterFavoriteToggle;
  final VoidCallback? onAfterStoreTapReturn;

  const StoreCardWidget({
    super.key,
    this.store, // optional parameter
    this.showFavoriteToggle = false,
    this.onAfterFavoriteToggle,
    this.onAfterStoreTapReturn,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSkeleton = store == null;

    return Container(
      margin: EdgeInsets.only(top: 4.h),
      decoration: const BoxDecoration(color: Colors.transparent),
      child: isSkeleton ? _buildSkeleton(context) : _buildContent(context, ref),
    );
  }

  Widget _buildSkeleton(BuildContext context) {
    final shimmerColors = AppShimmer.colors(context);
    return Padding(
      padding: EdgeInsets.all(12.w),
      child: AppShimmer.pattern(
        context: context,
        pattern: ShimmerAnimationPattern.shimmerLtr,
        child: Row(
          children: [
            // Image skeleton
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: shimmerColors.skeleton,
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
            SizedBox(width: 12.w),
            // Content skeleton
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Store name skeleton
                  Container(
                    width: double.infinity,
                    height: 18.h,
                    decoration: BoxDecoration(
                      color: shimmerColors.skeleton,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                  SizedBox(height: 10.h),
                  // Rating skeleton row
                  Row(
                    children: [
                      Container(
                        width: 16.w,
                        height: 16.h,
                        decoration: BoxDecoration(
                          color: shimmerColors.skeleton,
                          borderRadius: BorderRadius.circular(2.r),
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Container(
                        width: 40.w,
                        height: 14.h,
                        decoration: BoxDecoration(
                          color: shimmerColors.skeleton,
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Container(
                        width: 50.w,
                        height: 14.h,
                        decoration: BoxDecoration(
                          color: shimmerColors.skeleton,
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, WidgetRef ref) {
    final orderType = ref.watch(browseTransportTypeNotifierProvider);
    final favAsync = ref.watch(favoriteStoreIdsControllerProvider);
    final favState = favAsync.valueOrNull;
    final sid = store!.storeId;
    final isFavorite = favState?.ids.contains(sid) ?? false;
    final isPending = favState?.pendingStoreIds.contains(sid) ?? false;

    return Material(
      color: Colors.transparent,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: InkWell(
              onTap: () async {
                await context.push(storeMenuListLocation(store!.storeId, orderType));
                onAfterStoreTapReturn?.call();
              },
              child: Padding(
                padding: EdgeInsets.all(12.w),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StoreImageWidget(imagePath: store!.storeImage),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            store!.storeName,
                            style: AppText.h6(context).copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppText.primaryTextColor(context),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 4.h),
                          Row(
                            children: [
                              Icon(Icons.star, color: Colors.amber, size: 16.sp),
                              SizedBox(width: 4.w),
                              Text(
                                store!.rating.toStringAsFixed(1),
                                style: AppText.bodySmall(context).copyWith(
                                  color: AppText.primaryTextColor(context),
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (store!.reviewsCount > 0) ...[
                                SizedBox(width: 4.w),
                                Text(
                                  '(${store!.reviewsCount})',
                                  style: AppText.bodySmall(context).copyWith(
                                    color: AppText.secondaryTextColorDarker(
                                      context,
                                    ),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                              if (store!.storeCategories.isNotEmpty) ...[
                                SizedBox(width: 6.w),
                                Text(
                                  '|',
                                  style: AppText.bodySmall(context).copyWith(
                                    color: AppText.secondaryTextColorDarker(
                                      context,
                                    ),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                SizedBox(width: 6.w),
                                Expanded(
                                  child: ConstrainedBox(
                                    constraints:
                                        const BoxConstraints(minWidth: 0),
                                    child: Text(
                                      store!.storeCategories
                                          .map((c) => c.storeCategoryName)
                                          .join('/'),
                                      style: AppText.bodySmall(context)
                                          .copyWith(
                                        color: AppText.secondaryTextColorDarker(
                                          context,
                                        ),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          if (store!.deliveryPriceInThb != null ||
                              store!.distanceInKm != null) ...[
                            SizedBox(height: 4.h),
                            _buildPriceAndDistanceRow(context),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (showFavoriteToggle)
            Padding(
              padding: EdgeInsets.only(top: 4.h, right: 4.w),
              child: IconButton(
                padding: EdgeInsets.zero,
                constraints: BoxConstraints(
                  minWidth: 40.w,
                  minHeight: 40.w,
                ),
                onPressed: isPending
                    ? null
                    : () async {
                        await ref
                            .read(favoriteStoreIdsControllerProvider.notifier)
                            .toggleFavorite(sid);
                        onAfterFavoriteToggle?.call();
                      },
                icon: isPending
                    ? SizedBox(
                        width: 22.sp,
                        height: 22.sp,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppText.primaryTextColor(context),
                        ),
                      )
                    : Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                        size: 22.sp,
                        color: isFavorite
                            ? Colors.red
                            : AppText.primaryTextColor(context),
                      ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPriceAndDistanceRow(BuildContext context) {
    final price = store!.deliveryPriceInThb;
    final distanceKm = store!.distanceInKm;
    final parts = <String>[];
    if (price != null) parts.add(formatCurrency(price, decimalDigits: 0));
    if (distanceKm != null) {
      final estMin = DeliveryTimeUtils.estimatedDeliveryMinutes(distanceKm);
      if (estMin != null) {
        parts.add('${distanceKm.toStringAsFixed(1)} km ($estMin นาที)');
      }
    }
    if (parts.isEmpty) return const SizedBox.shrink();
    return Text(
      parts.join(' | '),
      style: AppText.bodySmall(
        context,
      ).copyWith(color: AppText.secondaryTextColorDarker(context)),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

/// Widget for displaying store image.
class StoreImageWidget extends StatelessWidget {
  final String? imagePath;
  static const double imageSize = 80.0;

  const StoreImageWidget({super.key, this.imagePath});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final placeholderColor = isDark ? Colors.grey[800] : Colors.grey[200];
    final iconColor = isDark ? Colors.grey[600] : Colors.grey[400];

    final resolvedUrl = resolveMediaUrl(imagePath);
    if (resolvedUrl == null || resolvedUrl.isEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8.r),
        child: Container(
          width: imageSize,
          height: imageSize,
          decoration: BoxDecoration(color: placeholderColor),
          child: Icon(Icons.store, color: iconColor, size: 32.sp),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(8.r),
      child: Container(
        width: imageSize,
        height: imageSize,
        decoration: BoxDecoration(color: placeholderColor),
        child: Image.network(
          resolvedUrl,
          fit: BoxFit.cover,
          width: imageSize,
          height: imageSize,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: placeholderColor,
              child: Icon(
                Icons.broken_image,
                color: iconColor,
                size: 32.sp,
              ),
            );
          },
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Container(
              color: placeholderColor,
              child: Center(
                child: CircularProgressIndicator(
                  value: loadingProgress.expectedTotalBytes != null
                      ? loadingProgress.cumulativeBytesLoaded /
                            loadingProgress.expectedTotalBytes!
                      : null,
                  strokeWidth: 2,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
