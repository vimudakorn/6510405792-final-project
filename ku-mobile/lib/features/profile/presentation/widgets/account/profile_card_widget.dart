import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/core/providers/profile_provider.dart';
import 'package:mobile_app/core/providers/socket_client_provider.dart';
import 'package:mobile_app/core/providers/template_type_provider.dart';
import 'package:mobile_app/core/services/subscription_socket_handler.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/types/user_template_type.dart';
import 'package:mobile_app/core/widget/app_circle_avatar.dart';
import 'package:mobile_app/core/widget/splash_screen_widget.dart';
import 'package:mobile_app/features/profile/domain/entities/profile.dart';

class ProfileCardWidget extends ConsumerStatefulWidget {
  final Profile profile;
  final VoidCallback? onEditTap;

  const ProfileCardWidget({super.key, required this.profile, this.onEditTap});

  @override
  ConsumerState<ProfileCardWidget> createState() => _ProfileCardWidgetState();
}

class _ProfileCardWidgetState extends ConsumerState<ProfileCardWidget> {
  IconData _roleIcon(UserTemplateType template) {
    switch (template) {
      case UserTemplateType.user:
        return Icons.person_outline;
      case UserTemplateType.store:
        return Icons.storefront_outlined;
      case UserTemplateType.admin:
        return Icons.admin_panel_settings_outlined;
      case UserTemplateType.rider:
        return Icons.delivery_dining_outlined;
    }
  }

  String _behaviorScoreDisplay(int? score) => score?.toString() ?? '—';

