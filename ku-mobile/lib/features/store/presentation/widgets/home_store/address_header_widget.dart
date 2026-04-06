import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_app/core/providers/address_provider.dart';
import 'package:mobile_app/core/providers/location_permission_provider.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';

class AddressHeaderWidget extends ConsumerStatefulWidget {
  final VoidCallback? onTap;
  final VoidCallback? onFavoriteTap;

  const AddressHeaderWidget({super.key, this.onTap, this.onFavoriteTap});

  @override
  ConsumerState<AddressHeaderWidget> createState() =>
      _AddressHeaderWidgetState();
}

class _AddressHeaderWidgetState extends ConsumerState<AddressHeaderWidget> {
  @override
  Widget build(BuildContext context) {
    final permissionStateAsync = ref.watch(locationPermissionStateProvider);

    return Padding(
      padding: EdgeInsets.only(left: 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: GestureDetector(
              onTap: widget.onTap ?? () => context.push('/address'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "ที่อยู่",
                    style: AppText.h6Default.copyWith(
                      color: AppColors.primaryTextDark,
                      fontSize: 12.sp,
                    ),
                  ),
                  Row(
                    children: [
                      Flexible(
                        child: permissionStateAsync.when(
                          data: (state) {
                            if (state == LocationPermissionState.loading ||
                                state == LocationPermissionState.waiting) {
                              return Text(
                                'รออนุญาตตำแหน่ง...',
                                style: AppText.h6Default.copyWith(
                                  color: AppColors.primaryTextDark,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14.sp,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              );
                            }

                            if (state != LocationPermissionState.granted) {
                              return Text(
                                'เปิดสิทธิ์ตำแหน่งเพื่อแสดงที่อยู่',
                                style: AppText.h6Default.copyWith(
                                  color: AppColors.primaryTextDark,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14.sp,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              );
                            }

                            final currentAddressAsync =
                                ref.watch(currentAddressProvider);
                            return currentAddressAsync.when(
                              data: (address) => Text(
                                address,
                                style: AppText.h6Default.copyWith(
                                  color: AppColors.primaryTextDark,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14.sp,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              loading: () => SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    AppColors.primaryTextDark,
                                  ),
                                ),
                              ),
                              error: (error, stack) {
                                debugPrint(
                                  'Error in currentAddressProvider: $error',
                                );
                                return Text(
                                  'ไม่สามารถโหลดที่อยู่ได้',
                                  style: AppText.h6Default.copyWith(
                                    color: AppColors.primaryTextDark,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14.sp,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                );
                              },
                            );
                          },
                          loading: () => Text(
                            'รออนุญาตตำแหน่ง...',
                            style: AppText.h6Default.copyWith(
                              color: AppColors.primaryTextDark,
                              fontWeight: FontWeight.bold,
                              fontSize: 14.sp,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          error: (_, __) => Text(
                            'รออนุญาตตำแหน่ง...',
                            style: AppText.h6Default.copyWith(
                              color: AppColors.primaryTextDark,
                              fontWeight: FontWeight.bold,
                              fontSize: 14.sp,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.arrow_drop_down_rounded,
                        color: AppColors.primaryTextDark,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            onPressed: widget.onFavoriteTap ?? () => debugPrint("Fav"),
            icon: const Icon(Icons.favorite_border),
            color: AppColors.primaryTextDark,
          ),
        ],
      ),
    );
  }
}
