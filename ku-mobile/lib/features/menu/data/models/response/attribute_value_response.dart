import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile_app/features/menu/domain/entities/attribute_value.dart';

part 'attribute_value_response.freezed.dart';

@freezed
class AttributeValueResponse with _$AttributeValueResponse {
  const factory AttributeValueResponse({
    required int attributeValueId,
    required String topic,
    required double price,
  }) = _AttributeValueResponse;

  const AttributeValueResponse._();

  factory AttributeValueResponse.fromJson(Map<String, dynamic> json) {
    return AttributeValueResponse(
      attributeValueId: json['attribute_value_id'] as int,
      topic: json['topic'] as String,
      price: (json['price'] as num).toDouble(),
    );
  }

  AttributeValue toEntity() {
    return AttributeValue(
      attributeValueId: attributeValueId,
      topic: topic,
      price: price,
    );
  }
}
