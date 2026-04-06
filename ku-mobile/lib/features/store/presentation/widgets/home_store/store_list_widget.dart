import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/providers/store_provider.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/features/store/presentation/widgets/home_store/store_card_widget.dart';

class StoreListWidget extends ConsumerWidget {
  const StoreListWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storeState = ref.watch(storeControllerProvider);

    return SliverPadding(
      padding: EdgeInsets.only(top: 0),
      sliver: storeState.when(
        data: (state) {
          final stores = state.stores;
          if (stores.isEmpty) {
            return SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(32.h),
                child: Center(
                  child: Text(
                    'ไม่พบร้านค้า',
                    style: AppText.bodyMedium(
                      context,
                    ).copyWith(color: AppText.secondaryTextColor(context)),
                  ),
                ),
              ),
            );
          }

          return SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                if (index == stores.length) {
                  return state.isLoadingMore
                      ? Padding(
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        )
                      : const SizedBox.shrink();
                }
                final store = stores[index];
                final isLastRecord = index == stores.length - 1;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    StoreCardWidget(store: store),
                    if (!isLastRecord)
                      Divider(
                        height: 1,
                        thickness: 1,
                        color: Theme.of(context).brightness == Brightness.dark
                            ? AppColors.borderDark
                            : AppColors.borderLight,
                      ),
                  ],
                );
              },
              childCount:
                  stores.length +
                  (state.hasMore || state.isLoadingMore ? 1 : 0),
            ),
          );
        },
        loading: () => SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) => const StoreCardWidget(),
            childCount: 5,
          ),
        ),
        error: (error, stackTrace) => SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.all(32.h),
            child: Center(
              child: Column(
                children: [
                  Icon(
                    Icons.error_outline,
                    color: AppColors.error,
                    size: 48.sp,
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    'เกิดข้อผิดพลาด: $error',
                    style: AppText.bodyMedium(
                      context,
                    ).copyWith(color: AppColors.error),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
