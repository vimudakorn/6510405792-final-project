import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_fortune_wheel/flutter_fortune_wheel.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:mobile_app/core/providers/browse_transport_type_provider.dart';
import 'package:mobile_app/core/routes/store_navigation_utils.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/features/menu/domain/entities/menu.dart';
import 'package:mobile_app/features/store/presentation/providers/menu_recommendations_provider.dart';

/// Full-screen overlay: loads menu recommendations and shows a fortune wheel
/// centered on screen. No card background; overlays bottom navigation.
/// On spin end, shows result with "Spin again" and "Go to store" buttons.
class MenuRecommendationSpinWheelWidget extends ConsumerStatefulWidget {
  const MenuRecommendationSpinWheelWidget({
    super.key,
    required this.latitude,
    required this.longitude,
  });

  final double latitude;
  final double longitude;

  @override
  ConsumerState<MenuRecommendationSpinWheelWidget> createState() =>
      _MenuRecommendationSpinWheelWidgetState();
}

class _MenuRecommendationSpinWheelWidgetState
    extends ConsumerState<MenuRecommendationSpinWheelWidget> {
  final StreamController<int> _selectedController = StreamController<int>();
  int? _winningIndex;
  bool _isSpinning = false;
  static const int _spinDurationSeconds = 4;

  @override
  void dispose() {
    _selectedController.close();
    super.dispose();
  }

  void _spin(List<Menu> menus) {
    if (menus.isEmpty || _isSpinning) return;
    setState(() {
      _isSpinning = true;
      _winningIndex = null;
    });
    final index = Fortune.randomInt(0, menus.length);
    _selectedController.add(index);
    Future.delayed(const Duration(seconds: _spinDurationSeconds), () {
      if (!mounted) return;
      setState(() {
        _winningIndex = index;
        _isSpinning = false;
      });
    });
  }

  void _spinAgain() {
    setState(() => _winningIndex = null);
  }

  Future<void> _goToStore(Menu menu) async {
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    final storeId = menu.storeId;
    if (storeId != null && storeId > 0) {
      final orderType = ref.read(browseTransportTypeNotifierProvider);
      router.push(storeMenuListLocation(storeId, orderType));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      router.push(
        '/menu/${menu.menuId}',
        extra: {'storeId': storeId.toString(), 'orderType': orderType.value},
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'ข้อมูลร้านค้ายังไม่พร้อม — เมนูที่ได้: ${menu.menuName}',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final recommendationsAsync = ref.watch(
      menuRecommendationsProvider((widget.latitude, widget.longitude)),
    );

    return SizedBox.expand(
      child: Stack(
        children: [
          // Centered content (wheel, loading, or error) — no card background
          Center(
            child: recommendationsAsync.when(
              data: (menus) {
                if (menus.isEmpty) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Iconsax.menu_board,
                        size: 48.sp,
                        color: AppColors.grey,
                      ),
                      SizedBox(height: 12.h),
                      Text(
                        'ไม่มีเมนูแนะนำในขณะนี้',
                        style: AppText.bodyMedium(context),
                      ),
                      SizedBox(height: 16.h),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('ปิด'),
                      ),
                    ],
                  );
                }
                return _WheelContent(
                  menus: menus,
                  selectedStream: _selectedController.stream,
                  winningIndex: _winningIndex,
                  isSpinning: _isSpinning,
                  onSpin: () => _spin(menus),
                  onSpinAgain: _spinAgain,
                  onGoToStore: _goToStore,
                );
              },
              loading: () => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 32.w,
                    height: 32.w,
                    child: const CircularProgressIndicator(
                      color: AppColors.primary,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    'กำลังโหลดเมนูแนะนำ...',
                    style: AppText.bodyMedium(context),
                  ),
                ],
              ),
              error: (err, _) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Iconsax.warning_2, size: 48.sp, color: AppColors.error),
                  SizedBox(height: 12.h),
                  Text('โหลดเมนูไม่สำเร็จ', style: AppText.bodyMedium(context)),
                  SizedBox(height: 16.h),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('ปิด'),
                  ),
                ],
              ),
            ),
          ),
          // Close button top-right
          Positioned(
            top: MediaQuery.of(context).padding.top + 8.h,
            right: 16.w,
            child: IconButton(
              icon: Icon(Icons.close, size: 28.sp, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ],
      ),
    );
  }
}

class _WheelContent extends StatelessWidget {
  const _WheelContent({
    required this.menus,
    required this.selectedStream,
    required this.winningIndex,
    required this.isSpinning,
    required this.onSpin,
    required this.onSpinAgain,
    required this.onGoToStore,
  });

  final List<Menu> menus;
  final Stream<int> selectedStream;
  final int? winningIndex;
  final bool isSpinning;
  final VoidCallback onSpin;
  final VoidCallback onSpinAgain;
  final void Function(Menu menu) onGoToStore;

  @override
  Widget build(BuildContext context) {
    final size = 260.0.r;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'สุ่มเมนูแนะนำ',
          style: AppText.h4(
            context,
          ).copyWith(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        SizedBox(height: 20.h),
        SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              FortuneWheel(
                selected: selectedStream,
                animateFirst: false,
                duration: const Duration(seconds: 4),
                indicators: const [
                  FortuneIndicator(
                    alignment: Alignment.topCenter,
                    child: TriangleIndicator(
                      color: AppColors.primary,
                      width: 28,
                      height: 28,
                    ),
                  ),
                ],
                items: [
                  for (final menu in menus)
                    FortuneItem(
                      child: Text(
                        menu.menuName,
                        style: AppText.bodySmall(context).copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ),
                ],
              ),
              if (winningIndex != null)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(size / 2),
                    ),
                    child: Center(
                      child: _ResultPanel(
                        menu: menus[winningIndex!],
                        onSpinAgain: onSpinAgain,
                        onGoToStore: () => onGoToStore(menus[winningIndex!]),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        SizedBox(height: 16.h),
        if (winningIndex == null)
          FilledButton.icon(
            onPressed: isSpinning ? null : onSpin,
            icon: Icon(Iconsax.gift, size: 20.sp),
            label: Text(isSpinning ? 'กำลังหมุน...' : 'หมุน'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
            ),
          ),
      ],
    );
  }
}

class _ResultPanel extends StatelessWidget {
  const _ResultPanel({
    required this.menu,
    required this.onSpinAgain,
    required this.onGoToStore,
  });

  final Menu menu;
  final VoidCallback onSpinAgain;
  final VoidCallback onGoToStore;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(24.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'ได้เมนู',
            style: AppText.labelMedium(context).copyWith(color: Colors.white70),
          ),
          SizedBox(height: 8.h),
          Text(
            menu.menuName,
            style: AppText.h5(
              context,
            ).copyWith(color: Colors.white, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 24.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              OutlinedButton(
                onPressed: onSpinAgain,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white),
                ),
                child: const Text('หมุนใหม่'),
              ),
              SizedBox(width: 12.w),
              FilledButton(
                onPressed: onGoToStore,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                child: const Text('ไปที่ร้านค้า'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
