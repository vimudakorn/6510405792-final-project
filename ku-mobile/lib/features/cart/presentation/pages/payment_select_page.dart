import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/types/payment_type.dart';

/// Page for selecting payment method
/// Receives cartId and selectedPaymentType from route parameters
class PaymentSelectPage extends ConsumerStatefulWidget {
  final String cartId;
  final PaymentType? selectedPaymentType;

  const PaymentSelectPage({
    super.key,
    required this.cartId,
    this.selectedPaymentType,
  });

  @override
  ConsumerState<PaymentSelectPage> createState() => _PaymentSelectPageState();
}

class _PaymentSelectPageState extends ConsumerState<PaymentSelectPage> {
  PaymentType? _selectedPaymentType;

  @override
  void initState() {
    super.initState();
    _selectedPaymentType = widget.selectedPaymentType;
  }

  String _getPaymentLabel(PaymentType paymentType) {
    switch (paymentType) {
      case PaymentType.cash:
        return 'เงินสด';
      case PaymentType.promptPay:
        return 'QR พร้อมเพย์';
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

  void _handlePaymentSelection(PaymentType paymentType) {
    setState(() {
      _selectedPaymentType = paymentType;
    });
    // Pop back with selected payment type
    context.pop(_selectedPaymentType);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'วิธีการชำระเงิน',
          style: AppText.h6(context).copyWith(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
      ),
      body: ListView(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        children: [
          ...PaymentType.values.map((paymentType) {
            final isSelected = _selectedPaymentType == paymentType;
            return _buildPaymentMethodItem(
              paymentType: paymentType,
              label: _getPaymentLabel(paymentType),
              icon: _getPaymentIcon(paymentType),
              isSelected: isSelected,
              isDark: isDark,
            );
          }),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodItem({
    required PaymentType paymentType,
    required String label,
    required IconData icon,
    required bool isSelected,
    required bool isDark,
  }) {
    return Column(
      children: [
        InkWell(
          onTap: () => _handlePaymentSelection(paymentType),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 16.h),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: isSelected
                      ? AppColors.primary
                      : AppText.secondaryTextColor(context),
                  size: 24.sp,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    label,
                    style: AppText.bodyMedium(context).copyWith(
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.normal,
                      color: isSelected
                          ? AppColors.primary
                          : AppText.primaryTextColor(context),
                    ),
                  ),
                ),
                if (isSelected)
                  Icon(
                    Icons.check_circle,
                    color: AppColors.primary,
                    size: 18.sp,
                  ),
              ],
            ),
          ),
        ),
        Divider(
          height: 1,
          thickness: 1,
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ],
    );
  }
}
