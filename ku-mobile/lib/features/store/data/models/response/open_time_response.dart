import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile_app/features/store/domain/entities/open_time.dart';

import 'package:mobile_app/core/utils/date_time_utils.dart';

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
      openTime: json['open_time'] == null
          ? null
          : DateTimeUtils.parseUtc(json['open_time'] as String),
      closeTime: json['close_time'] == null
          ? null
          : DateTimeUtils.parseUtc(json['close_time'] as String),
    );
  }

  OpenTime toEntity() {
    // Persist UTC ISO strings so UI's parseUtc + toLocal runs once. Plain
    // toIso8601String() on a local DateTime omits Z; parseUtc then appends Z
    // and treats wall time as UTC → double offset (e.g. 09:00 shown as 16:00 ICT).
    return OpenTime(
      dayOfWeek: dayOfWeek,
      openTime: openTime?.toUtc().toIso8601String(),
      closeTime: closeTime?.toUtc().toIso8601String(),
    );
  }
}
