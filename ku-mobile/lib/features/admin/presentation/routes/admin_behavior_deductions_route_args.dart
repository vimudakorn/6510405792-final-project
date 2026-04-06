import 'package:flutter/foundation.dart';
import 'package:mobile_app/features/admin/domain/entities/admin_directory_item.dart';
import 'package:mobile_app/features/admin/domain/types/admin_directory_type.dart';

@immutable
class AdminBehaviorDeductionsRouteArgs {
  const AdminBehaviorDeductionsRouteArgs({
    required this.q,
    required this.subject,
  });

  final String q;
  final AdminDirectoryItem subject;

  /// Builds API `q` per directory row; returns null when navigation should be blocked.
  static String? qForItem(AdminDirectoryItem item) {
    switch (item.type) {
      case AdminDirectoryType.rider:
        if (item.id.isEmpty) return null;
        return 'target_rider_id=${item.id}';
      case AdminDirectoryType.store:
        if (item.id.isEmpty) return null;
        return 'target_store_id=${item.id}';
      case AdminDirectoryType.user:
        final profileId = item.profileId;
        if (profileId == null || profileId.isEmpty) return null;
        return 'target_profile_id=$profileId';
      case AdminDirectoryType.admin:
        return null;
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminBehaviorDeductionsRouteArgs &&
          q == other.q &&
          subject == other.subject;

  @override
  int get hashCode => Object.hash(q, subject);
}
