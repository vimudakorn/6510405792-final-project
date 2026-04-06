import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/core/providers/refresh_role_info_helper.dart';
import 'package:mobile_app/core/utils/media_url_resolver.dart';
import 'package:mobile_app/core/widget/app_circle_avatar.dart';
import 'package:mobile_app/core/widget/resolved_media_image_picker_widget.dart';
import 'package:mobile_app/core/widget/top_snackbar.dart';
import 'package:mobile_app/features/admin/domain/repositories/admin_repository.dart';
import 'package:mobile_app/features/admin/presentation/controllers/get_admin_info_controller.dart';
import 'package:mobile_app/features/rider/domain/repositories/rider_repository.dart';
import 'package:mobile_app/features/rider/presentation/controllers/get_rider_detail_controller.dart';

enum AccountFormRole { profile, admin, rider }

class AccountRoleFormPage extends ConsumerStatefulWidget {
  const AccountRoleFormPage({super.key, required this.role});

  final AccountFormRole role;

  @override
  ConsumerState<AccountRoleFormPage> createState() =>
      _AccountRoleFormPageState();
}

class _AccountRoleFormPageState extends ConsumerState<AccountRoleFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _studentIdController;
  late final TextEditingController _facultyController;
  late final TextEditingController _departmentController;
  String? _adminImagePath;
  String? _adminOriginalImagePath;
  bool _hasSeededAdmin = false;
  bool _isSavingAdmin = false;
  String? _riderImagePath;
  String? _riderOriginalImagePath;
  bool _hasSeededRider = false;
  bool _isUploadingRiderImage = false;

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController();
    _lastNameController = TextEditingController();
    _phoneController = TextEditingController();
    _studentIdController = TextEditingController();
    _facultyController = TextEditingController();
    _departmentController = TextEditingController();

    if (widget.role == AccountFormRole.rider) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(getRiderDetailControllerProvider.notifier).loadRiderDetail();
      });
    }
    if (widget.role == AccountFormRole.admin) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(getAdminInfoControllerProvider.notifier).loadAdminInfo();
      });
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _studentIdController.dispose();
    _facultyController.dispose();
    _departmentController.dispose();
    super.dispose();
  }

  String _titleForRole(AccountFormRole role) {
    switch (role) {
      case AccountFormRole.profile:
        return 'แก้ไขโปรไฟล์';
      case AccountFormRole.admin:
        return 'แก้ไขบัญชีแอดมิน';
      case AccountFormRole.rider:
        return 'แก้ไขบัญชีไรเดอร์';
    }
  }

  String _submitLabelForRole(AccountFormRole role) {
    switch (role) {
      case AccountFormRole.profile:
        return 'บันทึกโปรไฟล์';
      case AccountFormRole.admin:
        return 'บันทึกข้อมูลแอดมิน';
      case AccountFormRole.rider:
        return 'บันทึกรูปภาพ';
    }
  }

  void _seedRiderFields({
    required String firstName,
    required String lastName,
    required String studentId,
    required String faculty,
    required String department,
    String? imageUrl,
  }) {
    if (_hasSeededRider) return;
    _firstNameController.text = firstName;
    _lastNameController.text = lastName;
    _studentIdController.text = studentId;
    _facultyController.text = faculty;
    _departmentController.text = department;
    _riderImagePath = imageUrl;
    _riderOriginalImagePath = imageUrl;
    _hasSeededRider = true;
  }

  Future<void> _saveRiderImage() async {
    if (_isUploadingRiderImage) return;

    final hasUploadChange = isDeviceLocalImagePath(_riderImagePath);
    final shouldDeleteRemoteImage =
        (_riderImagePath == null || _riderImagePath!.trim().isEmpty) &&
        (_riderOriginalImagePath != null &&
            _riderOriginalImagePath!.trim().isNotEmpty);

    if (!hasUploadChange && !shouldDeleteRemoteImage) {
      TopSnackBar.showError(context, 'ไม่มีการเปลี่ยนแปลง');
      return;
    }

    setState(() => _isUploadingRiderImage = true);
    try {
      if (hasUploadChange) {
        final filePath = deviceLocalImagePathForFile(_riderImagePath!);
        final uploadResult = await sl<RiderRepository>().uploadRiderImage(
          filePath: filePath,
        );
        if (uploadResult.isFailure) {
          if (!mounted) return;
          TopSnackBar.showError(context, uploadResult.failure.userMessage);
          return;
        }
      }

      if (shouldDeleteRemoteImage) {
        final deleteResult = await sl<RiderRepository>().deleteRiderImage();
        if (deleteResult.isFailure) {
          if (!mounted) return;
          TopSnackBar.showError(context, deleteResult.failure.userMessage);
          return;
        }
      }

      await refreshAllRoleInfos(ref);

      if (!mounted) return;
      TopSnackBar.showSuccess(context, 'อัปเดตรูปโปรไฟล์สำเร็จ');
      context.pop();
    } finally {
      if (mounted) setState(() => _isUploadingRiderImage = false);
    }
  }

  Future<void> _saveAdminForm() async {
    if (_isSavingAdmin) return;
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    final hasImageChange = isDeviceLocalImagePath(_adminImagePath);
    final shouldDeleteAdminImage =
        (_adminImagePath == null || _adminImagePath!.trim().isEmpty) &&
        (_adminOriginalImagePath != null &&
            _adminOriginalImagePath!.trim().isNotEmpty);

    setState(() => _isSavingAdmin = true);
    try {
      final updateInfoResult = await sl<AdminRepository>().updateAdminInfo(
        firstName: firstName,
        lastName: lastName,
      );
      if (updateInfoResult.isFailure) {
        if (!mounted) return;
        TopSnackBar.showError(context, updateInfoResult.failure.userMessage);
        return;
      }

      String? uploadWarning;
      if (hasImageChange) {
        final uploadImageResult = await sl<AdminRepository>().uploadAdminImage(
          filePath: deviceLocalImagePathForFile(_adminImagePath!),
        );
        if (uploadImageResult.isFailure) {
          uploadWarning = uploadImageResult.failure.userMessage;
        }
      }

      if (shouldDeleteAdminImage) {
        final deleteResult = await sl<AdminRepository>().deleteAdminImage();
        if (deleteResult.isFailure) {
          if (!mounted) return;
          TopSnackBar.showError(context, deleteResult.failure.userMessage);
          return;
        }
      }

      await refreshAllRoleInfos(ref);

      if (!mounted) return;
      if (uploadWarning != null) {
        TopSnackBar.showError(
          context,
          'บันทึกข้อมูลสำเร็จ แต่อัปโหลดรูปไม่สำเร็จ: $uploadWarning',
        );
      } else {
        TopSnackBar.showSuccess(context, 'บันทึกข้อมูลแอดมินสำเร็จ');
        context.pop();
      }
    } finally {
      if (mounted) setState(() => _isSavingAdmin = false);
    }
  }

  Widget _buildReadOnlyField({required TextEditingController controller}) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: TextFormField(
        controller: controller,
        enabled: false,
        decoration: const InputDecoration(),
      ),
    );
  }

  Widget _buildRiderForm() {
    final riderState = ref.watch(getRiderDetailControllerProvider);

    return riderState.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text('Error: $error')),
      data: (rider) {
        if (rider == null) {
          return const Center(child: Text('ไม่พบข้อมูลไรเดอร์'));
        }

        _seedRiderFields(
          firstName: rider.firstName,
          lastName: rider.lastName,
          studentId: rider.studentId,
          faculty: rider.faculty,
          department: rider.department,
          imageUrl: rider.profileImageUrl,
        );

        return ListView(
          padding: EdgeInsets.all(16.w),
          children: [
            ResolvedMediaImagePickerWidget(
              label: null,
              imagePath: _riderImagePath,
              shape: BoxShape.circle,
              size: 120.w,
              placeholderText: 'แตะเพื่อเลือกรูป',
              onImagePicked: (path) => setState(() => _riderImagePath = path),
              onImageRemoved: () => setState(() => _riderImagePath = null),
              emptyPlaceholderBuilder: (context) {
                final theme = Theme.of(context);
                return AppCircleAvatar(
                  displayName: rider.riderFullName,
                  imageUrl: null,
                  radius: 60.w,
                  textStyle: theme.textTheme.bodySmall,
                );
              },
            ),
            SizedBox(height: 20.h),
            _buildReadOnlyField(controller: _firstNameController),
            _buildReadOnlyField(controller: _lastNameController),
            _buildReadOnlyField(controller: _studentIdController),
            _buildReadOnlyField(controller: _facultyController),
            _buildReadOnlyField(controller: _departmentController),
            SizedBox(height: 20.h),
            ElevatedButton(
              onPressed: _isUploadingRiderImage ? null : _saveRiderImage,
              child: _isUploadingRiderImage
                  ? SizedBox(
                      width: 20.w,
                      height: 20.w,
                      child: const CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(_submitLabelForRole(widget.role)),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDefaultForm() {
    final submitLabel = _submitLabelForRole(widget.role);
    return Form(
      key: _formKey,
      child: ListView(
        padding: EdgeInsets.all(16.w),
        children: [
          TextFormField(
            controller: _firstNameController,
            decoration: const InputDecoration(labelText: 'ชื่อ'),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'กรุณากรอกชื่อ';
              }
              return null;
            },
          ),
          SizedBox(height: 12.h),
          TextFormField(
            controller: _lastNameController,
            decoration: const InputDecoration(labelText: 'นามสกุล'),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'กรุณากรอกนามสกุล';
              }
              return null;
            },
          ),
          SizedBox(height: 12.h),
          TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'เบอร์โทรศัพท์'),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'กรุณากรอกเบอร์โทรศัพท์';
              }
              return null;
            },
          ),
          SizedBox(height: 20.h),
          ElevatedButton(
            onPressed: () {
              if (!(_formKey.currentState?.validate() ?? false)) {
                return;
              }
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('บันทึกข้อมูลสำเร็จ')),
              );
              Navigator.of(context).maybePop();
            },
            child: Text(submitLabel),
          ),
        ],
      ),
    );
  }

  Widget _buildAdminForm() {
    final adminState = ref.watch(getAdminInfoControllerProvider);
    final submitLabel = _submitLabelForRole(widget.role);
    return adminState.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text('Error: $error')),
      data: (admin) {
        if (admin == null) {
          return const Center(child: Text('ไม่พบข้อมูลผู้ดูแลระบบ'));
        }
        if (!_hasSeededAdmin) {
          _firstNameController.text = admin.firstName;
          _lastNameController.text = admin.lastName;
          _adminImagePath = admin.profileImageUrl;
          _adminOriginalImagePath = admin.profileImageUrl;
          _hasSeededAdmin = true;
        }

        return Form(
          key: _formKey,
          child: ListView(
            padding: EdgeInsets.all(16.w),
            children: [
              ResolvedMediaImagePickerWidget(
                label: null,
                imagePath: _adminImagePath,
                shape: BoxShape.circle,
                size: 120.w,
                placeholderText: 'แตะเพื่อเลือกรูป',
                onImagePicked: (path) => setState(() => _adminImagePath = path),
                onImageRemoved: () => setState(() => _adminImagePath = null),
              ),
              SizedBox(height: 20.h),
              TextFormField(
                controller: _firstNameController,
                decoration: const InputDecoration(),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'กรุณากรอกชื่อ';
                  }
                  return null;
                },
              ),
              SizedBox(height: 12.h),
              TextFormField(
                controller: _lastNameController,
                decoration: const InputDecoration(),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'กรุณากรอกนามสกุล';
                  }
                  return null;
                },
              ),
              SizedBox(height: 20.h),
              ElevatedButton(
                onPressed: _isSavingAdmin ? null : _saveAdminForm,
                child: _isSavingAdmin
                    ? SizedBox(
                        width: 20.w,
                        height: 20.w,
                        child: const CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(submitLabel),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = _titleForRole(widget.role);

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: widget.role == AccountFormRole.rider
            ? _buildRiderForm()
            : (widget.role == AccountFormRole.admin
                  ? _buildAdminForm()
                  : _buildDefaultForm()),
      ),
    );
  }
}
