import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/features/order/presentation/controllers/new_orders_controller.dart';
import 'package:mobile_app/features/order/presentation/widgets/store_order/new_order_card_widget.dart';

class NewOrdersCarouselWidget extends ConsumerWidget {
  const NewOrdersCarouselWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final newOrdersState = ref.watch(newOrdersControllerProvider);
    const double horizontalPadding = 16.0;

    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title - only show when there are orders with animation
        AnimatedSize(
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOutCubic,
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 400),
            opacity: newOrdersState.when(
              data: (orders) => orders.isEmpty ? 0.0 : 1.0,
              loading: () => 0.0,
              error: (_, __) => 0.0,
            ),
            child: newOrdersState.when(
              data: (orders) {
                if (orders.isEmpty) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(
                    left: horizontalPadding,
                    bottom: 0.0,
                  ),
                  child: Text(
                    'คำสั่งซื้อใหม่',
                    style: AppText.h6(context).copyWith(
                      color: AppColors.primaryTextLight,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              },
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ),
        ),
        // Horizontal Scroll View with snap behavior
        AnimatedSize(
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOutCubic,
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 400),
            opacity: newOrdersState.when(
              data: (orders) => orders.isEmpty ? 0.0 : 1.0,
              loading: () => 0.0,
              error: (_, __) => 1.0,
            ),
            child: newOrdersState.when(
              data: (orders) {
                if (orders.isEmpty) {
                  return const SizedBox.shrink();
                }

                return SizedBox(
                  height: 120.h, // Minimum height for PageView
                  child: PageView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: orders.length,
                    itemBuilder: (context, index) {
                      final order = orders[index];
                      return Center(child: NewOrderCardWidget(order: order));
                    },
                  ),
                );
              },
              loading: () => const SizedBox.shrink(), // Hide during loading
              error: (error, stackTrace) => Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: AppColors.error,
                        size: 32.sp,
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        'เกิดข้อผิดพลาด',
                        style: AppText.bodyMedium(
                          context,
                        ).copyWith(color: AppText.secondaryTextColor(context)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
