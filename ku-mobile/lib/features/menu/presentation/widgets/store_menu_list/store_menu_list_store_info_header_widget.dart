import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/utils/currency_utils.dart';
import 'package:mobile_app/features/favorite_store/presentation/controllers/favorite_store_ids_controller.dart';
import 'package:mobile_app/features/store/domain/entities/store.dart';
import 'package:mobile_app/features/store/utils/delivery_time_utils.dart';

/// Header: row 1 = store name + chevron, heart on right | row 2 = rating(reviews) delivery price distance(delivery time mins)
class StoreMenuListStoreInfoHeaderWidget extends ConsumerWidget {
  final String storeName;
  final Store? store;
  final int? storeId;

  const StoreMenuListStoreInfoHeaderWidget({
    super.key,
    required this.storeName,
    this.store,
    this.storeId,
  });

  int? get _effectiveStoreId => storeId ?? store?.storeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final primary = AppText.primaryTextColor(context);
    final sid = _effectiveStoreId;
    final favAsync = ref.watch(favoriteStoreIdsControllerProvider);
    final favState = favAsync.valueOrNull;
    final isFavorite = sid != null && (favState?.ids.contains(sid) ?? false);
    final isPending =
        sid != null && (favState?.pendingStoreIds.contains(sid) ?? false);

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 0.h, 16.w, 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: InkWell(
                  onTap: store != null
                      ? () => context.push('/store/overview', extra: store)
                      : null,
                  borderRadius: BorderRadius.circular(8.r),
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 4.h),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          fit: FlexFit.loose,
                          child: Text(
                            storeName,
                            style: AppText.h5(
                              context,
                            ).copyWith(
                                fontWeight: FontWeight.w700, color: primary),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.only(top: 4.h, left: 4.w),
                          child: Icon(
                            Icons.chevron_right,
                            size: 16.sp,
                            color: primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (sid != null)
                Padding(
                  padding: EdgeInsets.only(top: 2.h),
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    constraints: BoxConstraints(
                      minWidth: 36.w,
                      minHeight: 36.w,
                    ),
                    onPressed: isPending
                        ? null
                        : () {
                            ref
                                .read(favoriteStoreIdsControllerProvider.notifier)
                                .toggleFavorite(sid);
                          },
                    icon: isPending
                        ? SizedBox(
                            width: 20.sp,
                            height: 20.sp,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: primary,
                            ),
                          )
                        : Icon(
                            isFavorite ? Icons.favorite : Icons.favorite_border,
                            size: 20.sp,
                            color: isFavorite ? Colors.red : primary,
                          ),
                  ),
                ),
            ],
          ),
          if (store != null) ...[
            SizedBox(height: 6.h),
            Row(
              children: [
                Icon(Icons.star, color: Colors.amber, size: 14.sp),
                SizedBox(width: 2.w),
                Text(
                  store!.rating.toStringAsFixed(1),
                  style: AppText.bodySmall(
                    context,
                  ).copyWith(fontWeight: FontWeight.w600, color: primary),
                ),
                if (store!.reviewsCount > 0) ...[
                  Text(
                    ' (${store!.reviewsCount})',
                    style: AppText.bodySmall(context).copyWith(color: primary),
                  ),
                ],
                SizedBox(width: 8.w),
                if (store!.deliveryPriceInThb != null) ...[
                  Text(
                    formatCurrency(
                      store!.deliveryPriceInThb!,
                      decimalDigits: 0,
                    ),
                    style: AppText.bodySmall(context).copyWith(color: primary),
                  ),
                  SizedBox(width: 8.w),
                ],
                if (store!.distanceInKm != null) ...[
                  Text(
                    _formatDistanceAndTime(store!.distanceInKm!),
                    style: AppText.bodySmall(context).copyWith(color: primary),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }

  String _formatDistanceAndTime(double distanceInKm) {
    final estMin = DeliveryTimeUtils.estimatedDeliveryMinutes(distanceInKm);
    if (estMin != null) {
      return '${distanceInKm.toStringAsFixed(1)} km ($estMin นาที)';
    }
    return '${distanceInKm.toStringAsFixed(1)} km';
  }
}
