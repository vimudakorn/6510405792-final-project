import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile_app/features/favourite/domain/entities/open_time.dart';

part 'open_time_response.freezed.dart';

@freezed
class OpenTimeResponse with _$OpenTimeResponse {
  const factory OpenTimeResponse({
    required int dayOfWeek,
    DateTime? openTime,
    DateTime? closeTime,
  }) = _OpenTimeResponse;

  const OpenTimeResponse._();

  factory OpenTimeResponse.fromJson(Map<String, dynamic> json) {
    return OpenTimeResponse(
      dayOfWeek: json['day_of_week'] as int,
      openTime: json['open_time'] != null
          ? DateTime.parse(json['open_time'] as String)
          : null,
      closeTime: json['close_time'] != null
          ? DateTime.parse(json['close_time'] as String)
          : null,
    );
  }

  OpenTime toEntity() {
    return OpenTime(
      dayOfWeek: dayOfWeek,
      openTime: openTime?.toUtc().toIso8601String(),
      closeTime: closeTime?.toUtc().toIso8601String(),
    );
  }
}