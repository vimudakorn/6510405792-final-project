import 'package:freezed_annotation/freezed_annotation.dart';

part 'rider_info.freezed.dart';

@freezed
class RiderInfo with _$RiderInfo {
  const factory RiderInfo({
    required int riderId,
    required String riderProfileId,
    required String riderFullName,
    required String riderPhoneNumber,
    String? riderImageUrl,
    double? rating,
  }) = _RiderInfo;
}
