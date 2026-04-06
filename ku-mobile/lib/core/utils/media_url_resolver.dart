import '../config/app_config.dart';
import '../constants/api_constants.dart';

/// True when [path] is a device path from gallery/camera (or file/content URI)
/// and must **not** be passed through [resolveMediaUrl] (which would wrongly
/// prefix the API media base and break previews).
bool isDeviceLocalImagePath(String? path) {
  if (path == null || path.isEmpty) return false;
  final t = path.trim();
  if (t.isEmpty) return false;
  if (t.startsWith('http://') || t.startsWith('https://')) return false;
  final uri = Uri.tryParse(t);
  if (uri != null && uri.scheme.isNotEmpty) {
    // Treat non-network URI schemes from image pickers as local candidates
    // (e.g. file://, content://, ph://, assets-library://).
    return uri.scheme != 'http' && uri.scheme != 'https';
  }
  // image_picker: absolute path without scheme (e.g. /var/mobile/..., /data/user/...)
  if (t.startsWith('/')) {
    return true;
  }
  // Windows absolute path
  if (t.length >= 2 && t[1] == ':') {
    return true;
  }
  return false;
}

/// Normalizes [path] for [File]/[Image.file] (e.g. strips `file://`).
String deviceLocalImagePathForFile(String path) {
  final t = path.trim();
  final uri = Uri.tryParse(t);
  if (uri != null && uri.scheme == 'file') {
    return uri.toFilePath();
  }
  return t;
}

/// Resolves a media path or full URL from API into a single URL for loading.
///
/// - Returns [null] if [pathOrUrl] is null or empty.
/// - Returns [pathOrUrl] unchanged if it starts with `http://` or `https://`.
/// - Otherwise treats [pathOrUrl] as a relative media path and returns
///   `baseUrl + /media/ + path` (e.g. for use with GET /v1/media/:media_path).
String? resolveMediaUrl(String? pathOrUrl) {
  if (pathOrUrl == null || pathOrUrl.isEmpty) return null;
  final trimmed = pathOrUrl.trim();
  if (trimmed.isEmpty) return null;
  if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
    return trimmed;
  }
  final base = AppConfig().baseUrl.replaceFirst(RegExp(r'/$'), '');
  final path = trimmed.replaceFirst(RegExp(r'^/'), '');
  return '$base${ApiConstants.mediaPathPrefix}$path';
}
