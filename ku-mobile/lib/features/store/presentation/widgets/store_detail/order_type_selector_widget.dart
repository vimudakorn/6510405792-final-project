import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/widget/cupertino_picker_modal.dart';
import 'package:mobile_app/core/widget/top_snackbar.dart';
import 'package:mobile_app/core/extensions/string_extensions.dart';
import 'package:mobile_app/features/store/data/datasources/store_datasource.dart';
import 'package:mobile_app/features/store/domain/entities/open_time.dart';
import 'package:mobile_app/features/store/domain/entities/store.dart';
import 'package:mobile_app/core/types/store_type.dart';
import 'package:mobile_app/features/store/presentation/controllers/user_store_controller.dart';
import 'package:mobile_app/features/store/presentation/widgets/store_detail/open_times_info_widget.dart';

class OrderTypeSelectorWidget extends ConsumerStatefulWidget {
  final Store store;
  final bool isDark;

  const OrderTypeSelectorWidget({
    super.key,
    required this.store,
    required this.isDark,
  });

  @override
  ConsumerState<OrderTypeSelectorWidget> createState() =>
      _OrderTypeSelectorWidgetState();
}

class _OrderTypeSelectorWidgetState
    extends ConsumerState<OrderTypeSelectorWidget> {
  bool _isOpenTimesExpanded = false;
  bool _isUpdatingStoreType = false;

  Future<String?> _loadPhoneNumberFromApi() async {
    try {
      final response = await sl<StoreDatasource>().getOwnStore();
      return response.data?.phoneNumber;
    } catch (_) {
      return null;
    }
  }

  Future<void> _onConfirmStoreType(
    BuildContext modalContext,
    StoreType? selectedStoreType,
  ) async {
    if (_isUpdatingStoreType || selectedStoreType == null) return;

    if (selectedStoreType == widget.store.storeType) {
      Navigator.pop(modalContext);
      return;
    }

    final latitude = double.tryParse(widget.store.storeLatitude);
    final longitude = double.tryParse(widget.store.storeLongitude);
    if (latitude == null || longitude == null) {
      Navigator.pop(modalContext);
      if (mounted) {
        TopSnackBar.showError(
          context,
          'ไม่สามารถอัปเดตร้านค้าได้: พิกัดไม่ถูกต้อง',
        );
      }
      return;
    }

    setState(() {
      _isUpdatingStoreType = true;
    });

    Navigator.pop(modalContext);

    try {
      final phoneNumber = await _loadPhoneNumberFromApi();
      if (phoneNumber == null || phoneNumber.trim().isEmpty) {
        if (mounted) {
          TopSnackBar.showError(
            context,
            'ไม่สามารถดึงเบอร์โทรร้านค้าได้ กรุณาแก้ไขข้อมูลร้านก่อน',
          );
        }
        return;
      }

      final result = await ref
          .read(userStoreControllerProvider.notifier)
          .updateOwnStore(
            name: widget.store.storeName,
            phoneNumber: phoneNumber.trim(),
            address: widget.store.storeAddress,
            latitude: latitude,
            longitude: longitude,
            storeType: selectedStoreType,
            storeStatus: widget.store.storeStatus,
            storeCategoryIds: widget.store.storeCategories
                .map((category) => category.storeCategoryId)
                .toList(),
            openTimes: widget.store.openTimes,
          );

      final hasError = result.when(
        success: (_) => false,
        error: (failure) {
          if (mounted) {
            TopSnackBar.showError(context, failure.userMessage);
          }
          return true;
        },
      );
      if (hasError) return;

      await ref.read(userStoreControllerProvider.notifier).getOwnStore();

      if (mounted) {
        TopSnackBar.showSuccess(context, 'อัปเดตประเภทการให้บริการสำเร็จ');
      }
    } catch (e) {
      if (mounted) {
        TopSnackBar.showError(context, 'เกิดข้อผิดพลาด: ${e.toString()}');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUpdatingStoreType = false;
        });
      }
    }
  }

  void _showStoreTypeDialog() {
    final storeTypeOptions = StoreType.values
        .map((type) => type.displayLabel)
        .toList();
    final currentIndex = StoreType.values.indexOf(widget.store.storeType);
    StoreType? selectedStoreType = widget.store.storeType;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      useRootNavigator: true,
      useSafeArea: true,
      isDismissible: true,
      builder: (context) => CupertinoPickerModal(
        title: 'เลือกประเภทการให้บริการ',
        options: storeTypeOptions,
        selectedIndex: currentIndex >= 0 ? currentIndex : 0,
        onSelectedItemChanged: (index) {
          selectedStoreType = StoreType.values[index];
        },
        onConfirm: () {
          _onConfirmStoreType(context, selectedStoreType);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Get today's open time for display
    final todayWeekday = DateTime.now().weekday;
    final todayOpenTime = widget.store.openTimes.firstWhere(
      (ot) => ot.dayOfWeek == todayWeekday,
      orElse: () => OpenTime(dayOfWeek: todayWeekday),
    );

    String timeStr;
    if (todayOpenTime.openTime != null && todayOpenTime.closeTime != null) {
      final openTimeStr = todayOpenTime.openTime!.toTimeString();
      final closeTimeStr = todayOpenTime.closeTime!.toTimeString();
      timeStr = '$openTimeStr - $closeTimeStr';
    } else {
      timeStr = 'ปิดทำการ';
    }

    final storeTypeLabel = widget.store.storeType.displayLabel;

    return Container(
      decoration: BoxDecoration(color: Colors.transparent),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          childrenPadding: EdgeInsets.only(bottom: 8.h),
          shape: const Border(),
          collapsedShape: const Border(),
          title: Row(
            children: [
              Text(
                '$storeTypeLabel ($timeStr)',
                style: AppText.bodyMedium(context),
              ),
              SizedBox(width: 8.w),
              InkWell(
                onTap: _showStoreTypeDialog,
                child: Icon(
                  Icons.swap_horiz,
                  size: 18.sp,
                  color: AppColors.secondaryTextLight,
                ),
              ),
            ],
          ),
          trailing: _isOpenTimesExpanded
              ? Icon(
                  Icons.keyboard_arrow_up,
                  color: AppColors.secondaryTextLight,
                )
              : Icon(
                  Icons.keyboard_arrow_down,
                  color: AppColors.secondaryTextLight,
                ),
          onExpansionChanged: (expanded) {
            setState(() {
              _isOpenTimesExpanded = expanded;
            });
          },
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Open times display
                  if (widget.store.openTimes.isNotEmpty) ...[
                    OpenTimesInfoWidget(openTimes: widget.store.openTimes),
                    SizedBox(height: 12.h),
                  ],
                  // Edit button
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        context.push('/store/edit/open-times');
                      },
                      icon: Icon(Icons.edit, size: 18.sp),
                      label: Text('แก้ไขเวลาทำการ'),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 8.h),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
