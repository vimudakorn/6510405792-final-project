import 'package:mobile_app/features/admin/domain/entities/admin_directory_item.dart';

class AdminReportState {
  const AdminReportState({
    this.unverifiedStores = const [],
    this.unverifiedRiders = const [],
  });

  final List<AdminDirectoryItem> unverifiedStores;
  final List<AdminDirectoryItem> unverifiedRiders;
}
