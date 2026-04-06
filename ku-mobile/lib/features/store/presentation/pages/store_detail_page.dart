import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/features/store/domain/entities/store.dart';
import 'package:mobile_app/features/store/presentation/controllers/user_store_controller.dart';
import 'package:mobile_app/features/store/presentation/widgets/store_detail/menu_section_widget.dart';
import 'package:mobile_app/features/store/presentation/widgets/store_detail/order_type_selector_widget.dart';
import 'package:mobile_app/features/store/presentation/widgets/store_detail/store_info_section_widget.dart';
import 'package:mobile_app/features/store/presentation/widgets/store_detail/store_status_section_widget.dart';

class StoreDetailPage extends ConsumerStatefulWidget {
  const StoreDetailPage({super.key});

  @override
  ConsumerState<StoreDetailPage> createState() => _StoreDetailPageState();
}

class _StoreDetailPageState extends ConsumerState<StoreDetailPage> {
  @override
  void initState() {
    super.initState();
    // Load store data when page is initialized
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(userStoreControllerProvider.notifier).getOwnStore();
    });
  }

  @override
  Widget build(BuildContext context) {
    final storeState = ref.watch(userStoreControllerProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.0),
          child: Text(
            'การจัดการร้านค้า',
            style: AppText.h5(context).copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        elevation: 0,
        centerTitle:
            false, // keep default, or true if you want to center (optional)
        titleSpacing:
            0, // needed so that our horizontal padding takes effect fully
        actions: [
          IconButton(
            icon: Icon(
              Icons.add_circle_outline,
              size: 24.sp,
              color: AppColors.primary,
            ),
            onPressed: () {
              context.push('/menu/create');
            },
            tooltip: 'เพิ่มเมนู',
          ),
        ],
      ),
      body: storeState.when(
        data: (store) {
          if (store == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.store_outlined,
                    size: 64.sp,
                    color: AppColors.secondaryTextLight,
                  ),
                  SizedBox(height: 16.h),
                  Text('ไม่พบข้อมูลร้านค้า', style: AppText.bodyLarge(context)),
                  SizedBox(height: 8.h),
                  Text(
                    'กรุณาลองใหม่อีกครั้ง',
                    style: AppText.bodySmall(context),
                  ),
                  SizedBox(height: 24.h),
                  ElevatedButton(
                    onPressed: () {
                      ref
                          .read(userStoreControllerProvider.notifier)
                          .getOwnStore();
                    },
                    child: const Text('โหลดข้อมูลใหม่'),
                  ),
                ],
              ),
            );
          }
          return _buildStoreContent(context, store, isDark);
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64.sp, color: AppColors.error),
              SizedBox(height: 16.h),
              Text('เกิดข้อผิดพลาด', style: AppText.bodyLarge(context)),
              SizedBox(height: 8.h),
              Text(
                error.toString(),
                style: AppText.bodySmall(context),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 24.h),
              ElevatedButton(
                onPressed: () {
                  ref.read(userStoreControllerProvider.notifier).getOwnStore();
                },
                child: const Text('ลองอีกครั้ง'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStoreContent(BuildContext context, Store store, bool isDark) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Store Status
          StoreStatusSectionWidget(store: store),

          // Delivery & Pick-up Selector
          OrderTypeSelectorWidget(store: store, isDark: isDark),

          // Store Information Section
          StoreInfoSectionWidget(store: store),

          // Menu Section
          MenuSectionWidget(isDark: isDark),
        ],
      ),
    );
  }
}
