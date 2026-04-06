import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/core/storage/secure_storage.dart';
import 'package:mobile_app/core/types/user_template_type.dart';
import 'package:mobile_app/core/utils/jwt_decoder.dart';
import 'package:mobile_app/features/admin/domain/repositories/admin_repository.dart';
import 'package:mobile_app/features/profile/domain/repositories/profile_repository.dart';
import 'package:mobile_app/features/rider/domain/repositories/rider_repository.dart';
import 'package:mobile_app/features/store/domain/repositories/store_repository.dart';

part 'role_profile_provider.g.dart';

class RoleProfileOption {
  const RoleProfileOption({
    required this.template,
    required this.displayName,
    this.imageUrl,
    this.behaviorScore,
  });

  final UserTemplateType template;
  final String displayName;
  final String? imageUrl;
  final int? behaviorScore;
}

String? _normalizedImageUrl(String? imageUrl) {
  final trimmed = imageUrl?.trim();
  if (trimmed == null || trimmed.isEmpty) {
    return null;
  }
  return trimmed;
}

@riverpod
Future<List<RoleProfileOption>> roleProfile(RoleProfileRef ref) async {
  final accessToken = await sl<SecureStorage>().getToken();
  final roles = accessToken != null
      ? JwtDecoder.getUserRoles(accessToken)
      : <String>[];
  final templates = _mapRolesToTemplates(roles);

  if (templates.isEmpty) {
    return const <RoleProfileOption>[];
  }

  final tasks = templates.map(_loadRoleProfileOption).toList();
  final results = await Future.wait(tasks);
  return results.whereType<RoleProfileOption>().toList();
}

List<UserTemplateType> _mapRolesToTemplates(List<String> roles) {
  final roleSet = roles
      .map((role) => role.toLowerCase().replaceAll('role_', ''))
      .toSet();
  final templates = <UserTemplateType>[];

  if (roleSet.contains(UserTemplateType.user.value)) {
    templates.add(UserTemplateType.user);
  }
  if (roleSet.contains(UserTemplateType.store.value)) {
    templates.add(UserTemplateType.store);
  }
  if (roleSet.contains(UserTemplateType.admin.value)) {
    templates.add(UserTemplateType.admin);
  }
  if (roleSet.contains(UserTemplateType.rider.value)) {
    templates.add(UserTemplateType.rider);
  }

  return templates;
}

Future<RoleProfileOption?> _loadRoleProfileOption(
  UserTemplateType template,
) async {
  switch (template) {
    case UserTemplateType.user:
      final profileResult = await sl<ProfileRepository>().getProfile();
      return profileResult.when(
        success: (profile) => RoleProfileOption(
          template: UserTemplateType.user,
          displayName: profile.fullName,
          imageUrl: _normalizedImageUrl(profile.profileImageUrl),
          behaviorScore: profile.behaviorScore,
        ),
        error: (_) => null,
      );
    case UserTemplateType.store:
      final storeResult = await sl<StoreRepository>().getOwnStore();
      return storeResult.when(
        success: (store) => RoleProfileOption(
          template: UserTemplateType.store,
          displayName: store.storeName,
          imageUrl: _normalizedImageUrl(store.storeImage),
          behaviorScore: store.behaviorScore,
        ),
        error: (_) => null,
      );
    case UserTemplateType.admin:
      final adminResult = await sl<AdminRepository>().getAdminInfo();
      return adminResult.when(
        success: (admin) => RoleProfileOption(
          template: UserTemplateType.admin,
          displayName: '${admin.firstName} ${admin.lastName}'.trim(),
          imageUrl: _normalizedImageUrl(admin.profileImageUrl),
        ),
        error: (_) => null,
      );
    case UserTemplateType.rider:
      final riderResult = await sl<RiderRepository>().getRiderInfo();
      return riderResult.when(
        success: (rider) => RoleProfileOption(
          template: UserTemplateType.rider,
          displayName: rider.riderFullName,
          imageUrl: _normalizedImageUrl(rider.profileImageUrl),
          behaviorScore: rider.behaviorScore,
        ),
        error: (_) => null,
      );
  }
}
