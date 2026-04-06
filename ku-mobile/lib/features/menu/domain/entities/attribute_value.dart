import 'package:freezed_annotation/freezed_annotation.dart';

part 'attribute_value.freezed.dart';

@freezed
class AttributeValue with _$AttributeValue {
  const factory AttributeValue({
    required int attributeValueId,
    required String topic,
    required double price,
  }) = _AttributeValue;

  const AttributeValue._();
}
