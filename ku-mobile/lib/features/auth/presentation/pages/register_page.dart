import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:reactive_forms/reactive_forms.dart';

import '../../../../core/providers/auth_provider.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/utils/validation_messages.dart';
import '../../../../core/widget/picker_bottom_sheet.dart';
import '../../../../core/widget/form_icon_widget.dart';
import '../../../../core/widget/form_image_picker_widget.dart';
import '../../../../core/widget/top_snackbar.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  late final FormGroup _form;
  String? _profileImagePath;
  DateTime? _selectedDate;
  String? _selectedGender;

  final List<String> _genderOptions = ['ชาย', 'หญิง', 'อื่นๆ'];

  @override
  void initState() {
    super.initState();
    _form = FormGroup({
      'email': FormControl<String>(
        value: '',
        validators: [Validators.required, Validators.email],
      ),
      'password': FormControl<String>(
        value: '',
        validators: [Validators.required, Validators.minLength(6)],
      ),
      'confirmPassword': FormControl<String>(
        value: '',
        validators: [Validators.required],
      ),
      'firstName': FormControl<String>(
        value: '',
        validators: [Validators.required],
      ),
      'lastName': FormControl<String>(
        value: '',
        validators: [Validators.required],
      ),
      'phoneNumber': FormControl<String>(
        value: '',
        validators: [Validators.required],
      ),
      'dob': FormControl<DateTime>(
        value: null,
        validators: [Validators.required],
      ),
      'gender': FormControl<String>(
        value: null,
        validators: [Validators.required],
      ),
      'acceptLegal': FormControl<bool>(
        value: false,
        validators: [Validators.requiredTrue],
      ),
    });
  }

  @override
  void dispose() {
    _form.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final initialDate =
        _selectedDate ??
        DateTime.now().subtract(const Duration(days: 365 * 18));

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      locale: const Locale('th', 'TH'),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Theme.of(context).primaryColor,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
      _form.control('dob').value = picked;
      _form.control('dob').markAsTouched();
    }
  }

  Future<void> _selectGender() async {
    final currentIndex = _selectedGender != null
        ? _genderOptions.indexOf(_selectedGender!)
        : 0;

    final selected = await PickerBottomSheet.show(
      context,
      title: 'เลือกเพศ',
      options: _genderOptions,
      initialIndex: currentIndex >= 0 ? currentIndex : 0,
      mode: PickerMode.wheel,
    );
    if (selected != null && mounted) {
      setState(() => _selectedGender = selected);
      _form.control('gender').value = selected;
      _form.control('gender').markAsTouched();
    }
  }

  Future<void> _register() async {
    // Clear previous errors from register state
    ref.read(registerControllerProvider.notifier).clearError();

    // Validate form
    if (!_form.valid) {
      _form.markAllAsTouched();
      return;
    }

    // Check password confirmation
    final password = _form.control('password').value as String;
    final confirmPassword = _form.control('confirmPassword').value as String;
    if (password != confirmPassword) {
      if (mounted) {
        TopSnackBar.showError(context, 'รหัสผ่านไม่ตรงกัน');
      }
      return;
    }

    try {
      final email = _form.control('email').value as String;
      final firstName = _form.control('firstName').value as String;
      final lastName = _form.control('lastName').value as String;
      final phoneNumber = _form.control('phoneNumber').value as String;
      final dob = _form.control('dob').value as DateTime;
      final gender = _form.control('gender').value as String;

      // Map gender to API format (assuming: male, female, other)
      String genderApiValue;
      switch (gender) {
        case 'ชาย':
          genderApiValue = 'male';
          break;
        case 'หญิง':
          genderApiValue = 'female';
          break;
        case 'อื่นๆ':
          genderApiValue = 'other';
          break;
        default:
          genderApiValue = gender;
      }

      await ref
          .read(registerControllerProvider.notifier)
          .register(
            email: email.trim(),
            password: password,
            firstName: firstName.trim(),
            lastName: lastName.trim(),
            dob: dob,
            gender: genderApiValue,
            phoneNumber: phoneNumber.trim(),
            profileImagePath: _profileImagePath,
          );

      // Check if registration was successful
      final registerState = ref.read(registerControllerProvider);
      if (registerState.isSuccess && mounted) {
        final loggedIn = ref.read(authControllerProvider).isAuthenticated;
        context.go(loggedIn ? '/' : '/auth/login');
      }
    } catch (e) {
      debugPrint('Register error: $e');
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
    final registerState = ref.watch(registerControllerProvider);

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            // Main content
            SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: ReactiveForm(
                formGroup: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 20.h),

                    // Header
                    Container(
                      padding: EdgeInsets.only(bottom: 20.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'สร้างบัญชีใหม่',
                            style: AppText.h3(
                              context,
                            ).copyWith(fontWeight: FontWeight.w900),
                          ),
                          // SizedBox(height: 5.h),
                          // Text(
                          //   'Please fill in the form to register',
                          //   style: AppText.bodyMedium(
                          //     context,
                          //   ).copyWith(color: Colors.grey),
                          // ),
                        ],
                      ),
                    ),

                    // Error message
                    registerState.maybeWhen(
                      error: (message) => Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(10.w),
                        margin: EdgeInsets.only(bottom: 16.h),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.red.shade200),
                        ),
                        child: Text(message, style: AppText.error),
                      ),
                      orElse: () => const SizedBox.shrink(),
                    ),

                    // Profile Image Picker
                    Center(
                      child: FormImagePickerWidget(
                        imagePath: _profileImagePath,
                        onImagePicked: (path) {
                          setState(() {
                            _profileImagePath = path;
                          });
                        },
                        onImageRemoved: () {
                          setState(() {
                            _profileImagePath = null;
                          });
                        },
                        shape: BoxShape.circle,
                        size: 100.w,
                        placeholderIcon: Icons.camera_alt,
                        placeholderIconSize: 30,
                        placeholderText: 'เลือกรูป',
                        hintText: 'แตะเพื่อเลือกรูป',
                      ),
                    ),
                    SizedBox(height: 20.h),

                    // Email field
                    FormIconWidget(
                      formControlName: 'email',
                      label: 'อีเมล',
                      prefixIcon: const Icon(Iconsax.sms, color: Colors.grey),
                      validationMessages: ValidationMessages.email(),
                    ),
                    SizedBox(height: 20.h),

                    // Password field
                    FormIconWidget(
                      formControlName: 'password',
                      label: 'รหัสผ่าน',
                      isPassword: true,
                      prefixIcon: const Icon(
                        Iconsax.lock_1,
                        color: Colors.grey,
                      ),
                      validationMessages: ValidationMessages.password(),
                    ),
                    SizedBox(height: 20.h),

                    // Confirm Password field
                    FormIconWidget(
                      formControlName: 'confirmPassword',
                      label: 'ยืนยันรหัสผ่าน',
                      isPassword: true,
                      prefixIcon: const Icon(
                        Iconsax.lock_1,
                        color: Colors.grey,
                      ),
                      validationMessages: {
                        ValidationMessage.required: (_) => 'โปรดยืนยันรหัสผ่าน',
                        'passwordMismatch': (_) => 'รหัสผ่านไม่ตรงกัน',
                      },
                    ),
                    SizedBox(height: 20.h),

                    // First Name field
                    FormIconWidget(
                      formControlName: 'firstName',
                      label: 'ชื่อ',
                      prefixIcon: const Icon(Iconsax.user, color: Colors.grey),
                      validationMessages: ValidationMessages.required(
                        fieldLabel: 'ชื่อ',
                      ),
                    ),
                    SizedBox(height: 20.h),

                    // Last Name field
                    FormIconWidget(
                      formControlName: 'lastName',
                      label: 'นามสกุล',
                      prefixIcon: const Icon(
                        Iconsax.user_tag,
                        color: Colors.grey,
                      ),
                      validationMessages: ValidationMessages.required(
                        fieldLabel: 'นามสกุล',
                      ),
                    ),
                    SizedBox(height: 20.h),

                    // Phone Number field
                    FormIconWidget(
                      formControlName: 'phoneNumber',
                      label: 'เบอร์โทรศัพท์',
                      prefixIcon: const Icon(
                        Iconsax.call_calling,
                        color: Colors.grey,
                      ),
                      validationMessages: ValidationMessages.required(
                        fieldLabel: 'เบอร์โทรศัพท์',
                      ),
                    ),
                    SizedBox(height: 20.h),

                    // Date of Birth field
                    ReactiveTextField<DateTime>(
                      formControlName: 'dob',
                      readOnly: true,
                      validationMessages: {
                        ValidationMessage.required: (_) => 'โปรดเลือกวันเกิด',
                      },
                      decoration: InputDecoration(
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 15.w,
                          vertical: 11.h,
                        ),
                        labelText: 'วันเกิด',
                        hintText: _selectedDate != null
                            ? '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'
                            : null,
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.calendar_today),
                          onPressed: _selectDate,
                        ),
                        errorStyle: AppText.inputError,
                      ),
                    ),
                    SizedBox(height: 20.h),

                    // Gender field
                    ReactiveTextField<String>(
                      formControlName: 'gender',
                      readOnly: true,
                      validationMessages: {
                        ValidationMessage.required: (_) => 'โปรดเลือกเพศ',
                      },
                      decoration: InputDecoration(
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 15.w,
                          vertical: 11.h,
                        ),
                        labelText: 'เพศ',
                        hintText: _selectedGender,
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.arrow_drop_down),
                          onPressed: _selectGender,
                        ),
                        errorStyle: AppText.inputError,
                      ),
                    ),
                    SizedBox(height: 16.h),

                    ReactiveValueListenableBuilder<bool>(
                      formControlName: 'acceptLegal',
                      builder: (context, control, _) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CheckboxListTile(
                              value: control.value ?? false,
                              onChanged: control.enabled
                                  ? (v) {
                                      control.value = v ?? false;
                                    }
                                  : null,
                              contentPadding: EdgeInsets.zero,
                              controlAffinity:
                                  ListTileControlAffinity.leading,
                              isError: control.invalid && control.touched,
                              title: Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 0,
                                runSpacing: 4,
                                children: [
                                  Text(
                                    'ข้าพเจ้ายอมรับ ',
                                    style: AppText.bodyMedium(context),
                                  ),
                                  TextButton(
                                    onPressed: () => context.push(
                                      '/auth/legal/privacy',
                                    ),
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 4.w,
                                      ),
                                      minimumSize: Size.zero,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    child: Text(
                                      'นโยบายความเป็นส่วนตัว',
                                      style: AppText.linkButton.copyWith(
                                        fontSize: 14.sp,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    ' และ ',
                                    style: AppText.bodyMedium(context),
                                  ),
                                  TextButton(
                                    onPressed: () => context.push(
                                      '/auth/legal/terms',
                                    ),
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 4.w,
                                      ),
                                      minimumSize: Size.zero,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    child: Text(
                                      'ข้อกำหนดการใช้บริการ',
                                      style: AppText.linkButton.copyWith(
                                        fontSize: 14.sp,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (control.invalid && control.touched)
                              Padding(
                                padding: EdgeInsets.only(left: 8.w),
                                child: Text(
                                  'โปรดยอมรับนโยบายและข้อกำหนด',
                                  style: AppText.inputError,
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                    SizedBox(height: 16.h),

                    // Register button
                    SizedBox(
                      width: double.infinity,
                      height: 40.h,
                      child: ElevatedButton(
                        onPressed: registerState.isLoading ? null : _register,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).primaryColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                          elevation: 0,
                        ),
                        child: registerState.isLoading
                            ? SizedBox(
                                height: 20.h,
                                width: 20.w,
                                child: const CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text('สมัครสมาชิก', style: AppText.button()),
                      ),
                    ),

                    // Login link
                    Padding(
                      padding: EdgeInsets.only(top: 24.h, bottom: 30.h),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'มีบัญชีอยู่แล้ว? ',
                            style: AppText.bodyMedium(context),
                          ),
                          TextButton(
                            onPressed: () {
                              context.go('/auth/login');
                            },
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              'เข้าสู่ระบบ',
                              style: AppText.linkButton.copyWith(
                                fontSize: 14.sp,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
