import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:mobile_app/core/widget/form_icon_widget.dart';
import 'package:mobile_app/features/menu/presentation/pages/form_menu_page.dart';

class FormAttributeValueItemWidget extends StatelessWidget {
  final int valueIndex;
  final AttributeValueFormData value;
  final bool canDelete;
  final Function(String) onTopicChanged;
  final Function(double) onPriceChanged;
  final VoidCallback onDelete;

  const FormAttributeValueItemWidget({
    super.key,
    required this.valueIndex,
    required this.value,
    required this.canDelete,
    required this.onTopicChanged,
    required this.onPriceChanged,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: FormIconWidget(
              formControlName: 'value_${valueIndex}_topic',
              label: 'ชื่อตัวเลือกย่อย',
              showLabelAbove: false,
              hintText: 'ชื่อตัวเลือกย่อย',
              onChanged: (control) {
                final text = control.value as String? ?? '';
                onTopicChanged(text);
              },
            ),
          ),
          SizedBox(width: 12.w),
          SizedBox(
            width: 100.w,
            child: FormIconWidget(
              formControlName: 'value_${valueIndex}_price',
              label: 'ราคา (฿)',
              showLabelAbove: false,
              hintText: '0.00',
              keyboardType: TextInputType.number,
              onChanged: (control) {
                final text = control.value as String? ?? '';
                final price = double.tryParse(text) ?? 0.0;
                onPriceChanged(price);
              },
            ),
          ),
          SizedBox(width: 12.w),
          GestureDetector(
            onTap: canDelete ? onDelete : null,
            child: Icon(
              Iconsax.trash_copy,
              size: 20.sp,
              color: canDelete ? Colors.red : Colors.grey[400],
            ),
          ),
        ],
      ),
    );
  }
}

