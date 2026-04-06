import 'package:mobile_app/features/menu/domain/entities/attribute.dart';
import 'package:mobile_app/features/menu/domain/entities/attribute_value.dart';

class MenuCreateRequest {
  const MenuCreateRequest({
    required this.topic,
    required this.isSale,
    required this.name,
    this.description,
    required this.price,
    this.discount = 0,
    this.stock,
    required this.attributes,
  });

  final String topic;
  final bool isSale;
  final String name;
  final String? description;
  final double price;
  final double discount;
  final int? stock;
  final List<Attribute> attributes;

  Map<String, dynamic> toJson() {
    return {
      'topic': topic,
      'is_sale': isSale,
      'name': name,
      if (description != null && description!.trim().isNotEmpty)
        'description': description,
      'price': price,
      'discount': discount,
      if (stock != null) 'stock': stock,
      'attributes': attributes.map(_attributeToCreateJson).toList(),
    };
  }
}

class MenuUpdateRequest {
  const MenuUpdateRequest({
    required this.menuId,
    required this.topic,
    required this.isSale,
    required this.name,
    this.description,
    required this.price,
    this.discount = 0,
    this.stock,
    required this.attributes,
  });

  final int menuId;
  final String topic;
  final bool isSale;
  final String name;
  final String? description;
  final double price;
  final double discount;
  final int? stock;
  final List<Attribute> attributes;

  Map<String, dynamic> toJson() {
    return {
      'menu_id': menuId,
      'topic': topic,
      'is_sale': isSale,
      'name': name,
      if (description != null && description!.trim().isNotEmpty)
        'description': description,
      'price': price,
      'discount': discount,
      if (stock != null) 'stock': stock,
      'attributes': attributes.map(_attributeToUpdateJson).toList(),
    };
  }
}

Map<String, dynamic> _attributeToCreateJson(Attribute attribute) {
  return {
    'topic': attribute.topic,
    'is_required': attribute.isRequired,
    'is_multiple': attribute.isMultiple,
    'selected_count': attribute.selectedCount,
    'attribute_values': attribute.attributeValues
        .map(_attributeValueToCreateJson)
        .toList(),
  };
}

Map<String, dynamic> _attributeToUpdateJson(Attribute attribute) {
  return {
    if (attribute.attributeId > 0) 'attribute_id': attribute.attributeId,
    'topic': attribute.topic,
    'is_required': attribute.isRequired,
    'is_multiple': attribute.isMultiple,
    'selected_count': attribute.selectedCount,
    'attribute_values': attribute.attributeValues
        .map(_attributeValueToUpdateJson)
        .toList(),
  };
}

Map<String, dynamic> _attributeValueToCreateJson(AttributeValue value) {
  return {
    'topic': value.topic,
    'price': value.price,
  };
}

Map<String, dynamic> _attributeValueToUpdateJson(AttributeValue value) {
  return {
    if (value.attributeValueId > 0) 'attribute_value_id': value.attributeValueId,
    'topic': value.topic,
    'price': value.price,
  };
}
