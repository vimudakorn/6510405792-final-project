import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/features/cart/presentation/controllers/cart_controller.dart';
import 'package:mobile_app/features/cart/presentation/widgets/cart_list/cart_card_widget.dart';

class CartListWidget extends ConsumerStatefulWidget {
  final bool isEditMode;

  const CartListWidget({super.key, required this.isEditMode});

  @override
  ConsumerState<CartListWidget> createState() => _CartListWidgetState();
}

class _CartListWidgetState extends ConsumerState<CartListWidget>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required when using AutomaticKeepAliveClientMixin
    final cartState = ref.watch(cartControllerProvider);

    return cartState.when(
      data: (carts) {
        if (carts.isEmpty) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(32.h),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.shopping_cart_outlined,
                      size: 64.sp,
                      color: AppText.secondaryTextColor(context),
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      'ไม่มีรายการในตะกร้า',
                      style: AppText.bodyMedium(
                        context,
                      ).copyWith(color: AppText.secondaryTextColor(context)),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return SliverList(
          key: const ValueKey('cart_list'),
          delegate: SliverChildBuilderDelegate((context, index) {
            final cart = carts[index];
            return Column(
              children: [
                CartCardWidget(cart: cart, isEditMode: widget.isEditMode),
                Divider(
                  height: 1,
                  thickness: 1,
                  color: AppText.secondaryTextColor(context).withOpacity(0.2),
                ),
              ],
            );
          }, childCount: carts.length),
        );
      },
      loading: () {
        return SliverList(
          key: const ValueKey('cart_list_loading'),
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              return Column(
                children: [
                  CartCardWidget(isEditMode: widget.isEditMode),
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: AppText.secondaryTextColor(context).withOpacity(0.2),
                  ),
                ],
              );
            },
            childCount: 6, // Show 6 loading cards
          ),
        );
      },
      error: (error, stackTrace) {
        return SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.all(32.h),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64.sp,
                    color: AppText.secondaryTextColor(context),
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    'เกิดข้อผิดพลาดในการโหลดข้อมูล',
                    style: AppText.bodyMedium(
                      context,
                    ).copyWith(color: AppText.secondaryTextColor(context)),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    error.toString(),
                    style: AppText.bodySmall(
                      context,
                    ).copyWith(color: AppText.secondaryTextColor(context)),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
