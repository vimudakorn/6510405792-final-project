import 'package:mobile_app/features/admin/domain/types/admin_directory_type.dart';

class AdminDirectoryItem {
  const AdminDirectoryItem({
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

  /// Profile UUID for API filters (e.g. behavior deductions); set for [AdminDirectoryType.user] when available.
  final String? profileId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminDirectoryItem &&
          id == other.id &&
          type == other.type &&
          displayName == other.displayName &&
          secondaryText == other.secondaryText &&
          avatarUrl == other.avatarUrl &&
          isActive == other.isActive &&
          isVerified == other.isVerified &&
          metadata == other.metadata &&
          profileId == other.profileId;

  @override
  int get hashCode => Object.hash(
        id,
        type,
        displayName,
        secondaryText,
        avatarUrl,
        isActive,
        isVerified,
        metadata,
        profileId,
      );
}
