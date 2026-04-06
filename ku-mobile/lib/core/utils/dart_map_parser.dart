/// Utility class for parsing Dart Map string format
class DartMapParser {
  /// Parse Dart Map string format to Map<String, dynamic>
  /// Example: "{key1: value1, key2: 'value2', key3: 123, key4: true}"
  static Map<String, dynamic> parse(String str) {
    // Remove the outer braces
    str = str.trim();
    if (str.startsWith('{') && str.endsWith('}')) {
      str = str.substring(1, str.length - 1);
    }

    final Map<String, dynamic> result = {};
    final List<String> pairs = str.split(',');

    for (String pair in pairs) {
      pair = pair.trim();
      if (pair.isEmpty) continue;

      final colonIndex = pair.indexOf(':');
      if (colonIndex == -1) continue;

      String key = pair.substring(0, colonIndex).trim();
      String value = pair.substring(colonIndex + 1).trim();

      // Remove quotes from key if present
      if (key.startsWith("'") && key.endsWith("'")) {
        key = key.substring(1, key.length - 1);
      } else if (key.startsWith('"') && key.endsWith('"')) {
        key = key.substring(1, key.length - 1);
      }

      // Parse value based on type
      if (value == 'true') {
        result[key] = true;
      } else if (value == 'false') {
        result[key] = false;
      } else if (value.startsWith("'") && value.endsWith("'")) {
        result[key] = value.substring(1, value.length - 1);
      } else if (value.startsWith('"') && value.endsWith('"')) {
        result[key] = value.substring(1, value.length - 1);
      } else if (int.tryParse(value) != null) {
        result[key] = int.parse(value);
      } else if (double.tryParse(value) != null) {
        result[key] = double.parse(value);
      } else {
        result[key] = value;
      }
    }

    return result;
  }
}
