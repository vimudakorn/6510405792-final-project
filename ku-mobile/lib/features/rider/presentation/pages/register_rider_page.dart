import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:reactive_forms/reactive_forms.dart';

import '../../../../core/providers/auth_provider.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/widget/picker_bottom_sheet.dart';
import '../../../../core/widget/top_snackbar.dart';
import '../../data/constants/ku_faculties_data.dart';
import '../controllers/register_rider_controller.dart';
import '../widgets/register_rider/register_rider_submit_button_widget.dart';
import '../widgets/register_rider/rider_basic_info_widget.dart';
import '../widgets/register_rider/student_card_upload_widget.dart';

class RegisterRiderPage extends ConsumerStatefulWidget {
  const RegisterRiderPage({super.key});

  @override
  ConsumerState<RegisterRiderPage> createState() => _RegisterRiderPageState();
}

class _RegisterRiderPageState extends ConsumerState<RegisterRiderPage> {
  final ImagePicker _imagePicker = ImagePicker();
  late final FormGroup _form;

  String? _studentCardFrontPath;
  String? _studentCardBackPath;
  String? _selectedFaculty;
  String? _selectedDepartment;

  @override
  void initState() {
    super.initState();
    _form = FormGroup({
      'firstName': FormControl<String>(
        value: '',
        validators: [Validators.required],
      ),
      'lastName': FormControl<String>(
        value: '',
        validators: [Validators.required],
      ),
      'studentId': FormControl<String>(
        value: '',
        validators: [Validators.required],
      ),
    });
  }

  @override
  void dispose() {
    _form.dispose();
    super.dispose();
  }

  List<String> get _departmentOptions {
    if (_selectedFaculty == null) return [];
    for (final f in KuFacultiesData.faculties) {
      if (f.facultyName == _selectedFaculty) return f.departments;
    }
    return [];
  }

  /// Normalizes faculty name for API (strips faculty prefix if present, e.g. faculty).
  String _normalizeFacultyForApi(String faculty) {
    final t = faculty.trim();
    const prefix = 'คณะ';
    if (t.startsWith(prefix)) {
      return t.substring(prefix.length).trim();
    }
    return t;
  }

  Future<void> _pickStudentCardImage({required bool isFront}) async {
    try {
      final useGallery = kDebugMode && Platform.isIOS;

      if (!useGallery) {
        final status = await Permission.camera.request();
        if (!mounted) return;

        if (status.isDenied) {
          TopSnackBar.showError(
            context,
            'ต้องอนุญาตสิทธิ์กล้องเพื่อถ่ายรูปสมัครไรเดอร์',
          );
          return;
        }
        if (status.isPermanentlyDenied) {
          TopSnackBar.showError(
            context,
            'ถูกปิดสิทธิ์กล้อง กรุณาเปิดในตั้งค่าแอป',
          );
          await openAppSettings();
          return;
        }

        if (!status.isGranted) {
          TopSnackBar.showError(context, 'ไม่สามารถใช้กล้องได้');
          return;
        }
      }

      final XFile? photo = await _imagePicker.pickImage(
        source: useGallery ? ImageSource.gallery : ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1536,
        imageQuality: 85,
      );
      if (photo != null && mounted) {
        setState(() {
          if (isFront) {
            _studentCardFrontPath = photo.path;
          } else {
            _studentCardBackPath = photo.path;
          }
        });
      }
    } catch (e) {
      if (mounted) {
        TopSnackBar.showError(
          context,
          'ไม่สามารถเปิดกล้องได้: ${e.toString()}',
        );
      }
    }
  }

