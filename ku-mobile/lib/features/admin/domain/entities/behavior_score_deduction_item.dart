class BehaviorScoreDeductionItem {
  const BehaviorScoreDeductionItem({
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
}
