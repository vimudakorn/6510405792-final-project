import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/widget/form_icon_widget.dart';
import 'package:mobile_app/features/menu/presentation/pages/form_menu_page.dart';

class FormMenuAttributeValueItemWidget extends StatelessWidget {
  final AttributeValueFormData value;
  final int attributeIndex;
  final int valueIndex;
  final void Function(AttributeValueFormData) onChanged;
  final VoidCallback onDelete;

  const FormMenuAttributeValueItemWidget({
    super.key,
    required this.value,
    required this.attributeIndex,
    required this.valueIndex,
    required this.onChanged,
    required this.onDelete,
  });

  String _getControlName() {
    return 'attr_${attributeIndex}_value_${valueIndex}_topic';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      child: Row(
        children: [
          Expanded(
            child: FormIconWidget(
              formControlName: _getControlName(),
              label: 'ชื่อตัวเลือกย่อย',
              showLabelAbove: false,
              hintText: 'ชื่อตัวเลือกย่อย',
              onChanged: (control) {
                final text = control.value as String? ?? '';
                onChanged(
                  AttributeValueFormData(
                    attributeValueId: value.attributeValueId,
                    topic: text,
                    price: value.price,
                  ),
                );
              },
            ),
          ),
          SizedBox(width: 12.w),
          GestureDetector(
            onTap: onDelete,
            child: Container(
              width: 32.w,
              height: 32.h,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'X',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

