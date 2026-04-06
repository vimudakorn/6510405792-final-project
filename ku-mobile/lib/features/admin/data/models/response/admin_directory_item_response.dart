import 'package:mobile_app/features/admin/domain/entities/admin_directory_item.dart';
import 'package:mobile_app/features/admin/domain/types/admin_directory_type.dart';

class AdminDirectoryItemResponse {
  AdminDirectoryItemResponse({
    required this.id,
    required this.type,
    required this.displayName,
    required this.secondaryText,
    this.avatarUrl,
    this.isActive,
    this.isVerified,
    this.metadata,
    this.profileId,
  });

  final String id;
  final AdminDirectoryType type;
  final String displayName;
  final String secondaryText;
  final String? avatarUrl;
  final bool? isActive;
  final bool? isVerified;
  final String? metadata;
  final String? profileId;

  factory AdminDirectoryItemResponse.fromJson(
    Map<String, dynamic> json, {
    required AdminDirectoryType type,
  }) {
    switch (type) {
      case AdminDirectoryType.user:
        return _fromUserJson(json);
      case AdminDirectoryType.rider:
        return _fromRiderJson(json);
      case AdminDirectoryType.store:
        return _fromStoreJson(json);
      case AdminDirectoryType.admin:
        return _fromAdminJson(json);
    }
  }

  static AdminDirectoryItemResponse _fromUserJson(Map<String, dynamic> json) {
    final profile = json['profile'] as Map<String, dynamic>?;
    final firstName = (profile?['first_name'] as String?) ?? '';
    final lastName = (profile?['last_name'] as String?) ?? '';
    final fullName = _fullName(firstName, lastName, fallback: 'ไม่ระบุชื่อ');
    final email =
        (profile?['email'] as String?) ?? (json['email'] as String?) ?? '-';
    final phone = (profile?['phone_number'] as String?) ?? '';
    final secondary = phone.isNotEmpty ? '$email | $phone' : email;
    final profileIdRaw =
        (json['profile_id'] as String?)?.trim() ??
        (profile?['profile_id'] as String?)?.trim() ??
        (profile?['id'] as String?)?.trim();
    final profileId =
        profileIdRaw != null && profileIdRaw.isNotEmpty ? profileIdRaw : null;

    return AdminDirectoryItemResponse(
      id: (json['user_id']?.toString() ?? '').trim(),
      type: AdminDirectoryType.user,
      displayName: fullName,
      secondaryText: secondary,
      avatarUrl: profile?['profile_image_url'] as String?,
      isActive: json['active'] as bool?,
      metadata: null,
      profileId: profileId,
    );
  }

  static AdminDirectoryItemResponse _fromRiderJson(Map<String, dynamic> json) {
    final profile = json['profile'] as Map<String, dynamic>?;
    final firstName =
        (json['first_name'] as String?) ??
        (profile?['first_name'] as String?) ??
        '';
    final lastName =
        (json['last_name'] as String?) ??
        (profile?['last_name'] as String?) ??
        '';
    final fullName = _fullName(firstName, lastName, fallback: 'Rider');
    final studentId = (json['student_id'] as String?) ?? '-';
    final faculty = (json['faculty'] as String?) ?? '';
    final department = (json['department'] as String?) ?? '';
    final metadata = [
      studentId,
      faculty,
      department,
    ].where((value) => value.isNotEmpty && value != '-').join(' | ');

    return AdminDirectoryItemResponse(
      id: (json['rider_id']?.toString() ?? '').trim(),
      type: AdminDirectoryType.rider,
      displayName: fullName,
      secondaryText: 'รหัสนิสิต: $studentId',
      avatarUrl:
          (json['profile_image_url'] as String?) ??
          (profile?['profile_image_url'] as String?),
      isActive: json['active'] as bool?,
      isVerified: json['is_verify'] as bool?,
      metadata: metadata.isNotEmpty ? metadata : null,
    );
  }

  static AdminDirectoryItemResponse _fromStoreJson(Map<String, dynamic> json) {
    final storeName =
        (json['store_name'] as String?) ?? (json['name'] as String?) ?? 'Store';
    final storeType = (json['store_type'] as String?) ?? '';
    final phone = (json['phone_number'] as String?) ?? '';
    final secondary = storeType.isNotEmpty
        ? storeType
        : (phone.isNotEmpty ? phone : '-');

    return AdminDirectoryItemResponse(
      id: (json['store_id']?.toString() ?? '').trim(),
      type: AdminDirectoryType.store,
      displayName: storeName,
      secondaryText: secondary,
      avatarUrl:
          (json['store_image_url'] as String?) ??
          (json['profile_image_url'] as String?),
      isActive: json['active'] as bool?,
      isVerified: json['is_verify'] as bool?,
      metadata:
          (json['address'] as String?) ?? (json['description'] as String?),
    );
  }

  static AdminDirectoryItemResponse _fromAdminJson(Map<String, dynamic> json) {
    final profile = json['profile'] as Map<String, dynamic>?;
    final firstName = (profile?['first_name'] as String?) ?? '';
    final lastName = (profile?['last_name'] as String?) ?? '';
    final fullName = _fullName(firstName, lastName, fallback: 'Admin');
    final email = (profile?['email'] as String?) ?? '-';
    final phone = (profile?['phone_number'] as String?) ?? '';
    final secondary = phone.isNotEmpty ? '$email | $phone' : email;

    return AdminDirectoryItemResponse(
      id: (json['admin_id']?.toString() ?? '').trim(),
      type: AdminDirectoryType.admin,
      displayName: fullName,
      secondaryText: secondary,
      avatarUrl: profile?['profile_image_url'] as String?,
      isActive: json['active'] as bool?,
      metadata: null,
    );
  }

  AdminDirectoryItem toEntity() {
    return AdminDirectoryItem(
      id: id,
      type: type,
      displayName: displayName,
      secondaryText: secondaryText,
      avatarUrl: avatarUrl,
      isActive: isActive,
      isVerified: isVerified,
      metadata: metadata,
      profileId: profileId,
    );
  }

  static String _fullName(
    String firstName,
    String lastName, {
    required String fallback,
  }) {
    final fullName = '$firstName $lastName'.trim();
    return fullName.isNotEmpty ? fullName : fallback;
  }
}
