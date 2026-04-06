import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/widget/app_circle_avatar.dart';
import 'package:mobile_app/features/admin/domain/entities/admin_directory_item.dart';
import 'package:mobile_app/features/admin/presentation/controllers/admin_report_controller.dart';

class AdminReportPage extends ConsumerStatefulWidget {
  const AdminReportPage({super.key});

  @override
  ConsumerState<AdminReportPage> createState() => _AdminReportPageState();
}

class _AdminReportPageState extends ConsumerState<AdminReportPage> {
  final Set<String> _verifyingKeys = <String>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(adminReportControllerProvider.notifier).loadUnverifiedReport();
    });
  }

  Widget _buildSection({
    required BuildContext context,
    required String title,
    required List<AdminDirectoryItem> items,
    required String emptyText,
    required IconData icon,
    required Future<void> Function(AdminDirectoryItem item) onVerify,
    required String verifyButtonText,
  }) {
    final sectionBg = Theme.of(context).brightness == Brightness.dark
        ? Colors.white.withValues(alpha: 0.03)
        : Colors.black.withValues(alpha: 0.02);

    return Container(
      margin: EdgeInsets.fromLTRB(12.w, 0, 12.w, 14.h),
      decoration: BoxDecoration(
        color: sectionBg,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(14.w, 12.h, 14.w, 8.h),
            child: Row(
              children: [
                Icon(icon, size: 20.sp, color: Theme.of(context).primaryColor),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    title,
                    style: AppText.bodyLarge(
                      context,
                    ).copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).primaryColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999.r),
                  ),
                  child: Text(
                    '${items.length}',
                    style: AppText.bodySmall(context).copyWith(
                      color: Theme.of(context).primaryColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (items.isEmpty)
            Padding(
              padding: EdgeInsets.fromLTRB(14.w, 10.h, 14.w, 16.h),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    size: 18.sp,
                    color: Colors.green,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      emptyText,
                      style: AppText.bodyMedium(
                        context,
                      ).copyWith(color: AppText.secondaryTextColor(context)),
                    ),
                  ),
                ],
              ),
            )
          else
            ...List.generate(items.length, (index) {
              final item = items[index];
              final isLast = index == items.length - 1;
              return Column(
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 10.h,
                    ),
                    child: Row(
                      children: [
                        AppCircleAvatar(
                          displayName: item.displayName,
                          imageUrl: item.avatarUrl,
                          radius: 20.r,
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.displayName,
                                style: AppText.bodyLarge(
                                  context,
                                ).copyWith(fontWeight: FontWeight.w600),
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                item.secondaryText,
                                style: AppText.bodyMedium(context).copyWith(
                                  color: AppText.secondaryTextColor(context),
                                ),
                              ),
                              if (item.metadata != null &&
                                  item.metadata!.trim().isNotEmpty) ...[
                                SizedBox(height: 2.h),
                                Text(
                                  item.metadata!,
                                  style: AppText.bodySmall(context).copyWith(
                                    color: AppText.secondaryTextColor(context),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ],
                          ),
                        ),
                        SizedBox(width: 10.w),
                        SizedBox(
                          height: 34.h,
                          child: OutlinedButton(
                            onPressed: _verifyingKeys.contains(item.id)
                                ? null
                                : () => onVerify(item),
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.symmetric(horizontal: 10.w),
                            ),
                            child: _verifyingKeys.contains(item.id)
                                ? SizedBox(
                                    width: 14.w,
                                    height: 14.w,
                                    child: const CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(
                                    verifyButtonText,
                                    style: AppText.bodySmall(
                                      context,
                                    ).copyWith(fontWeight: FontWeight.w600),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!isLast)
                    Divider(
                      height: 1,
                      thickness: 1,
                      indent: 14.w,
                      endIndent: 14.w,
                      color: Theme.of(
                        context,
                      ).dividerColor.withValues(alpha: 0.15),
                    ),
                ],
              );
            }),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reportState = ref.watch(adminReportControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Text(
            'รายงาน',
            style: AppText.h5(context).copyWith(fontWeight: FontWeight.bold),
          ),
        ),
      ),
      body: reportState.when(
        loading: () => Center(
          child: Padding(
            padding: EdgeInsets.all(24.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                SizedBox(height: 12.h),
                Text(
                  'กำลังโหลดรายงานการยืนยันตัวตน...',
                  style: AppText.bodyMedium(context),
                ),
              ],
            ),
          ),
        ),
        error: (error, _) => Center(
          child: Padding(
            padding: EdgeInsets.all(24.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline, size: 46.sp, color: Colors.redAccent),
                SizedBox(height: 10.h),
                Text('โหลดรายงานไม่สำเร็จ', style: AppText.bodyMedium(context)),
                SizedBox(height: 6.h),
                Text(
                  '$error',
                  textAlign: TextAlign.center,
                  style: AppText.bodySmall(
                    context,
                  ).copyWith(color: AppText.secondaryTextColor(context)),
                ),
                SizedBox(height: 12.h),
                ElevatedButton(
                  onPressed: () {
                    ref
                        .read(adminReportControllerProvider.notifier)
                        .loadUnverifiedReport();
                  },
                  child: const Text('ลองอีกครั้ง'),
                ),
              ],
            ),
          ),
        ),
        data: (state) => RefreshIndicator(
          onRefresh: () async {
            await ref
                .read(adminReportControllerProvider.notifier)
                .loadUnverifiedReport();
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.only(top: 12.h, bottom: 24.h),
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
                child: Text(
                  'รายการที่ยังไม่ยืนยันตัวตน',
                  style: AppText.bodyMedium(
                    context,
                  ).copyWith(color: AppText.secondaryTextColor(context)),
                ),
              ),
              _buildSection(
                context: context,
                title: 'ร้านค้าที่ยังไม่ยืนยันตัวตน',
                items: state.unverifiedStores,
                emptyText: 'ไม่มีร้านค้าที่รอยืนยัน',
                icon: Icons.storefront_outlined,
                verifyButtonText: 'ยืนยัน',
                onVerify: (item) async {
                  setState(() => _verifyingKeys.add(item.id));
                  final success = await ref
                      .read(adminReportControllerProvider.notifier)
                      .verifyStore(storeId: item.id);
                  if (!mounted) return;
                  setState(() => _verifyingKeys.remove(item.id));
                  ScaffoldMessenger.of(this.context).showSnackBar(
                    SnackBar(
                      content: Text(
                        success
                            ? 'ยืนยันร้านค้าเรียบร้อยแล้ว'
                            : 'ยืนยันร้านค้าไม่สำเร็จ',
                      ),
                    ),
                  );
                },
              ),
              _buildSection(
                context: context,
                title: 'ไรเดอร์ที่ยังไม่ยืนยันตัวตน',
                items: state.unverifiedRiders,
                emptyText: 'ไม่มีไรเดอร์ที่รอยืนยัน',
                icon: Icons.delivery_dining_outlined,
                verifyButtonText: 'รับรอง',
                onVerify: (item) async {
                  setState(() => _verifyingKeys.add(item.id));
                  final success = await ref
                      .read(adminReportControllerProvider.notifier)
                      .verifyRider(riderId: item.id);
                  if (!mounted) return;
                  setState(() => _verifyingKeys.remove(item.id));
                  ScaffoldMessenger.of(this.context).showSnackBar(
                    SnackBar(
                      content: Text(
                        success
                            ? 'รับรองไรเดอร์เรียบร้อยแล้ว'
                            : 'รับรองไรเดอร์ไม่สำเร็จ',
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
