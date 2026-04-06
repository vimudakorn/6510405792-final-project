import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/core/providers/profile_provider.dart';
import 'package:mobile_app/core/storage/secure_storage.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/utils/jwt_decoder.dart';

class AccountListCardWidget extends ConsumerStatefulWidget {
  final bool isDark;
  final String profileEmail;
  final VoidCallback? onManageAccountTap;

  const AccountListCardWidget({
    super.key,
    required this.isDark,
    required this.profileEmail,
    this.onManageAccountTap,
  });

  @override
  ConsumerState<AccountListCardWidget> createState() =>
      _AccountListCardWidgetState();
}

class _AccountListCardWidgetState extends ConsumerState<AccountListCardWidget> {
  Set<String> _roleSet = <String>{};

  @override
  void initState() {
    super.initState();
    _loadRolesFromToken();
  }

  Future<void> _loadRolesFromToken() async {
    final token = await sl<SecureStorage>().getToken();
    final roles = token != null ? JwtDecoder.getUserRoles(token) : <String>[];
    final normalized = roles
        .map((role) => role.toLowerCase().replaceAll('role_', ''))
        .toSet();

    if (!mounted) return;
    setState(() {
      _roleSet = normalized;
    });
  }

  bool _isAllowedRiderDomain(String email) {
    final normalized = email.trim().toLowerCase();
    return normalized.endsWith('@ku.th') ||
        normalized.endsWith('@live.ku.th') ||
        normalized.endsWith('@admin.com');
  }

  Widget _menuTile({
    required BuildContext context,
    required String title,
    VoidCallback? onTap,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      minVerticalPadding: 14.h,
      title: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Text(title),
      ),
      trailing: Padding(
        padding: EdgeInsets.only(right: 16.w),
        child: const Icon(Icons.chevron_right),
      ),
      onTap: onTap,
    );
  }

  List<Widget> _buildMenuItemsWithDividers({
    required BuildContext context,
    required Color dividerColor,
    required bool showStoreRegister,
    required bool showRiderRegister,
  }) {
    final items = <Widget>[
      _menuTile(
        context: context,
        title: 'จัดการบัญชี',
        onTap: widget.onManageAccountTap,
      ),
      _menuTile(
        context: context,
        title: 'ร้านโปรดของคุณ',
        onTap: () => context.push('/favorite/stores'),
      ),
      _menuTile(
        context: context,
        title: 'My Address',
        onTap: () => context.push('/address'),
      ),
      if (showStoreRegister)
        _menuTile(
          context: context,
          title: 'เปิดร้านกับ KU',
          onTap: () => context.push('/store/register'),
        ),
      if (showRiderRegister)
        _menuTile(
          context: context,
          title: 'สมัครไรเดอร์กับ KU',
          onTap: () => context.push('/rider/register'),
        ),
    ];

    final widgets = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      widgets.add(items[i]);
      if (i < items.length - 1) {
        widgets.add(Divider(height: 1, color: dividerColor));
      }
    }
    return widgets;
  }

  @override
  Widget build(BuildContext context) {
    // Token/roles can change after rider–store registration while this widget
    // stays mounted (e.g. shell + IndexedStack). Re-read JWT when role profile refetches.
    ref.listen(roleProfileProvider, (previous, next) {
      if (!next.isLoading) {
        _loadRolesFromToken();
      }
    });

    final isDark = widget.isDark;
    final dividerColor = isDark
        ? AppColors.borderDark.withOpacity(0.6)
        : AppColors.borderLight.withOpacity(0.6);
    final hasRiderRole = _roleSet.contains('rider');
    final hasStoreRole = _roleSet.contains('store');
    final isAllowedRiderEmailDomain = _isAllowedRiderDomain(
      widget.profileEmail,
    );
    final showRiderRegister = isAllowedRiderEmailDomain && !hasRiderRole;
    final showStoreRegister = !hasStoreRole;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
        boxShadow: [
          BoxShadow(
            color: dividerColor,
            blurRadius: 8,
            spreadRadius: 0,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        children: _buildMenuItemsWithDividers(
          context: context,
          dividerColor: dividerColor,
          showStoreRegister: showStoreRegister,
          showRiderRegister: showRiderRegister,
        ),
      ),
    );
  }
}
