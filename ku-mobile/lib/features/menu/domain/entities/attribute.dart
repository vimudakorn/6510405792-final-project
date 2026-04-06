import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile_app/features/menu/domain/entities/attribute_value.dart';

part 'attribute.freezed.dart';

@freezed
class Attribute with _$Attribute {
  const factory Attribute({
    required int attributeId,
    required String topic,
    required bool isRequired,
    required bool isMultiple,
    required int selectedCount,
    required int totalCount,
    required List<AttributeValue> attributeValues,
  }) = _Attribute;

  const Attribute._();
}
