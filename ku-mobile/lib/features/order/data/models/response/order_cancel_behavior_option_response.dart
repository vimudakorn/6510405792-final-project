import 'package:mobile_app/features/order/domain/entities/order_cancel_behavior_option.dart';

/// API item under `data` for cancel behavior options.
class OrderCancelBehaviorOptionResponse {
  const OrderCancelBehaviorOptionResponse({
    required this.code,
    required this.title,
    this.description,
    this.actorRole,
    this.targetRole,
  });

  final String code;
  final String title;
  final String? description;
  final String? actorRole;
  final String? targetRole;

  factory OrderCancelBehaviorOptionResponse.fromJson(
    Map<String, dynamic> json,
  ) {
    return OrderCancelBehaviorOptionResponse(
      code: json['code'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      actorRole: json['actor_role'] as String?,
      targetRole: json['target_role'] as String?,
    );
  }

  OrderCancelBehaviorOption toEntity() {
    return OrderCancelBehaviorOption(code: code, title: title);
  }
}
