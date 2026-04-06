import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/features/menu/presentation/pages/form_menu_page.dart';

class AttributeCardWidget extends StatelessWidget {
  final AttributeFormData attribute;
  final VoidCallback onTap;

  const AttributeCardWidget({
    super.key,
    required this.attribute,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 24.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!, width: 1),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: EdgeInsets.all(8.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          attribute.topic.isEmpty
                              ? 'ชื่อตัวเลือก'
                              : attribute.topic,
                          style: AppText.bodyLarge(context).copyWith(
                            fontWeight: FontWeight.w600,
                            color: attribute.topic.isEmpty
                                ? Colors.grey[400]
                                : null,
                          ),
                        ),
                        SizedBox(height: 8.h),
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
                            style: AppText.bodySmall(context).copyWith(
                              color: AppColors.secondaryTextLight,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: Colors.grey[400],
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              Text(
                'หัวข้อย่อย: ${attribute.attributeValues.length} รายการ',
                style: AppText.bodySmall(
                  context,
                ).copyWith(color: AppColors.secondaryTextLight),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