  Future<void> _submitRegistration() async {
    ref.read(registerRiderControllerProvider.notifier).clearError();

    if (!_form.valid) {
      _form.markAllAsTouched();
      return;
    }
    if (_studentCardFrontPath == null || _studentCardFrontPath!.isEmpty) {
      TopSnackBar.showError(context, 'กรุณาอัปโหลดบัตรนักศึกษาด้านหน้า');
      return;
    }
    if (_studentCardBackPath == null || _studentCardBackPath!.isEmpty) {
      TopSnackBar.showError(context, 'กรุณาอัปโหลดบัตรนักศึกษาด้านหลัง');
      return;
    }
    if (_selectedFaculty == null || _selectedFaculty!.isEmpty) {
      TopSnackBar.showError(context, 'กรุณาเลือกคณะ');
      return;
    }
    if (_selectedDepartment == null || _selectedDepartment!.isEmpty) {
      TopSnackBar.showError(context, 'กรุณาเลือกภาค/สาขา');
      return;
    }

    final firstName = _form.control('firstName').value as String? ?? '';
    final lastName = _form.control('lastName').value as String? ?? '';
    final studentId = _form.control('studentId').value as String? ?? '';
    final faculty = _normalizeFacultyForApi(_selectedFaculty!);
    final department = _selectedDepartment!;

    await ref
        .read(registerRiderControllerProvider.notifier)
        .registerRider(
          studentCardFrontPath: _studentCardFrontPath!,
          studentCardBackPath: _studentCardBackPath!,
          firstName: firstName,
          lastName: lastName,
          studentId: studentId,
          faculty: faculty,
          department: department,
        );

    if (!mounted) return;

    final state = ref.read(registerRiderControllerProvider);
    if (state.hasValue && !state.isLoading) {
      final sessionOk = await ref
          .read(authControllerProvider.notifier)
          .refreshSessionAfterRegistration();
      if (!mounted) return;
      final nav = Navigator.of(context);
      context.pop();
      if (sessionOk) {
        TopSnackBar.showSuccessAfterPop(nav, 'สมัครไรเดอร์สำเร็จ');
      } else {
        TopSnackBar.showErrorAfterPop(
          nav,
          'สมัครสำเร็จ แต่อัปเดตข้อมูลบัญชีไม่สำเร็จ ลองเปิดหน้าบัญชีใหม่',
        );
      }
    } else if (state.hasError) {
      TopSnackBar.showError(
        context,
        state.error is String ? state.error! as String : state.error.toString(),
      );
    }
  }

  Future<void> _showFacultyBottomSheet() async {
    final options = KuFacultiesData.faculties
        .map((f) => f.facultyName)
        .toList();
    final initialIndex = _selectedFaculty != null
        ? options.indexOf(_selectedFaculty!).clamp(0, options.length - 1)
        : 0;
    final selected = await PickerBottomSheet.show(
      context,
      title: 'เลือกคณะ',
      options: options,
      initialIndex: initialIndex,
      mode: PickerMode.wheel,
    );
    if (selected != null && mounted) {
      setState(() {
        _selectedFaculty = selected;
        _selectedDepartment = null;
      });
    }
  }

  Future<void> _showDepartmentBottomSheet() async {
    if (_selectedFaculty == null) return;
    final options = _departmentOptions;
    if (options.isEmpty) return;

    final initialIndex = _selectedDepartment != null
        ? options.indexOf(_selectedDepartment!).clamp(0, options.length - 1)
        : 0;
    final selected = await PickerBottomSheet.show(
      context,
      title: 'เลือกภาค/สาขา',
      options: options,
      initialIndex: initialIndex,
      mode: PickerMode.wheel,
    );
    if (selected != null && mounted) {
      setState(() => _selectedDepartment = selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(registerRiderControllerProvider);
    final isSubmitting = state.isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('สมัครไรเดอร์กับ KU'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: ReactiveForm(
          formGroup: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20.h),
              if (state.hasError)
                Padding(
                  padding: EdgeInsets.only(bottom: 16.h),
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(10.w),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Text(
                      state.error is String
                          ? state.error! as String
                          : state.error.toString(),
                      style: AppText.error,
                    ),
                  ),
                ),
              RiderBasicInfoWidget(
                selectedFaculty: _selectedFaculty,
                selectedDepartment: _selectedDepartment,
                onFacultyTap: _showFacultyBottomSheet,
                onDepartmentTap: _showDepartmentBottomSheet,
              ),
              SizedBox(height: 20.h),
              Text(
                'อัปโหลดบัตรนักศึกษา',
                style: AppText.h6(
                  context,
                ).copyWith(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12.h),
              StudentCardUploadWidget(
                imagePath: _studentCardFrontPath,
                label: 'ด้านหน้า',
                onTap: () => _pickStudentCardImage(isFront: true),
                isSubmitting: isSubmitting,
              ),
              SizedBox(height: 20.h),
              StudentCardUploadWidget(
                imagePath: _studentCardBackPath,
                label: 'ด้านหลัง',
                onTap: () => _pickStudentCardImage(isFront: false),
                isSubmitting: isSubmitting,
              ),
              SizedBox(height: 30.h),
              RegisterRiderSubmitButtonWidget(
                onPressed:
                    (_form.valid &&
                        _studentCardFrontPath != null &&
                        _studentCardBackPath != null &&
                        _selectedFaculty != null &&
                        _selectedDepartment != null &&
                        !isSubmitting)
                    ? _submitRegistration
                    : null,
                isSubmitting: isSubmitting,
              ),
              SizedBox(height: 30.h),
            ],
          ),
        ),
      ),
    );
  }
}
