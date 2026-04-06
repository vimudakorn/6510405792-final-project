import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/utils/customer_behavior_score_utils.dart';
import 'package:mobile_app/core/theme/app_shimmer.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/types/transport_type.dart';
import 'package:mobile_app/core/utils/currency_utils.dart';
import 'package:mobile_app/core/utils/media_url_resolver.dart';
import 'package:mobile_app/features/menu/domain/entities/menu.dart';

class MenuCardWidget extends StatelessWidget {
  final Menu? menu; // nullable - when null shows skeleton
  /// Store ID for this menu list; when set, cart quantity for this menu is shown.
  final int? storeId;

  /// Order type (delivery/pickup) for navigation to menu detail; when null (e.g. skeleton) default is used.
  final TransportType? orderType;

  /// Precomputed quantity for this menu item in cart.
  final int cartQty;

  /// When false, the + control shows disabled styling and explains via SnackBar.
  final bool canAddToCart;

  const MenuCardWidget({
    super.key,
    this.menu,
    this.storeId,
    this.orderType,
    this.cartQty = 0,
    this.canAddToCart = true,
  });

  @override
  Widget build(BuildContext context) {
    final isSkeleton = menu == null;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: const BoxDecoration(color: Colors.transparent),
      child: isSkeleton ? _buildSkeleton(context) : _buildContent(context),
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
              width: MenuImageWidget.imageSize,
              height: MenuImageWidget.imageSize,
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
                  // Rating skeleton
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

  Widget _buildContent(BuildContext context) {
    final showQuantity = storeId != null && cartQty > 0;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          context.push(
            '/menu/${menu!.menuId}',
            extra: <String, dynamic>{
              'storeId': (storeId ?? 0).toString(),
              'orderType': (orderType ?? TransportType.delivery).value,
            },
          );
        },
        borderRadius: BorderRadius.zero,
        child: Padding(
          padding: EdgeInsets.all(4.w),
          child: Row(
            // Avoid `stretch` inside a sliver where the parent can provide unbounded height.
            // Using `start` ensures a finite height so SliverList layout doesn't crash.
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Menu image
              Align(
                alignment: Alignment.topCenter,
                child: MenuImageWidget(imagePath: menu!.menuImagePath),
              ),
              SizedBox(width: 12.w),
              // Menu content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Menu name
                    Text(
                      menu!.menuName,
                      style: AppText.h6(context).copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppText.primaryTextColor(context),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 4.h),
                    // Description
                    if (menu!.menuDescription != null &&
                        menu!.menuDescription!.isNotEmpty)
                      Padding(
                        padding: EdgeInsets.only(right: 12.w),
                        child: Text(
                          menu!.menuDescription!,
                          style: AppText.bodyMedium(context).copyWith(
                            color: AppText.primaryTextColor(
                              context,
                            ).withValues(alpha: 0.5),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    SizedBox(height: 8.h),
                    // Price
                    Row(
                      children: [
                        if (menu!.isSale &&
                            menu!.menuSalePrice != menu!.menuPrice) ...[
                          Text(
                            formatCurrency(
                              menu!.menuSalePrice,
                              decimalDigits: 0,
                            ),
                            style: AppText.bodyMedium(context).copyWith(
                              color: AppColors.error,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            formatCurrency(menu!.menuPrice, decimalDigits: 0),
                            style: AppText.bodySmall(context).copyWith(
                              color: AppText.secondaryTextColor(context),
                              decoration: TextDecoration.lineThrough,
                              decorationColor: AppText.secondaryTextColor(
                                context,
                              ),
                            ),
                          ),
                        ] else
                          Text(
                            formatCurrency(menu!.menuPrice, decimalDigits: 0),
                            style: AppText.bodyMedium(context).copyWith(
                              color: AppText.primaryTextColor(context),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              // Add button or cart quantity badge
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (showQuantity)
                    Container(
                      width: 28.w,
                      height: 28.w,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.primary,
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        '$cartQty',
                        style: AppText.bodySmall(context).copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 13.sp,
                        ),
                      ),
                    )
                  else
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          if (!canAddToCart) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(kCustomerLowBehaviorScoreMessage),
                              ),
                            );
                            return;
                          }
                          context.push(
                            '/menu/${menu!.menuId}',
                            extra: <String, dynamic>{
                              'storeId': (storeId ?? 0).toString(),
                              'orderType':
                                  (orderType ?? TransportType.delivery).value,
                            },
                          );
                        },
                        borderRadius: BorderRadius.circular(16.r),
                        child: Container(
                          width: 28.w,
                          height: 28.w,
                          decoration: BoxDecoration(
                            color: canAddToCart
                                ? AppColors.primary
                                : Colors.grey[400],
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.add,
                            color: Colors.white,
                            size: 17.sp,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Widget for displaying menu image
class MenuImageWidget extends StatelessWidget {
  final String? imagePath;
  static const double imageSize = 110.0;

  const MenuImageWidget({super.key, this.imagePath});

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
          child: Icon(Icons.restaurant, color: iconColor, size: 32.sp),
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
              child: Icon(Icons.broken_image, color: iconColor, size: 32.sp),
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
