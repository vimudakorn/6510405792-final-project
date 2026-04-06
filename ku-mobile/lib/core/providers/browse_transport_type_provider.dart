import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mobile_app/core/constants/storage_keys.dart';
import 'package:mobile_app/core/types/transport_type.dart';

part 'browse_transport_type_provider.g.dart';

@Riverpod(keepAlive: true)
class BrowseTransportTypeNotifier extends _$BrowseTransportTypeNotifier {
  @override
  TransportType build() {
    _load();
    return TransportType.delivery;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(StorageKeys.browseTransportType);
    final parsed = TransportType.fromString(raw);
    if (parsed != null) {
      state = parsed;
    }
  }

  Future<void> setBrowseTransportType(TransportType type) async {
    state = type;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(StorageKeys.browseTransportType, type.value);
  }
}
