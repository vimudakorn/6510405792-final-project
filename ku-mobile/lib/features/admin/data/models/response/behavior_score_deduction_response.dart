import 'package:mobile_app/features/admin/domain/entities/behavior_score_deduction_item.dart';

class BehaviorScoreDeductionResponse {
  BehaviorScoreDeductionResponse({
    required this.behaviorScoreEventId,
    required this.eventCode,
    required this.eventTitle,
    required this.eventDescription,
    required this.scoreDelta,
    required this.createdAt,
    this.comment,
    required this.targetRole,
    this.targetRiderId,
    this.targetStoreId,
    this.targetProfileId,
  });

  final int behaviorScoreEventId;
  final String eventCode;
  final String eventTitle;
  final String eventDescription;
  final int scoreDelta;
  final String? comment;
  final String createdAt;
  final String targetRole;
  final int? targetRiderId;
  final int? targetStoreId;
  final String? targetProfileId;

  factory BehaviorScoreDeductionResponse.fromJson(Map<String, dynamic> json) {
    return BehaviorScoreDeductionResponse(
      behaviorScoreEventId: (json['behavior_score_event_id'] as num).toInt(),
      eventCode: (json['event_code'] as String?) ?? '',
      eventTitle: (json['event_title'] as String?) ?? '',
      eventDescription: (json['event_description'] as String?) ?? '',
      scoreDelta: (json['score_delta'] as num?)?.toInt() ?? 0,
      comment: json['comment'] as String?,
      createdAt: (json['created_at'] as String?) ?? '',
      targetRole: (json['target_role'] as String?) ?? '',
      targetRiderId: (json['target_rider_id'] as num?)?.toInt(),
      targetStoreId: (json['target_store_id'] as num?)?.toInt(),
      targetProfileId: json['target_profile_id']?.toString(),
    );
  }

  BehaviorScoreDeductionItem toEntity() {
    return BehaviorScoreDeductionItem(
      behaviorScoreEventId: behaviorScoreEventId,
      eventCode: eventCode,
      eventTitle: eventTitle,
      eventDescription: eventDescription,
      scoreDelta: scoreDelta,
      comment: comment,
      createdAt: createdAt,
      targetRole: targetRole,
      targetRiderId: targetRiderId,
      targetStoreId: targetStoreId,
      targetProfileId: targetProfileId,
    );
  }
}
