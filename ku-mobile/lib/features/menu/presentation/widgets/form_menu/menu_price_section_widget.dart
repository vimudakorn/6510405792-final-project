import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:reactive_forms/reactive_forms.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/utils/currency_utils.dart';
import 'package:mobile_app/core/widget/form_icon_widget.dart';

class MenuPriceSectionWidget extends StatelessWidget {
  final FormGroup form;
  final double Function() calculateSalePrice;
  final VoidCallback onPriceChanged;

  const MenuPriceSectionWidget({
    super.key,
    required this.form,
    required this.calculateSalePrice,
    required this.onPriceChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Price and Discount Row
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: FormIconWidget(
                formControlName: 'menuPrice',
                label: 'ราคา (฿) *',
                showLabelAbove: true,
                labelAbove: 'ราคา',
                isRequired: true,
                keyboardType: TextInputType.number,
                validationMessages: {
                  'required': (error) => 'กรุณากรอกราคา',
                  'min': (error) => 'ราคาต้องมากกว่า 0',
                },
                onChanged: (control) {
                  // Trigger discount validation
                  form.control('menuDiscount').updateValueAndValidity();
                  onPriceChanged();
                },
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: FormIconWidget(
                formControlName: 'menuDiscount',
                label: 'ส่วนลด (฿)',
                showLabelAbove: true,
                labelAbove: 'ส่วนลด',
                keyboardType: TextInputType.number,
                validationMessages: {
                  'required': (error) => 'กรุณากรอกส่วนลด',
                  'min': (error) => 'ส่วนลดต้องมากกว่าหรือเท่ากับ 0',
                  'max': (error) => 'ส่วนลดต้องไม่เกินราคา',
                },
                onChanged: (control) {
                  onPriceChanged();
                },
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),

        // Sale Price Display
        if (form.control('menuPrice').value != null &&
            form.control('menuPrice').value.toString().isNotEmpty)
          Text(
            'ราคาขาย: ${formatCurrency(calculateSalePrice())}',
            style: AppText.bodySmall(context).copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        SizedBox(height: 16.h),
      ],
    );
  }
}

