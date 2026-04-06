/// Serializes store open/close clock times for API bodies (create + update).
String? normalizeStoreOpenTimeForApi(String? value) {
  if (value == null) return null;
  final raw = value.trim();
  if (raw.isEmpty) return null;

  final hhmmMatch = _hhmmOrHhmmssPattern.firstMatch(raw);
  if (hhmmMatch != null) {
    final hour = int.parse(hhmmMatch.group(1)!);
    final minute = int.parse(hhmmMatch.group(2)!);
    final second = int.parse(hhmmMatch.group(3) ?? '00');
    return _formatAsFixedBangkokIso(
      hour: hour,
      minute: minute,
      second: second,
    );
  }

  final parsed = DateTime.tryParse(raw);
  if (parsed == null) return raw;

  final bangkokTime = parsed.toUtc().add(const Duration(hours: 7));
  return _formatAsFixedBangkokIso(
    hour: bangkokTime.hour,
    minute: bangkokTime.minute,
    second: bangkokTime.second,
  );
}

final RegExp _hhmmOrHhmmssPattern = RegExp(
  r'^(\d{2}):(\d{2})(?::(\d{2}))?$',
);

String _formatAsFixedBangkokIso({
  required int hour,
  required int minute,
  required int second,
}) {
  final hh = hour.toString().padLeft(2, '0');
  final mm = minute.toString().padLeft(2, '0');
  final ss = second.toString().padLeft(2, '0');
  return '1970-01-01T$hh:$mm:$ss+07:00';
}
