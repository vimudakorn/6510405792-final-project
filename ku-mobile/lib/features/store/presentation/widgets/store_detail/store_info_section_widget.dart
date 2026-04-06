import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/features/store/domain/entities/store.dart';
import 'package:mobile_app/features/store/presentation/widgets/store_detail/store_info_row_widget.dart';

class StoreInfoSectionWidget extends StatelessWidget {
  final Store store;

  const StoreInfoSectionWidget({
    super.key,
    required this.store,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: BoxDecoration(color: Colors.transparent),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with Edit button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ข้อมูลร้านค้า',
                style: AppText.h6(
                  context,
                ).copyWith(fontWeight: FontWeight.bold),
              ),
              TextButton(
                onPressed: () {
                  context.push('/store/edit');
                },
                child: Text(
                  'แก้ไข',
                  style: AppText.bodyMedium(
                    context,
                  ).copyWith(color: AppColors.primary),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),

          // Store Name
          StoreInfoRowWidget(
            label: 'ชื่อร้าน',
            value: store.storeName,
          ),
          SizedBox(height: 8.h),

          // Store Categories
          if (store.storeCategories.isNotEmpty) ...[
            StoreInfoRowWidget(
              label: 'หมวดหมู่',
              value: store.storeCategories.map((c) => c.storeCategoryName).join(', '),
            ),
          ],
        ],
      ),
    );
  }
}

