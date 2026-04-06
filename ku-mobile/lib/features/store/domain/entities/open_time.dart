import 'package:freezed_annotation/freezed_annotation.dart';

part 'open_time.freezed.dart';

@freezed
class OpenTime with _$OpenTime {
  const factory OpenTime({
    required int dayOfWeek,
    String? openTime,
    String? closeTime,
  }) = _OpenTime;

  const OpenTime._();
}
