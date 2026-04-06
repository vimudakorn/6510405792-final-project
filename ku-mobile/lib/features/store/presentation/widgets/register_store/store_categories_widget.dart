import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/features/store/presentation/providers/store_categories_provider.dart';

/// Store category chips from GET /store-category (register / edit store).
class StoreCategoriesWidget extends ConsumerWidget {
  const StoreCategoriesWidget({
    super.key,
    required this.selectedCategories,
    required this.onCategoriesChanged,
  });

  final List<int> selectedCategories;
  final ValueChanged<List<int>> onCategoriesChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(storeCategoriesProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'หมวดหมู่ร้าน',
          style: AppText.h6(context).copyWith(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 12.h),
        categoriesAsync.when(
          data: (categories) {
            if (categories.isEmpty) {
              return Text('ไม่พบหมวดหมู่', style: AppText.bodyMedium(context));
            }
            return Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: categories.map((category) {
                final categoryId = category.storeCategoryId;
                final isSelected = selectedCategories.contains(categoryId);

                return FilterChip(
                  label: Text(category.storeCategoryName),
                  selected: isSelected,
                  onSelected: (selected) {
                    final next = List<int>.from(selectedCategories);
                    if (selected) {
                      if (!next.contains(categoryId)) {
                        next.add(categoryId);
                      }
                    } else {
                      next.remove(categoryId);
                    }
                    onCategoriesChanged(next);
                  },
                  selectedColor: Theme.of(
                    context,
                  ).primaryColor.withOpacity(0.2),
                  checkmarkColor: Theme.of(context).primaryColor,
                );
              }).toList(),
            );
          },
          loading: () => Padding(
            padding: EdgeInsets.symmetric(vertical: 8.h),
            child: Center(
              child: SizedBox(
                width: 28.w,
                height: 28.w,
                child: const CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          ),
          error: (_, _) =>
              Text('โหลดหมวดหมู่ไม่สำเร็จ', style: AppText.bodyMedium(context)),
        ),
      ],
    );
  }
}
