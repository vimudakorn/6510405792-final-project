import 'package:mobile_app/core/providers/role_profile_provider.dart';
import 'package:mobile_app/features/admin/presentation/controllers/get_admin_info_controller.dart';
import 'package:mobile_app/features/profile/presentation/controllers/get_profile_controller.dart';
import 'package:mobile_app/features/rider/presentation/controllers/get_rider_detail_controller.dart';
import 'package:mobile_app/features/store/presentation/controllers/user_store_controller.dart';

/// Reloads all role-related account infos so UI can reflect latest role data.
Future<void> refreshAllRoleInfos(dynamic ref) async {
  Future<void> safe(Future<void> Function() op) async {
    try {
      await op();
    } catch (_) {
      // Ignore individual refresh failures; other role refreshes can still proceed.
    }
  }

  await safe(() => ref.read(getProfileControllerProvider.notifier).loadProfile());
  await safe(() => ref.read(userStoreControllerProvider.notifier).getOwnStore());
  await safe(() => ref.read(getAdminInfoControllerProvider.notifier).loadAdminInfo());
  await safe(
    () => ref.read(getRiderDetailControllerProvider.notifier).loadRiderDetail(),
  );
  ref.invalidate(roleProfileProvider);
}
