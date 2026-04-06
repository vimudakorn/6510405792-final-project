import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/widget/form_icon_widget.dart';

class MenuFormFieldsSectionWidget extends StatelessWidget {
  const MenuFormFieldsSectionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Text(
          'ข้อมูลเมนู',
          style: AppText.h5(
            context,
          ).copyWith(fontWeight: FontWeight.w900),
        ),
        SizedBox(height: 24.h),

        // Menu Name
        FormIconWidget(
          formControlName: 'menuName',
          label: 'ชื่อเมนู *',
          showLabelAbove: true,
          labelAbove: 'ชื่อเมนู',
          isRequired: true,
          validationMessages: {
            'required': (error) => 'กรุณากรอกชื่อเมนู',
          },
        ),
        SizedBox(height: 16.h),

        // Menu Description
        FormIconWidget(
          formControlName: 'menuDescription',
          label: 'คำอธิบาย',
          showLabelAbove: true,
          labelAbove: 'คำอธิบาย',
          maxLines: 3,
        ),
        SizedBox(height: 16.h),

        // Menu Topic
        FormIconWidget(
          formControlName: 'menuTopic',
          label: 'หมวดหมู่/หัวข้อ *',
          showLabelAbove: true,
          labelAbove: 'หมวดหมู่/หัวข้อ',
          isRequired: true,
          hintText: 'เช่น อาหารจานหลัก, เครื่องดื่ม',
          validationMessages: {
            'required': (error) => 'กรุณากรอกหมวดหมู่',
          },
        ),
      ],
    );
  }
}

