import 'package:freezed_annotation/freezed_annotation.dart';

part 'rider_detail.freezed.dart';

@freezed
class RiderDetail with _$RiderDetail {
  const factory RiderDetail({
    required int riderId,
    required String profileId,
    required String firstName,
    required String lastName,
    required String riderFullName,
    required String studentId,
    required String faculty,
    required String department,
    required String phoneNumber,
    double? rating,
    required bool isVerify,
    String? profileImageUrl,
    int? behaviorScore,
    double? todayEarnings,
  }) = _RiderDetail;

  const RiderDetail._();
}
