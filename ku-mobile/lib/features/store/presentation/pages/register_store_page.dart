import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:reactive_forms/reactive_forms.dart';

import 'package:mobile_app/core/routes/address_routes.dart';
import 'package:mobile_app/core/providers/auth_provider.dart';
import 'package:mobile_app/features/address/presentation/controllers/location_controller.dart';

import '../controllers/register_store_controller.dart';
import '../state/register_store_state.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/widget/top_snackbar.dart';
import '../../domain/entities/open_time.dart';
import 'package:mobile_app/core/types/store_type.dart';
import '../widgets/register_store/store_basic_info_widget.dart';
import '../widgets/register_store/store_categories_widget.dart';
import '../widgets/register_store/store_open_times_widget.dart';
import '../widgets/register_store/store_type_widget.dart';

class RegisterStorePage extends ConsumerStatefulWidget {
  const RegisterStorePage({super.key});

  @override
  ConsumerState<RegisterStorePage> createState() => _RegisterStorePageState();
}

class _RegisterStorePageState extends ConsumerState<RegisterStorePage> {
  late final FormGroup _form;
  List<int> _selectedCategories = [];
  List<OpenTime> _openTimes = [];
  StoreType? _selectedStoreType;
  bool _isGeocoding = false;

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

    // Clear error when page is initialized (if needed)
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   // Clear error if needed
    // });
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

  Future<void> _registerStore() async {
    // Validate form
    if (!_form.valid) {
      _form.markAllAsTouched();
      return;
    }

    try {
      final name = _form.control('name').value as String;
      final description = _form.control('description').value as String?;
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

      await ref
          .read(registerStoreControllerProvider.notifier)
          .registerStore(
            name: name.trim(),
            description: description?.trim().isEmpty == true
                ? null
                : description?.trim(),
            phoneNumber: phoneNumber.trim(),
            address: address.trim(),
            latitude: latitude,
            longitude: longitude,
            storeType: _selectedStoreType!,
            storeCategories: _selectedCategories.isEmpty
                ? null
                : _selectedCategories,
            openTimes: _openTimes.isEmpty ? null : _openTimes,
          );

      if (!mounted) return;

      final registerState = ref.read(registerStoreControllerProvider);
      if (registerState.isSuccess) {
        final sessionOk = await ref
            .read(authControllerProvider.notifier)
            .refreshSessionAfterRegistration();
        if (!mounted) return;
        final nav = Navigator.of(context);
        context.pop();
        if (sessionOk) {
          TopSnackBar.showSuccessAfterPop(nav, 'ลงทะเบียนร้านสำเร็จ');
        } else {
          TopSnackBar.showErrorAfterPop(
            nav,
            'ลงทะเบียนสำเร็จ แต่อัปเดตข้อมูลบัญชีไม่สำเร็จ ลองเปิดหน้าบัญชีใหม่',
          );
        }
      } else if (registerState.hasError) {
        final msg = registerState.errorMessage ?? 'เกิดข้อผิดพลาด';
        TopSnackBar.showError(context, 'เกิดข้อผิดพลาด: $msg');
      }
    } catch (e) {
      debugPrint('Register store error: $e');
      if (mounted) {
        TopSnackBar.showError(
          context,
          'Error during registration: ${e.toString()}',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final registerState = ref.watch(registerStoreControllerProvider);
    final isLoading = registerState.isLoading;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'ลงทะเบียนร้านค้า',
          style: AppText.h6(context).copyWith(fontWeight: FontWeight.w900),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
          child: ReactiveForm(
            formGroup: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Text(
                  'ข้อมูลร้านค้า',
                  style: AppText.h5(
                    context,
                  ).copyWith(fontWeight: FontWeight.w900),
                ),
                SizedBox(height: 24.h),

                // Error message
                registerState.maybeWhen(
                  error: (error) => Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(10.w),
                    margin: EdgeInsets.only(bottom: 16.h),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Text('เกิดข้อผิดพลาด: $error', style: AppText.error),
                  ),
                  orElse: () => const SizedBox.shrink(),
                ),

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

                SizedBox(height: 32.h),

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

                // Register button
                SizedBox(
                  width: double.infinity,
                  height: 35.h,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _registerStore,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                      elevation: 0,
                    ),
                    child: isLoading
                        ? SizedBox(
                            height: 24.h,
                            width: 24.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text('ลงทะเบียนร้าน', style: AppText.button()),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
