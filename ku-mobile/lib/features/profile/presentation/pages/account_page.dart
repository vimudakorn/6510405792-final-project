import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_app/core/providers/auth_provider.dart';
import 'package:mobile_app/core/providers/profile_provider.dart';
import 'package:mobile_app/core/providers/template_type_provider.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/types/user_template_type.dart';
import 'package:mobile_app/core/widget/confirmation_bottom_sheet.dart';
import 'package:mobile_app/features/profile/presentation/widgets/account/account_list_card_widget.dart';
import 'package:mobile_app/features/profile/presentation/widgets/account/logout_button_widget.dart';
import 'package:mobile_app/features/profile/presentation/widgets/account/profile_card_widget.dart';

class AccountPage extends ConsumerStatefulWidget {
  const AccountPage({super.key});

  @override
  ConsumerState<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends ConsumerState<AccountPage> {
  RouterDelegate<Object>? _routerDelegate;
  String? _previousRoutePath;

  bool _isAccountShellPath(String path) {
    return path == '/account' ||
        path == '/page/store/account' ||
        path == '/page/rider/account' ||
        path == '/admin/account';
  }

  String _readCurrentPath() {
    try {
      return GoRouter.of(context).routerDelegate.currentConfiguration.uri.path;
    } catch (_) {
      return '';
    }
  }

  void _onRouterChanged() {
    if (!mounted) return;
    final path = _readCurrentPath();
    final prev = _previousRoutePath;
    _previousRoutePath = path;
    final cameToAccount =
        _isAccountShellPath(path) &&
        (prev == null || !_isAccountShellPath(prev));
    if (!cameToAccount) return;
    final authState = ref.read(authControllerProvider);
    if (!authState.isAuthenticated) return;
    ref.invalidate(roleProfileProvider);
    unawaited(ref.read(getProfileControllerProvider.notifier).loadProfile());
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final authState = ref.read(authControllerProvider);
      if (authState.isAuthenticated) {
        ref.read(getProfileControllerProvider.notifier).loadProfile();
      }
      _routerDelegate = GoRouter.of(context).routerDelegate;
      _previousRoutePath = _readCurrentPath();
      _routerDelegate?.addListener(_onRouterChanged);
    });
  }

  @override
  void dispose() {
    _routerDelegate?.removeListener(_onRouterChanged);
    super.dispose();
  }

  Future<void> _handleLogout() async {
    final shouldLogout = await ConfirmationBottomSheet.show(
      context: context,
      title: 'ต้องการออกจากระบบใช่ไหม ?',
      confirmText: 'ใช่ ออกจากระบบเลย',
      cancelText: 'ยกเลิก',
      confirmButtonColor: AppColors.error,
      isDestructive: true,
    );

    if (shouldLogout == true) {
      ref.read(getProfileControllerProvider.notifier).clearProfile();
      await ref.read(authControllerProvider.notifier).logout();
    }
  }

  void _handleManageAccountTap() {
    final currentTemplate = ref.read(templateTypeProvider);
    switch (currentTemplate) {
      case UserTemplateType.store:
        context.push('/store/edit');
        break;
      case UserTemplateType.admin:
        context.push('/account/form/admin');
        break;
      case UserTemplateType.rider:
        context.push('/account/form/rider');
        break;
      case UserTemplateType.user:
        context.push('/account/form/profile');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(getProfileControllerProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: profile.when(
                data: (data) {
                  if (data == null) {
                    return Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: const Text('No profile data available'),
                    );
                  }

                  final theme = Theme.of(context);
                  final isDark = theme.brightness == Brightness.dark;

                  return SingleChildScrollView(
                    padding: EdgeInsets.zero,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ProfileCardWidget(
                          profile: data,
                          onEditTap: _handleManageAccountTap,
                        ),
                        AccountListCardWidget(
                          isDark: isDark,
                          profileEmail: data.email,
                          onManageAccountTap: _handleManageAccountTap,
                        ),
                      ],
                    ),
                  );
                },
                error: (error, stackTrace) =>
                    Center(child: Text('Error: $error')),
                loading: () => const Center(child: CircularProgressIndicator()),
              ),
            ),
            LogoutButtonWidget(onPressed: _handleLogout),
          ],
        ),
      ),
    );
  }
}
