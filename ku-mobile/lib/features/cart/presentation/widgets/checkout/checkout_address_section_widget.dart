import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/features/cart/domain/entities/cart.dart';

class CheckoutAddressSectionWidget extends StatelessWidget {
  final Cart cart;
  final VoidCallback? onEditAddress;
  final VoidCallback? onAddressTap;
  final VoidCallback? onEditDeliveryNote;

  const CheckoutAddressSectionWidget({
    super.key,
    required this.cart,
    this.onEditAddress,
    this.onAddressTap,
    this.onEditDeliveryNote,
  });

  @override
  Widget build(BuildContext context) {
    // Always use cart from API as source of truth
    final contactName = cart.snapshotContactName;
    final contactPhone = cart.snapshotContactPhoneNumber;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'ที่อยู่จัดส่ง',
              style: AppText.h6(
                context,
              ).copyWith(fontWeight: FontWeight.bold, fontSize: 16.sp),
            ),
            TextButton(
              onPressed: onEditAddress,
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
              ),
              child: Text(
                'แก้ไข',
                style: AppText.bodyMedium(context).copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        InkWell(
          onTap: onAddressTap,
          borderRadius: BorderRadius.circular(8.r),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                Iconsax.location_copy,
                size: 22.sp,
                color: AppText.primaryTextColor(context),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      cart.snapshotAddressName,
                      style: AppText.bodyMedium(
                        context,
                      ).copyWith(fontWeight: FontWeight.w900, fontSize: 13.sp),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '$contactName · $contactPhone',
                      style: AppText.bodyMedium(context).copyWith(
                        fontWeight: FontWeight.normal,
                        fontSize: 13.sp,
                        color: AppText.primaryTextColor(
                          context,
                        ).withValues(alpha: 0.7),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: AppText.primaryTextColor(context)),
            ],
          ),
        ),
        SizedBox(height: 12.h),
        Divider(
          height: 1,
          thickness: 1,
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.borderDark
              : AppColors.borderLight,
        ),
        SizedBox(height: 12.h),
        InkWell(
          onTap: onEditDeliveryNote,
          borderRadius: BorderRadius.circular(8.r),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                Iconsax.note_1_copy,
                size: 22.sp,
                color: AppText.primaryTextColor(context),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'รูปแบบจัดส่ง',
                      style: AppText.bodyMedium(
                        context,
                      ).copyWith(fontWeight: FontWeight.bold, fontSize: 13.sp),
                    ),
                    Text(
                      cart.snapshotNote != null &&
                              cart.snapshotNote!.isNotEmpty
                          ? cart.snapshotNote!
                          : 'ระบุโน้ตถึงไรเดอร์',
                      style: AppText.bodyMedium(context).copyWith(
                        fontSize: 13.sp,
                        fontWeight:
                            cart.snapshotNote != null &&
                                cart.snapshotNote!.isNotEmpty
                                ? FontWeight.normal
                                : FontWeight.bold,
                        color:
                            cart.snapshotNote != null &&
                                cart.snapshotNote!.isNotEmpty
                                ? AppText.primaryTextColor(context)
                                : AppColors.primary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: AppText.primaryTextColor(context)),
            ],
          ),
        ),
        SizedBox(height: 12.h),
        Divider(
          height: 1,
          thickness: 1,
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.borderDark
              : AppColors.borderLight,
        ),
      ],
    );
  }
}

