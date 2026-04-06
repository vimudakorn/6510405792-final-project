import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/features/menu/presentation/pages/form_menu_page.dart';

class AttributeStatusDisplayWidget extends StatelessWidget {
  final AttributeFormData attribute;
  final VoidCallback onSettingsPressed;

  const AttributeStatusDisplayWidget({
    super.key,
    required this.attribute,
    required this.onSettingsPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 4.w, top: 4.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'บังคับเลือก: ${attribute.isRequired ? 'บังคับ' : 'ไม่บังคับ'}',
                  style: AppText.bodySmall(context).copyWith(
                    color: attribute.isRequired
                        ? AppColors.success
                        : AppColors.secondaryTextLight,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'เลือกได้หลายค่า: ${attribute.isMultiple ? 'เลือกได้หลายค่า' : 'เลือกได้ค่าเดียว'}',
                  style: AppText.bodySmall(context).copyWith(
                    color: attribute.isMultiple
                        ? AppColors.success
                        : AppColors.secondaryTextLight,
                  ),
                ),
                if (attribute.isMultiple) ...[
                  SizedBox(height: 2.h),
                  Text(
                    attribute.selectedCount > 0
                        ? 'จำนวนสูงสุดที่เลือกได้: ${attribute.selectedCount}'
                        : 'จำนวนสูงสุดที่เลือกได้: ไม่จำกัด',
                    style: AppText.bodySmall(
                      context,
                    ).copyWith(color: AppColors.secondaryTextLight),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: onSettingsPressed,
            tooltip: 'ตั้งค่าตัวเลือก',
          ),
        ],
      ),
    );
  }
}
