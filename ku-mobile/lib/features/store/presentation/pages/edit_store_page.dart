import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/core/providers/refresh_role_info_helper.dart';
import 'package:mobile_app/core/routes/address_routes.dart';
import 'package:mobile_app/features/address/presentation/controllers/location_controller.dart';
import 'package:reactive_forms/reactive_forms.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/utils/media_url_resolver.dart';
import '../../../../core/widget/resolved_media_image_picker_widget.dart';
import '../../../../core/widget/top_snackbar.dart';
import 'package:mobile_app/core/types/store_type.dart';
import '../../data/datasources/store_datasource.dart';
import '../controllers/user_store_controller.dart';
import '../widgets/register_store/store_basic_info_widget.dart';
import '../widgets/register_store/store_categories_widget.dart';
import '../widgets/register_store/store_type_widget.dart';

class EditStorePage extends ConsumerStatefulWidget {
  const EditStorePage({super.key});

  @override
  ConsumerState<EditStorePage> createState() => _EditStorePageState();
}

class _EditStorePageState extends ConsumerState<EditStorePage> {
  late final FormGroup _form;
  List<int> _selectedCategories = [];
  StoreType? _selectedStoreType;
  bool _hasSeededStore = false;
  bool _isGeocoding = false;

  /// Raw path from API ([Store.storeImage]) or local path after picker.
  String? _storeImagePath;
  String? _originalStoreImagePath;

