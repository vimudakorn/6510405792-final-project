import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile_app/core/utils/date_time_utils.dart';

part 'response_header.freezed.dart';

@freezed
class ResponseHeader with _$ResponseHeader {
  const factory ResponseHeader({
    required int statusCode,
    String? message,
    required DateTime timestamp,
  }) = _ResponseHeader;

  factory ResponseHeader.fromJson(Map<String, dynamic> json) {
    return ResponseHeader(
      statusCode: _statusCodeFromJson(json),
      message: json['message'] as String?,
      timestamp: _timestampFromJson(json['timestamp']),
    );
  }

  const ResponseHeader._();

  /// Check if response is successful (statusCode = 200 or 201)
  bool get isSuccess =>
      statusCode == 200 || statusCode == 201 || statusCode == 204;

  /// Check if response has error
  bool get hasError => !isSuccess;
}

int _statusCodeFromJson(Map<String, dynamic> json) {
  final dynamic v = json['statusCode'] ?? json['status_code'];
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v) ?? 0;
  return 0;
}

DateTime _timestampFromJson(dynamic value) {
  if (value is String) {
    return DateTimeUtils.parseUtc(value);
  } else if (value is int) {
    return DateTime.fromMillisecondsSinceEpoch(value);
  }
  return DateTime.now();
}
