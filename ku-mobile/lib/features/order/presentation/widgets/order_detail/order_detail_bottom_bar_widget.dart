import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';
import 'package:mobile_app/features/order/presentation/utils/order_reorder_helper.dart';

/// Bottom bar: same style as CheckoutFixedOrderButtonWidget, text "Reorder"
class OrderDetailBottomBarWidget extends ConsumerStatefulWidget {
  final Order order;

  const OrderDetailBottomBarWidget({super.key, required this.order});

  @override
  ConsumerState<OrderDetailBottomBarWidget> createState() =>
      _OrderDetailBottomBarWidgetState();
}

class _OrderDetailBottomBarWidgetState
    extends ConsumerState<OrderDetailBottomBarWidget> {
  bool _isReordering = false;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 8.h),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 1,
              offset: const Offset(0, 0),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: _isReordering ? null : _onReorderPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.white,
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.r),
            ),
            elevation: 0,
          ),
          child: _isReordering
              ? SizedBox(
                  width: 22.w,
                  height: 22.w,
                  child: const CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: AppColors.white,
                  ),
                )
              : Text(
                  'สั่งอีกครั้ง',
                  style: AppText.button(
                    AppColors.white,
                  ).copyWith(fontWeight: FontWeight.bold, fontSize: 16.sp),
                ),
        ),
      ),
    );
  }

  Future<void> _onReorderPressed() async {
    if (_isReordering) return;
    setState(() => _isReordering = true);
    try {
      final result = await OrderReorderHelper.reorder(
        context: context,
        ref: ref,
        order: widget.order,
      );
      if (!mounted) return;
      final shouldShowMessage =
          result.status != OrderReorderStatus.successAll &&
          result.status != OrderReorderStatus.successPartial;
      if (shouldShowMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.message),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isReordering = false);
      }
    }
  }
}
