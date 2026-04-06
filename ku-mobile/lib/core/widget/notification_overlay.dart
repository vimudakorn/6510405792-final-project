import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:mobile_app/core/providers/notification_banner_provider.dart';
import 'package:mobile_app/core/routes/notification_banner_route_resolver.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/utils/media_url_resolver.dart';
import 'package:mobile_app/features/notification/presentation/utils/notification_type_visuals.dart';

class NotificationOverlay extends ConsumerWidget {
  const NotificationOverlay({super.key, this.forceSuppress = false});

  final bool forceSuppress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (forceSuppress) return const SizedBox.shrink();

    final payload = ref.watch(notificationBannerProvider);
    if (payload == null) return const SizedBox.shrink();

    final currentPath = GoRouterState.of(context).uri.path;
    if (NotificationBannerRouteResolver.shouldSuppressForPath(currentPath)) {
      return const SizedBox.shrink();
    }

    return _TopBanner(
      key: ValueKey<int>(payload.notificationId),
      payload: payload,
      onDismiss: () {
        ref.read(notificationBannerProvider.notifier).dismissCurrent();
      },
      onTap: () {
        final target = NotificationBannerRouteResolver.resolveTapTarget(
          currentPath: currentPath,
          notificationType: payload.type,
        );
        context.go(target);
        ref.read(notificationBannerProvider.notifier).dismissCurrent();
      },
    );
  }
}

class _TopBanner extends StatefulWidget {
  const _TopBanner({
    super.key,
    required this.payload,
    required this.onDismiss,
    required this.onTap,
  });

  final NotificationBannerPayload payload;
  final VoidCallback onDismiss;
  final VoidCallback onTap;

  @override
  State<_TopBanner> createState() => _TopBannerState();
}

class _TopBannerState extends State<_TopBanner> with TickerProviderStateMixin {
  late final AnimationController _slideController;
  late final AnimationController _fadeController;
  late final Animation<Offset> _slideAnimation;
  late final Animation<double> _fadeAnimation;
  Timer? _hideTimer;

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 260),
      vsync: this,
    );
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 180),
      vsync: this,
    );
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, -1), end: Offset.zero).animate(
          CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
        );
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );

    _slideController.forward();
    _fadeController.forward();

    _hideTimer = Timer(const Duration(seconds: 4), _hide);
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _slideController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _hide() async {
    if (!mounted) return;
    await Future.wait<void>([
      _slideController.reverse(),
      _fadeController.reverse(),
    ]);
    if (mounted) widget.onDismiss();
  }

  @override
  Widget build(BuildContext context) {
    final payload = widget.payload;
    final accent = NotificationTypeVisuals.accentFor(payload.type);
    final imageUrl = resolveMediaUrl(payload.imageUrl);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        bottom: false,
        child: GestureDetector(
          onVerticalDragEnd: (details) {
            if ((details.primaryVelocity ?? 0) < 0) {
              _hide();
            }
          },
          child: SlideTransition(
            position: _slideAnimation,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.surfaceDark
                      : AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(12.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: widget.onTap,
                    borderRadius: BorderRadius.circular(12.r),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 12.h,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            NotificationTypeVisuals.iconFor(payload.type),
                            color: accent,
                            size: 24.sp,
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  payload.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.h6(
                                    context,
                                  ).copyWith(fontWeight: FontWeight.w700),
                                ),
                                SizedBox(height: 2.h),
                                Text(
                                  payload.message,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.bodySmall(context).copyWith(
                                    color: AppText.secondaryTextColor(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (imageUrl != null) ...[
                            SizedBox(width: 8.w),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8.r),
                              child: Image.network(
                                imageUrl,
                                width: 42.w,
                                height: 42.w,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    Icon(
                                      Iconsax.image,
                                      size: 20.sp,
                                      color: AppText.secondaryTextColor(
                                        context,
                                      ),
                                    ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
