import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/widget/form_icon_widget.dart';
import 'package:mobile_app/core/widget/form_switch_widget.dart';

class MenuSaleStatusWidget extends StatelessWidget {
  final bool isSale;
  final Function(bool) onChanged;

  const MenuSaleStatusWidget({
    super.key,
    required this.isSale,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Is Sale Switch
        FormSwitchWidget(
          label: 'สถานะการขาย',
          value: isSale,
          onChanged: onChanged,
          activeLabel: 'ลงขาย',
          inactiveLabel: 'ไม่ลงขาย',
        ),
        SizedBox(height: 16.h),

        // Menu Stock
        FormIconWidget(
          formControlName: 'menuStock',
          label: 'จำนวนสต็อก',
          showLabelAbove: true,
          labelAbove: 'จำนวนสต็อก',
          keyboardType: TextInputType.number,
          hintText: 'ไม่บังคับ',
        ),
      ],
    );
  }
}

