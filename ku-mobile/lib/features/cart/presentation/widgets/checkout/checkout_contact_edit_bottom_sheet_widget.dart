import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/providers/cart_provider.dart';
import 'package:mobile_app/features/cart/data/models/request/cart_update_request.dart';
import 'package:mobile_app/features/cart/domain/entities/cart.dart';

class CheckoutContactEditBottomSheetWidget extends ConsumerStatefulWidget {
  final Cart cart;
  final String cartId;

  const CheckoutContactEditBottomSheetWidget({
    super.key,
    required this.cart,
    required this.cartId,
  });

  @override
  ConsumerState<CheckoutContactEditBottomSheetWidget> createState() =>
      _CheckoutContactEditBottomSheetWidgetState();
}

class _CheckoutContactEditBottomSheetWidgetState
    extends ConsumerState<CheckoutContactEditBottomSheetWidget> {
  late final TextEditingController _contactNameController;
  late final TextEditingController _contactPhoneController;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    // Always use cart from API as source of truth
    _contactNameController = TextEditingController(
      text: widget.cart.snapshotContactName,
    );
    _contactPhoneController = TextEditingController(
      text: widget.cart.snapshotContactPhoneNumber,
    );
  }

  @override
  void dispose() {
    _contactNameController.dispose();
    _contactPhoneController.dispose();
    super.dispose();
  }

  bool _isValid() {
    final name = _contactNameController.text.trim();
    final phone = _contactPhoneController.text.trim();
    return name.isNotEmpty && phone.length == 10 && !_isUpdating;
  }

  Future<void> _handleConfirm() async {
    final cartIdInt = int.tryParse(widget.cartId);
    if (cartIdInt == null) {
      if (mounted) {
        Navigator.of(context).pop();
      }
      return;
    }

    // Set updating state and disable button
    setState(() {
      _isUpdating = true;
    });

    // Update cart with new contact info
    final request = CartUpdateRequest(
      contactName: _contactNameController.text.trim(),
      contactPhoneNumber: _contactPhoneController.text.trim(),
    );

    try {
      final success = await ref
          .read(cartByIdControllerProvider(cartIdInt).notifier)
          .updateCart(
            cartId: cartIdInt,
            request: request,
            refreshAfterUpdate:
                false, // Don't refresh to avoid loading indicator
          );

      if (success) {
        // Close bottom sheet after successful update
        // Cart state will be updated automatically by the controller
        if (mounted) {
          Navigator.of(context).pop();
        }
      } else {
        // Reset updating state on error
        setState(() {
          _isUpdating = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('ไม่สามารถอัปเดตข้อมูลติดต่อได้'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      // Reset updating state on error
      setState(() {
        _isUpdating = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('ไม่สามารถอัปเดตข้อมูลติดต่อได้: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          padding: EdgeInsets.fromLTRB(24.w, 16.h, 24.w, 24.h),
          decoration: BoxDecoration(
            color: AppColors.backgroundLight,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'ข้อมูลติดต่อ',
                    style: AppText.h5(
                      context,
                    ).copyWith(fontWeight: FontWeight.bold, fontSize: 17.sp),
                  ),
                  TextButton(
                    onPressed: _isValid() ? _handleConfirm : null,
                    child: Text(
                      'ยืนยัน',
                      style: AppText.h5(context).copyWith(
                        color: _isValid() ? AppColors.primary : Colors.grey,
                        fontWeight: FontWeight.w600,
                        fontSize: 17.sp,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              TextField(
                controller: _contactNameController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'ชื่อผู้ติดต่อ',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              TextField(
                controller: _contactPhoneController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'เบอร์โทรศัพท์',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  counterText: '',
                ),
                keyboardType: TextInputType.phone,
                maxLength: 10,
                buildCounter:
                    (
                      context, {
                      required currentLength,
                      required isFocused,
                      maxLength,
                    }) => null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
