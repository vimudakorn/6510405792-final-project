import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/utils/currency_utils.dart';
import 'package:mobile_app/core/utils/media_url_resolver.dart';
import 'package:mobile_app/features/menu/domain/entities/menu.dart';

class MenuItemWidget extends StatelessWidget {
  final Menu menu;
  final bool isDark;

  const MenuItemWidget({
    super.key,
    required this.menu,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final menuImageUrl = resolveMediaUrl(menu.menuImagePath);
    return InkWell(
      onTap: () {
        context.push('/menu/edit/${menu.menuId}');
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 1.h),
        padding: EdgeInsets.all(6.w),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(
            color: isDark ? AppColors.borderDark : AppColors.borderLight,
            width: 1,
          ),
        ),
        child: Stack(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Menu Image
                if (menuImageUrl != null) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8.r),
                    child: Image.network(
                      menuImageUrl,
                      width: 70.w,
                      height: 70.w,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 70.w,
                          height: 70.w,
                          decoration: BoxDecoration(
                            color: AppColors.secondaryTextLight.withOpacity(
                              0.1,
                            ),
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Icon(
                            Icons.restaurant,
                            size: 24.sp,
                            color: AppColors.secondaryTextLight,
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(width: 12.w),
                ],
                // Menu Info
                Expanded(
                  child: SizedBox(
                    height: 70.w,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          menu.menuName,
                          style: AppText.bodyMedium(
                            context,
                          ).copyWith(fontWeight: FontWeight.w600),
                        ),
                        Row(
                          children: [
                            if (menu.menuDiscount > 0) ...[
                              Text(
                                formatCurrency(menu.menuSalePrice, decimalDigits: 0),
                                style: AppText.bodyMedium(context).copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                formatCurrency(menu.menuPrice, decimalDigits: 0),
                                style: AppText.bodySmall(context).copyWith(
                                  color: AppColors.secondaryTextLight,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                            ] else ...[
                              Text(
                                formatCurrency(menu.menuPrice, decimalDigits: 0),
                                style: AppText.bodyMedium(
                                  context,
                                ).copyWith(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            // Sale status badge at bottom right
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: menu.isSale
                      ? AppColors.success
                      : AppColors.secondaryTextLight,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(4.r),
                    bottomRight: Radius.circular(8.r),
                  ),
                ),
                child: Text(
                  menu.isSale ? 'ลงขาย' : 'ไม่ลงขาย',
                  style: AppText.bodySmall(context).copyWith(
                    color: Colors.white,
                    fontSize: 10.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

