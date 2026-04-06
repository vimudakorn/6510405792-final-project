import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/providers/menu_provider.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/features/store/presentation/widgets/store_detail/menu_item_widget.dart';

class MenuSectionWidget extends ConsumerStatefulWidget {
  final bool isDark;

  const MenuSectionWidget({super.key, required this.isDark});

  @override
  ConsumerState<MenuSectionWidget> createState() => _MenuSectionWidgetState();
}

class _MenuSectionWidgetState extends ConsumerState<MenuSectionWidget> {
  final Map<String, bool> _expandedTopics = {};

  @override
  Widget build(BuildContext context) {
    final menusState = ref.watch(storeMenusByTopicProvider);

    return menusState.when(
      data: (groupedMenus) {
        if (groupedMenus.isEmpty) {
          return const SizedBox.shrink();
        }

        return Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 2.h),
          decoration: BoxDecoration(color: Colors.transparent),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Menu groups by topic
              ...groupedMenus.entries.map((entry) {
                final topic = entry.key;
                final menus = entry.value;
                // Initialize expanded state to true if not set
                if (!_expandedTopics.containsKey(topic)) {
                  _expandedTopics[topic] = true;
                }
                final isExpanded = _expandedTopics[topic] ?? true;

                return Container(
                  decoration: BoxDecoration(color: Colors.transparent),
                  child: Theme(
                    data: Theme.of(
                      context,
                    ).copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      initiallyExpanded: true,
                      tilePadding: EdgeInsets.symmetric(
                        horizontal: 0,
                        vertical: 2.h,
                      ),
                      shape: const Border(),
                      collapsedShape: const Border(),
                      title: Text(
                        topic,
                        style: AppText.bodyMedium(
                          context,
                        ).copyWith(fontWeight: FontWeight.w600),
                      ),
                      trailing: isExpanded
                          ? Icon(
                              Icons.keyboard_arrow_up,
                              color: AppColors.secondaryTextLight,
                            )
                          : Icon(
                              Icons.keyboard_arrow_down,
                              color: AppColors.secondaryTextLight,
                            ),
                      onExpansionChanged: (expanded) {
                        setState(() {
                          _expandedTopics[topic] = expanded;
                        });
                      },
                      children: [
                        ...menus.map(
                          (menu) =>
                              MenuItemWidget(menu: menu, isDark: widget.isDark),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
      loading: () => Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        child: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, stackTrace) => Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        child: Center(
          child: Text(
            'เกิดข้อผิดพลาดในการโหลดเมนู',
            style: AppText.bodySmall(context),
          ),
        ),
      ),
    );
  }
}
