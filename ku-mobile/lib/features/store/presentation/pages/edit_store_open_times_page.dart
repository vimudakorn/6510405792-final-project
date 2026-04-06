import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_app/core/error/failures.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/widget/top_snackbar.dart';
import '../../data/datasources/store_datasource.dart';
import '../../domain/entities/open_time.dart';
import '../controllers/user_store_controller.dart';
import '../widgets/register_store/store_open_times_widget.dart';

class EditStoreOpenTimesPage extends ConsumerStatefulWidget {
  const EditStoreOpenTimesPage({super.key});

  @override
  ConsumerState<EditStoreOpenTimesPage> createState() =>
      _EditStoreOpenTimesPageState();
}

class _EditStoreOpenTimesPageState
    extends ConsumerState<EditStoreOpenTimesPage> {
  List<OpenTime> _openTimes = [];

  @override
  void initState() {
    super.initState();
    // Load store data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadStoreData();
    });
  }

  Future<void> _loadStoreData() async {
    final storeState = ref.read(userStoreControllerProvider);
    storeState.whenData((store) {
      if (store != null) {
        setState(() {
          _openTimes = store.openTimes;
        });
      }
    });
  }

  Future<void> _updateOpenTimes() async {
    // Validate open times: if checkbox is checked, openTime and closeTime must not be null
    if (_openTimes.isNotEmpty) {
      final invalidOpenTimes = _openTimes.where((openTime) {
        // If store is marked as open (has openTime or closeTime), both must be present
        final hasOpenTime = openTime.openTime != null;
        final hasCloseTime = openTime.closeTime != null;
        // If either is present, both must be present
        if (hasOpenTime || hasCloseTime) {
          return !hasOpenTime || !hasCloseTime;
        }
        return false;
      }).toList();

      if (invalidOpenTimes.isNotEmpty) {
        if (mounted) {
          TopSnackBar.showError(
            context,
            'กรุณาเลือกเวลาเปิดและเวลาปิดให้ครบถ้วนสำหรับวันที่เปิดร้าน',
          );
        }
        return;
      }
    }

    try {
      final currentStore = ref.read(userStoreControllerProvider).valueOrNull;
      if (currentStore == null) {
        if (mounted) {
          TopSnackBar.showError(context, 'ไม่พบข้อมูลร้านค้าปัจจุบัน');
        }
        return;
      }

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
            name: currentStore.storeName,
            phoneNumber: phoneNumber.trim(),
            address: currentStore.storeAddress,
            latitude: double.parse(currentStore.storeLatitude),
            longitude: double.parse(currentStore.storeLongitude),
            storeType: currentStore.storeType,
            storeStatus: currentStore.storeStatus,
            storeCategoryIds: currentStore.storeCategories
                .map((category) => category.storeCategoryId)
                .toList(),
            openTimes: _openTimes,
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
        TopSnackBar.showSuccess(context, 'อัปเดตเวลาทำการสำเร็จ');
        context.pop();
      }
    } catch (e) {
      debugPrint('Update open times error: $e');
      if (mounted) {
        TopSnackBar.showError(context, 'เกิดข้อผิดพลาด: ${e.toString()}');
      }
    }
  }

  Future<String?> _loadPhoneNumberFromApi() async {
    try {
      final response = await sl<StoreDatasource>().getOwnStore();
      return response.data?.phoneNumber;
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final storeState = ref.watch(userStoreControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'แก้ไขเวลาทำการ',
          style: AppText.h6(context).copyWith(fontWeight: FontWeight.w900),
        ),
      ),
      body: storeState.when(
        data: (store) {
          if (store == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.store_outlined,
                    size: 64.sp,
                    color: AppColors.secondaryTextLight,
                  ),
                  SizedBox(height: 16.h),
                  Text('ไม่พบข้อมูลร้านค้า', style: AppText.bodyLarge(context)),
                  SizedBox(height: 24.h),
                  ElevatedButton(
                    onPressed: () => context.pop(),
                    child: const Text('กลับ'),
                  ),
                ],
              ),
            );
          }

          return SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Store open times
                  StoreOpenTimesWidget(
                    openTimes: _openTimes,
                    onOpenTimesChanged: (openTimes) {
                      setState(() {
                        _openTimes = openTimes;
                      });
                    },
                  ),

                  SizedBox(height: 40.h),

                  // Update button
                  SizedBox(
                    width: double.infinity,
                    height: 35.h,
                    child: ElevatedButton(
                      onPressed: _updateOpenTimes,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                        elevation: 0,
                      ),
                      child: Text('บันทึกการแก้ไข', style: AppText.button()),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64.sp, color: AppColors.error),
              SizedBox(height: 16.h),
              Text('เกิดข้อผิดพลาด', style: AppText.bodyLarge(context)),
              SizedBox(height: 8.h),
              Text(
                error.toString(),
                style: AppText.bodySmall(context),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 24.h),
              ElevatedButton(
                onPressed: () => context.pop(),
                child: const Text('กลับ'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

