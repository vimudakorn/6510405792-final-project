import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/types/payment_type.dart';

class CheckoutPaymentMethodDisplayCardWidget extends StatelessWidget {
  final PaymentType selectedPaymentType;
  final VoidCallback onTap;

  const CheckoutPaymentMethodDisplayCardWidget({
    super.key,
    required this.selectedPaymentType,
    required this.onTap,
  });

  String _getPaymentLabel(PaymentType paymentType) {
    switch (paymentType) {
      case PaymentType.cash:
        return 'เงินสด';
      case PaymentType.promptPay:
        return 'พร้อมเพย์';
      case PaymentType.creditCard:
        return 'บัตรเครดิต';
    }
  }

  IconData _getPaymentIcon(PaymentType paymentType) {
    switch (paymentType) {
      case PaymentType.cash:
        return Iconsax.money_recive;
      case PaymentType.promptPay:
        return Icons.qr_code;
      case PaymentType.creditCard:
        return Icons.credit_card;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ชำระเงินโดย',
          style: AppText.h6(context).copyWith(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 1.h),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8.r),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 12.h),
            child: Row(
              children: [
                Icon(
                  _getPaymentIcon(selectedPaymentType),
                  color: AppColors.primary,
                  size: 24.sp,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    _getPaymentLabel(selectedPaymentType),
                    style: AppText.bodyMedium(
                      context,
                    ).copyWith(fontWeight: FontWeight.normal),
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: AppText.primaryTextColor(context),
                  weight: 0.9,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

