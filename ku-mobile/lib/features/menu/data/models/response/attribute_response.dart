import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile_app/features/menu/data/models/response/attribute_value_response.dart';
import 'package:mobile_app/features/menu/domain/entities/attribute.dart';

part 'attribute_response.freezed.dart';

@freezed
class AttributeResponse with _$AttributeResponse {
  const factory AttributeResponse({
    required int attributeId,
    required String topic,
    required bool isRequired,
    required bool isMultiple,
    required int selectedCount,
    required int totalCount,
    required List<AttributeValueResponse> attributeValues,
  }) = _AttributeResponse;

  const AttributeResponse._();

  factory AttributeResponse.fromJson(Map<String, dynamic> json) {
    return AttributeResponse(
      attributeId: json['attribute_id'] as int,
      topic: json['topic'] as String,
      isRequired: json['is_required'] as bool,
      isMultiple: json['is_multiple'] as bool,
      selectedCount: json['selected_count'] as int,
      totalCount: json['total_count'] as int,
      attributeValues:
          (json['attribute_values'] as List<dynamic>?)
              ?.map(
                (item) => AttributeValueResponse.fromJson(
                  item as Map<String, dynamic>,
                ),
              )
              .toList() ??
          [],
    );
  }

  Attribute toEntity() {
    return Attribute(
      attributeId: attributeId,
      topic: topic,
      isRequired: isRequired,
      isMultiple: isMultiple,
      selectedCount: selectedCount,
      totalCount: totalCount,
      attributeValues: attributeValues.map((e) => e.toEntity()).toList(),
    );
  }
}
