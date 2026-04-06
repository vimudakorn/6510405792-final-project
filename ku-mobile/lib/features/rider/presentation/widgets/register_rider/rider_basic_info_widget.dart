import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/utils/validation_messages.dart';
import '../../../../../core/widget/form_icon_widget.dart';
import '../../../../../core/widget/form_select_field_widget.dart';

/// Form section for rider registration: first name, last name, student ID,
/// faculty, department. Use inside [ReactiveForm]; parent must provide
/// FormGroup with controls: firstName, lastName, studentId.
class RiderBasicInfoWidget extends StatelessWidget {
  const RiderBasicInfoWidget({
    super.key,
    required this.selectedFaculty,
    required this.selectedDepartment,
    required this.onFacultyTap,
    required this.onDepartmentTap,
  });

  final String? selectedFaculty;
  final String? selectedDepartment;
  final VoidCallback onFacultyTap;
  final VoidCallback onDepartmentTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FormIconWidget(
          formControlName: 'firstName',
          label: 'ชื่อจริง',
          labelAbove: 'ชื่อ',
          showLabelAbove: true,
          hintText: 'ชื่อจริง',
          validationMessages: ValidationMessages.required(
            fieldLabel: 'ชื่อ',
          ),
        ),
        SizedBox(height: 20.h),
        FormIconWidget(
          formControlName: 'lastName',
          label: 'นามสกุล',
          labelAbove: 'นามสกุล',
          showLabelAbove: true,
          hintText: 'นามสกุล',
          validationMessages: ValidationMessages.required(
            fieldLabel: 'นามสกุล',
          ),
        ),
        SizedBox(height: 20.h),
        FormIconWidget(
          formControlName: 'studentId',
          label: 'รหัสนักศึกษา',
          labelAbove: 'รหัสนักศึกษา',
          showLabelAbove: true,
          hintText: 'รหัสนักศึกษา',
          validationMessages: ValidationMessages.required(
            fieldLabel: 'รหัสนักศึกษา',
          ),
        ),
        SizedBox(height: 20.h),
        FormSelectFieldWidget(
          label: 'คณะ',
          value: selectedFaculty,
          hint: 'เลือกคณะ',
          onTap: onFacultyTap,
        ),
        SizedBox(height: 20.h),
        FormSelectFieldWidget(
          label: 'ภาค/สาขา',
          value: selectedDepartment,
          hint: selectedFaculty == null
              ? 'กรุณาเลือกคณะ'
              : 'เลือกภาค/สาขา',
          onTap: onDepartmentTap,
          enabled: selectedFaculty != null,
        ),
      ],
    );
  }
}