  @override
  void initState() {
    super.initState();
    _form = FormGroup({
      'name': FormControl<String>(value: '', validators: [Validators.required]),
      'description': FormControl<String>(value: ''),
      'phoneNumber': FormControl<String>(
        value: '',
        validators: [Validators.required],
      ),
      'address': FormControl<String>(
        value: '',
        validators: [Validators.required],
      ),
      'latitude': FormControl<String>(
        value: '',
        validators: [Validators.required],
      ),
      'longitude': FormControl<String>(
        value: '',
        validators: [Validators.required],
      ),
    });

    // Load store data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadStoreData();
    });
  }

  Future<void> _loadStoreData() async {
    await ref.read(userStoreControllerProvider.notifier).getOwnStore();
    final store = ref.read(userStoreControllerProvider).valueOrNull;
    if (!mounted || store == null || _hasSeededStore) {
      await _loadPhoneNumberFromApi();
      return;
    }
    setState(() {
      _form.control('name').value = store.storeName;
      _form.control('description').value = store.storeDescription ?? '';
      _form.control('address').value = store.storeAddress;
      _form.control('latitude').value = store.storeLatitude;
      _form.control('longitude').value = store.storeLongitude;
      _selectedStoreType = store.storeType;
      _selectedCategories = store.storeCategories
          .map((c) => c.storeCategoryId)
          .toList();
      _storeImagePath = store.storeImage;
      _originalStoreImagePath = store.storeImage;
      _hasSeededStore = true;
    });
    await _loadPhoneNumberFromApi();
  }

  Future<void> _loadPhoneNumberFromApi() async {
    try {
      final response = await sl<StoreDatasource>().getOwnStore();
      final phoneNumber = response.data?.phoneNumber;
      if (phoneNumber != null && mounted) {
        _form.control('phoneNumber').value = phoneNumber;
      }
    } catch (_) {
      // Ignore prefill failure and let user enter manually.
    }
  }

  @override
  void dispose() {
    _form.dispose();
    super.dispose();
  }

  String _buildAddressSummaryFromGeocoded(dynamic geocoded) {
    final parts = <String>[
      geocoded.addressLine1,
      geocoded.subDistrict,
      geocoded.district,
      geocoded.province,
      geocoded.zipCode,
    ].whereType<String>().where((e) => e.isNotEmpty).toList();
    return parts.join(', ');
  }

  Future<void> _openMapPicker() async {
    LatLng? initialLocation;
    final lat = double.tryParse(
      _form.control('latitude').value as String? ?? '',
    );
    final lon = double.tryParse(
      _form.control('longitude').value as String? ?? '',
    );
    if (lat != null && lon != null) {
      initialLocation = LatLng(lat, lon);
    }

    final selectedLocation = await context.push<LatLng>(
      '/address/map-picker',
      extra: MapPickerParams(
        initialLocation: initialLocation,
        returnLocation: true,
      ),
    );

    if (selectedLocation != null) {
      await _updateLocationFromMap(selectedLocation);
    }
  }

  Future<void> _updateLocationFromMap(LatLng location) async {
    setState(() {
      _isGeocoding = true;
    });

    _form.control('latitude').value = location.latitude.toString();
    _form.control('longitude').value = location.longitude.toString();

    await ref
        .read(locationControllerProvider.notifier)
        .reverseGeocode(
          latitude: location.latitude,
          longitude: location.longitude,
        );

    final locationState = ref.read(locationControllerProvider);
    locationState.whenData((data) {
      final geocoded = data.geocodedAddress;
      if (geocoded == null) return;
      final summary = _buildAddressSummaryFromGeocoded(geocoded);
      if (summary.isNotEmpty) {
        _form.control('address').value = summary;
      }
    });

    if (!mounted) return;
    setState(() {
      _isGeocoding = false;
    });
  }

  Future<void> _updateStore() async {
    // Validate form
    if (!_form.valid) {
      _form.markAllAsTouched();
      return;
    }

    try {
      final name = _form.control('name').value as String;
      final phoneNumber = _form.control('phoneNumber').value as String;
      final address = _form.control('address').value as String;
      final latitude = double.tryParse(
        _form.control('latitude').value as String? ?? '',
      );
      final longitude = double.tryParse(
        _form.control('longitude').value as String? ?? '',
      );

      if (latitude == null || longitude == null) {
        if (mounted) {
          TopSnackBar.showError(context, 'โปรดกรอกพิกัดให้ถูกต้อง');
        }
        return;
      }

      if (_selectedStoreType == null) {
        if (mounted) {
          TopSnackBar.showError(context, 'โปรดเลือกประเภทการให้บริการ');
        }
        return;
      }

      final currentStore = ref.read(userStoreControllerProvider).valueOrNull;
      if (currentStore == null) {
        if (mounted) {
          TopSnackBar.showError(context, 'ไม่พบข้อมูลร้านค้าปัจจุบัน');
        }
        return;
      }

      final updateResult = await ref
          .read(userStoreControllerProvider.notifier)
          .updateOwnStore(
            name: name.trim(),
            phoneNumber: phoneNumber.trim(),
            address: address.trim(),
            latitude: latitude,
            longitude: longitude,
            storeType: _selectedStoreType!,
            storeStatus: currentStore.storeStatus,
            storeCategoryIds: _selectedCategories,
            openTimes: currentStore.openTimes,
          );

      final updateFailed = updateResult.when(
        success: (_) => false,
        error: (failure) {
          if (mounted) {
            TopSnackBar.showError(context, failure.userMessage);
          }
          return true;
        },
      );
      if (updateFailed) return;

      String? uploadWarning;
      String? deleteWarning;
      if (isDeviceLocalImagePath(_storeImagePath)) {
        final pathForUpload = deviceLocalImagePathForFile(_storeImagePath!);
        final uploadResult = await ref
            .read(userStoreControllerProvider.notifier)
            .uploadOwnStoreImage(filePath: pathForUpload);
        uploadResult.when(
          success: (_) {},
          error: (failure) {
            uploadWarning = failure.userMessage;
          },
        );
      }
      final shouldDeleteStoreImage =
          (_storeImagePath == null || _storeImagePath!.trim().isEmpty) &&
          (_originalStoreImagePath != null &&
              _originalStoreImagePath!.trim().isNotEmpty);
      if (shouldDeleteStoreImage) {
        final deleteResult = await ref
            .read(userStoreControllerProvider.notifier)
            .deleteOwnStoreImage();
        deleteResult.when(
          success: (_) {},
          error: (failure) {
            deleteWarning = failure.userMessage;
          },
        );
      }

      await refreshAllRoleInfos(ref);

      if (mounted) {
        if (uploadWarning != null || deleteWarning != null) {
          final warningMessage = [
            uploadWarning,
            deleteWarning,
          ].whereType<String>().join(' | ');
          TopSnackBar.showError(
            context,
            'บันทึกข้อมูลร้านค้าสำเร็จ แต่จัดการรูปไม่สมบูรณ์: $warningMessage',
          );
        } else {
          TopSnackBar.showSuccess(context, 'อัปเดตร้านค้าสำเร็จ');
        }
        context.pop();
      }
    } catch (e) {
      debugPrint('Update store error: $e');
      if (mounted) {
        TopSnackBar.showError(context, 'เกิดข้อผิดพลาด: ${e.toString()}');
      }
    }
  }

  void _onImagePicked(String imagePath) {
    setState(() {
      _storeImagePath = imagePath;
    });
  }

  void _onImageRemoved() {
    setState(() {
      _storeImagePath = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final storeState = ref.watch(userStoreControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'แก้ไขข้อมูลร้านค้า',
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
              child: ReactiveForm(
                formGroup: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Store Image Section (same resolve rules as menu form image)
                    ResolvedMediaImagePickerWidget(
                      label: 'รูปร้านค้า',
                      imagePath: _storeImagePath,
                      shape: BoxShape.rectangle,
                      size: 200.w,
                      borderRadius: 12.r,
                      placeholderText: 'เพิ่มรูปร้านค้า',
                      hintText: 'แตะเพื่อเลือกรูปภาพ',
                      onImagePicked: _onImagePicked,
                      onImageRemoved: _onImageRemoved,
                    ),
                    SizedBox(height: 32.h),

                    // Header
                    Text(
                      'ข้อมูลร้านค้า',
                      style: AppText.h5(
                        context,
                      ).copyWith(fontWeight: FontWeight.w900),
                    ),
                    SizedBox(height: 24.h),

                    // Basic info section
                    StoreBasicInfoWidget(
                      onPickLocation: _openMapPicker,
                      isGeocoding: _isGeocoding,
                    ),

                    SizedBox(height: 32.h),

                    // Store type section
                    StoreTypeWidget(
                      selectedType: _selectedStoreType,
                      onTypeChanged: (type) {
                        setState(() {
                          _selectedStoreType = type;
                        });
                      },
                    ),

                    SizedBox(height: 32.h),

                    // Divider
                    const Divider(),

                    SizedBox(height: 32.h),

                    // Store categories
                    StoreCategoriesWidget(
                      selectedCategories: _selectedCategories,
                      onCategoriesChanged: (categories) {
                        setState(() {
                          _selectedCategories = categories;
                        });
                      },
                    ),

                    SizedBox(height: 40.h),

                    // Update button
                    SizedBox(
                      width: double.infinity,
                      height: 35.h,
                      child: ElevatedButton(
                        onPressed: _updateStore,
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
