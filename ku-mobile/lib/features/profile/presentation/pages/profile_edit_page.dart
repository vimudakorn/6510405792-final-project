import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/utils/validation_messages.dart';
import 'package:mobile_app/core/widget/form_icon_widget.dart';
import 'package:mobile_app/core/widget/resolved_media_image_picker_widget.dart';
import 'package:mobile_app/core/widget/top_snackbar.dart';
import 'package:mobile_app/features/profile/domain/requests/update_profile_request.dart';
import 'package:mobile_app/features/profile/domain/types/gender_type.dart';
import 'package:mobile_app/features/profile/presentation/controllers/get_profile_controller.dart';
import 'package:mobile_app/features/profile/presentation/controllers/profile_edit_controller.dart';
import 'package:reactive_forms/reactive_forms.dart';

class ProfileEditPage extends ConsumerStatefulWidget {
  const ProfileEditPage({super.key});

  @override
  ConsumerState<ProfileEditPage> createState() => _ProfileEditPageState();
}

class _ProfileEditPageState extends ConsumerState<ProfileEditPage> {
  late final FormGroup _form;

  String? _imagePath;
  String? _originalImagePath;
  bool _hasSeeded = false;
  bool _seedScheduled = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _form = FormGroup({
      'firstName': FormControl<String>(
        value: '',
        validators: [Validators.required],
      ),
      'lastName': FormControl<String>(value: '', validators: [Validators.required]),
      'phoneNumber': FormControl<String>(
        value: '',
        validators: [Validators.required],
      ),
      'dob': FormControl<DateTime?>(value: null),
      'gender': FormControl<GenderType?>(value: null),
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final current = ref.read(getProfileControllerProvider).valueOrNull;
      if (current == null) {
        ref.read(getProfileControllerProvider.notifier).loadProfile();
      }
    });
  }

  @override
  void dispose() {
    _form.dispose();
    super.dispose();
  }

  void _scheduleSeedFromProfile(dynamic profile) {
    if (_hasSeeded || _seedScheduled) return;
    _seedScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _hasSeeded) return;
      final p = profile;
      setState(() {
        _form.patchValue({
          'firstName': p.firstName,
          'lastName': p.lastName,
          'phoneNumber': p.phoneNumber,
          'dob': p.dob,
          'gender': p.gender,
        });
        _imagePath = p.profileImageUrl;
        _originalImagePath = p.profileImageUrl;
        _hasSeeded = true;
      });
    });
  }

  InputDecoration _floatingFieldDecoration(
    BuildContext context, {
    String? labelText,
    String? hintText,
    String? errorText,
  }) {
    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      errorText: errorText,
      floatingLabelBehavior: FloatingLabelBehavior.auto,
      contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      errorStyle: AppText.inputError,
    );
  }

  String _genderLabel(GenderType g) {
    switch (g) {
      case GenderType.male:
        return 'ชาย';
      case GenderType.female:
        return 'หญิง';
      case GenderType.other:
        return 'อื่นๆ';
    }
  }

  Future<void> _pickDob() async {
    final control = _form.control('dob') as FormControl<DateTime?>;
    final now = DateTime.now();
    final current = control.value;
    final initial = current ?? DateTime(now.year - 20, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(now) ? now : initial,
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked != null) {
      control.value = picked;
      control.markAsTouched();
    }
  }

  Future<void> _submit() async {
    if (!_form.valid) {
      _form.markAllAsTouched();
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final dob = _form.control('dob').value as DateTime?;
      final gender = _form.control('gender').value as GenderType?;

      final request = UpdateProfileRequest(
        firstName: (_form.control('firstName').value as String?) ?? '',
        lastName: (_form.control('lastName').value as String?) ?? '',
        phoneNumber: (_form.control('phoneNumber').value as String?) ?? '',
        dob: dob,
        gender: gender,
      );

      final result = await ref
          .read(profileEditControllerProvider.notifier)
          .save(
            request: request,
            imagePath: _imagePath,
            originalImagePath: _originalImagePath,
          );

      if (!mounted) return;

      if (!result.isSuccess) {
        TopSnackBar.showError(context, result.errorMessage ?? 'บันทึกไม่สำเร็จ');
        return;
      }

      if (result.uploadWarning != null) {
        TopSnackBar.showError(
          context,
          'บันทึกข้อมูลสำเร็จ แต่อัปโหลดรูปไม่สำเร็จ: ${result.uploadWarning}',
        );
      } else {
        TopSnackBar.showSuccess(context, 'บันทึกโปรไฟล์สำเร็จ');
      }
      context.pop();
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(getProfileControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('แก้ไขโปรไฟล์')),
      body: profileAsync.when(
        data: (profile) {
          if (profile == null) {
            return const Center(child: Text('ไม่พบข้อมูลโปรไฟล์'));
          }
          _scheduleSeedFromProfile(profile);

          return SafeArea(
            child: ReactiveForm(
              formGroup: _form,
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
                children: [
                  ResolvedMediaImagePickerWidget(
                    label: null,
                    imagePath: _imagePath,
                    onImagePicked: (path) => setState(() => _imagePath = path),
                    onImageRemoved: () => setState(() => _imagePath = null),
                    shape: BoxShape.circle,
                    size: 120.w,
                    placeholderText: 'แตะเพื่อเลือกรูป',
                  ),
                  SizedBox(height: 32.h),
                  Text(
                    'ข้อมูลโปรไฟล์',
                    style: AppText.h5(context).copyWith(fontWeight: FontWeight.w900),
                  ),
                  SizedBox(height: 24.h),
                  FormIconWidget(
                    formControlName: 'firstName',
                    label: 'ชื่อ',
                    validationMessages: ValidationMessages.required(
                      fieldLabel: 'ชื่อ',
                    ),
                  ),
                  SizedBox(height: 20.h),
                  FormIconWidget(
                    formControlName: 'lastName',
                    label: 'นามสกุล',
                    validationMessages: ValidationMessages.required(
                      fieldLabel: 'นามสกุล',
                    ),
                  ),
                  SizedBox(height: 20.h),
                  FormIconWidget(
                    formControlName: 'phoneNumber',
                    label: 'เบอร์โทรศัพท์',
                    keyboardType: TextInputType.phone,
                    validationMessages: ValidationMessages.required(
                      fieldLabel: 'เบอร์โทรศัพท์',
                    ),
                  ),
                  SizedBox(height: 20.h),
                  ReactiveValueListenableBuilder<DateTime?>(
                    formControlName: 'dob',
                    builder: (context, control, _) {
                      final dob = control.value;
                      return InkWell(
                        onTap: _pickDob,
                        borderRadius: BorderRadius.circular(4),
                        child: InputDecorator(
                          isEmpty: dob == null,
                          decoration: _floatingFieldDecoration(
                            context,
                            hintText: 'แตะเพื่อเลือก',
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  dob != null
                                      ? DateFormat(
                                          'dd/MM/yyyy',
                                        ).format(dob.toLocal())
                                      : '',
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(fontSize: 14.sp, height: 1.25),
                                ),
                              ),
                              Icon(Icons.calendar_today, size: 20.sp),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  SizedBox(height: 20.h),
                  ReactiveValueListenableBuilder<GenderType?>(
                    formControlName: 'gender',
                    builder: (context, control, _) {
                      return DropdownButtonFormField<GenderType?>(
                        // ignore: deprecated_member_use
                        value: control.value,
                        isExpanded: true,
                        decoration: _floatingFieldDecoration(
                          context,
                          hintText: 'เลือกเพศ',
                        ),
                        items: [
                          const DropdownMenuItem<GenderType?>(
                            value: null,
                            child: Text('ไม่ระบุ'),
                          ),
                          ...GenderType.values.map(
                            (g) => DropdownMenuItem<GenderType?>(
                              value: g,
                              child: Text(_genderLabel(g)),
                            ),
                          ),
                        ],
                        onChanged: (v) {
                          control.value = v;
                          control.markAsTouched();
                        },
                      );
                    },
                  ),
                  SizedBox(height: 40.h),
                  SizedBox(
                    width: double.infinity,
                    height: 35.h,
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                        elevation: 0,
                      ),
                      child: _isSubmitting
                          ? SizedBox(
                              height: 22.h,
                              width: 22.w,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text('บันทึกการแก้ไข', style: AppText.button()),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
        error: (e, _) => Center(child: Text('Error: $e')),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}