  /// Navigate to template layout with splash screen
  Future<void> _navigateToTemplate(UserTemplateType template) async {
    final templateNotifier = ref.read(templateTypeProvider.notifier);

    // Check if navigation is needed (returns route if needed, null if already in same template)
    final targetRoute = templateNotifier.shouldNavigateToTemplate(template);

    if (targetRoute == null) {
      return;
    }

    // Show splash screen before navigating
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(
        builder: (context) => SplashScreenWidget(
          onAnimationComplete: () {
            if (context.mounted) {
              // Pop splash screen first
              Navigator.of(context, rootNavigator: true).pop();
              // Then navigate to target route and save template type
              templateNotifier.navigateToRouteAndSave(targetRoute, template);

              // Subscribe to role via Socket.IO if connected
              final socketClient = ref.read(socketClientProvider);
              if (socketClient.isConnected) {
                final subscriptionHandler = sl<SubscriptionSocketHandler>();
                subscriptionHandler.subscribeRole(template.value);
              }
            }
          },
        ),
        fullscreenDialog: true,
      ),
    );
  }

  Future<void> _showTemplateBottomSheet(
    UserTemplateType selectedTemplate,
    List<RoleProfileOption> roleProfiles,
  ) async {
    final selected = await showModalBottomSheet<UserTemplateType>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? AppColors.surfaceDark
          : AppColors.surfaceLight,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
      ),
      builder: (sheetContext) {
        final selectedRole = roleProfiles
            .where((role) => role.template == selectedTemplate)
            .firstOrNull;
        final otherRoles = roleProfiles
            .where((role) => role.template != selectedTemplate)
            .toList();

        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildBottomSheetHeader(),
              if (selectedRole != null)
                _buildSelectedRoleSection(
                  context: sheetContext,
                  selectedRole: selectedRole,
                ),
              if (otherRoles.isNotEmpty) ...[
                _buildSwitchRoleHeader(sheetContext),
                _buildOtherRolesContainer(
                  context: sheetContext,
                  otherRoles: otherRoles,
                ),
              ],
              SizedBox(height: 4.h),
            ],
          ),
        );
      },
    );

    if (selected != null && selected != selectedTemplate) {
      await _navigateToTemplate(selected);
    }
  }

  Widget _buildBottomSheetHeader() {
    return Column(
      children: [
        SizedBox(height: 8.h),
        Container(
          width: 40.w,
          height: 4.h,
          decoration: BoxDecoration(
            color: Colors.grey[400],
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        SizedBox(height: 8.h),
      ],
    );
  }

  Widget _buildSelectedRoleSection({
    required BuildContext context,
    required RoleProfileOption selectedRole,
  }) {
    return _buildRoleTile(
      context: context,
      roleProfile: selectedRole,
      isSelected: true,
    );
  }

  Widget _buildSwitchRoleHeader(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        SizedBox(height: 8.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'สลับบทบาทของคุณ',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.normal,
                fontSize: 14.sp,
                color: Colors.grey[600],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOtherRolesContainer({
    required BuildContext context,
    required List<RoleProfileOption> otherRoles,
  }) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: Colors.grey[300]!, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          ...otherRoles.map(
            (role) => _buildRoleTile(
              context: context,
              roleProfile: role,
              isSelected: false,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleTile({
    required BuildContext context,
    required RoleProfileOption roleProfile,
    required bool isSelected,
  }) {
    final theme = Theme.of(context);

    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: isSelected ? 8.w : 0,
        vertical: isSelected ? 4.h : 2.h,
      ),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: isSelected ? Colors.grey[300]! : Colors.transparent,
          width: 1.2,
        ),
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14.r),
        ),
        tileColor: Colors.transparent,
        leading: SizedBox(
          width: 44.w,
          height: 44.w,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              AppCircleAvatar(
                displayName: roleProfile.displayName,
                imageUrl: roleProfile.imageUrl,
                radius: 20.r,
                textStyle: theme.textTheme.titleMedium,
              ),
              if (isSelected)
                Positioned(
                  right: 0.w,
                  bottom: 0.w,
                  child: Container(
                    width: 23.w,
                    height: 23.w,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.white, width: 3),
                    ),
                    child: Icon(
                      _roleIcon(roleProfile.template),
                      size: 13.sp,
                      color: AppColors.white,
                    ),
                  ),
                ),
            ],
          ),
        ),
        title: Text(
          roleProfile.displayName,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontSize: ((theme.textTheme.bodyLarge?.fontSize) ?? 16) + 1,
            fontWeight: FontWeight.w600,
            color: isSelected
                ? AppColors.primaryTextLight
                : (theme.brightness == Brightness.dark
                      ? Colors.grey[400]
                      : Colors.grey[700]),
          ),
        ),
        subtitle: Text(
          roleProfile.template.displayName,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontSize: ((theme.textTheme.bodyMedium?.fontSize) ?? 14) + 0.5,
            color: Colors.grey[500],
          ),
        ),
        trailing: isSelected
            ? Icon(Iconsax.tick_circle, color: theme.colorScheme.primary)
            : Icon(
                _roleIcon(roleProfile.template),
                color: theme.brightness == Brightness.dark
                    ? Colors.grey[400]
                    : Colors.grey[600],
                size: 20.sp,
              ),
        onTap: () {
          Navigator.of(context).pop(roleProfile.template);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final roleProfilesAsync = ref.watch(roleProfileProvider);
    final selectedTemplate = ref.watch(templateTypeProvider);

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final resolvedRoleProfiles =
        roleProfilesAsync.valueOrNull ?? const <RoleProfileOption>[];
    final switchableTemplates = resolvedRoleProfiles
        .map((e) => e.template)
        .toList();
    final canSwitchTemplate = switchableTemplates.length > 1;
    final activeTemplate = switchableTemplates.contains(selectedTemplate)
        ? selectedTemplate
        : (switchableTemplates.contains(UserTemplateType.user)
              ? UserTemplateType.user
              : (switchableTemplates.isNotEmpty
                    ? switchableTemplates.first
                    : UserTemplateType.user));

    final activeRole = resolvedRoleProfiles
        .where((r) => r.template == activeTemplate)
        .firstOrNull;
    final displayNameForCard =
        activeRole?.displayName ??
        '${widget.profile.firstName} ${widget.profile.lastName}'.trim();
    final imageUrlForCard = activeRole?.imageUrl;
    return Card(
      color: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      margin: EdgeInsets.zero,
      elevation: 0,
      shape: const RoundedRectangleBorder(),
      child: InkWell(
        onTap: widget.onEditTap,
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              AppCircleAvatar(
                displayName: displayNameForCard,
                imageUrl: imageUrlForCard,
                radius: 22.r,
                textStyle: theme.textTheme.titleMedium,
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      displayNameForCard,
                      style: theme.textTheme.titleMedium,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (activeTemplate != UserTemplateType.admin) ...[
                      SizedBox(height: 2.h),
                      Text(
                        'คะแนน: ${_behaviorScoreDisplay(activeRole?.behaviorScore ?? (activeTemplate == UserTemplateType.user ? widget.profile.behaviorScore : null))}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              if (canSwitchTemplate) ...[
                SizedBox(width: 12.w),
                // Template selector
                GestureDetector(
                  onTap: () async {
                    await _showTemplateBottomSheet(
                      activeTemplate,
                      resolvedRoleProfiles,
                    );
                  },
                  child: Container(
                    width: 120.w,
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 8.h,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
                      ),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            activeTemplate.displayName,
                            style: theme.textTheme.bodyMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Icon(
                          Iconsax.arrow_swap_horizontal_copy,
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                          size: 16.sp,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
