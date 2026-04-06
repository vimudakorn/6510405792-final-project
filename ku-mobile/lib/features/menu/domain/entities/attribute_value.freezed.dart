// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'attribute_value.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$AttributeValue {
  int get attributeValueId => throw _privateConstructorUsedError;
  String get topic => throw _privateConstructorUsedError;
  double get price => throw _privateConstructorUsedError;

  /// Create a copy of AttributeValue
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $AttributeValueCopyWith<AttributeValue> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AttributeValueCopyWith<$Res> {
  factory $AttributeValueCopyWith(
    AttributeValue value,
    $Res Function(AttributeValue) then,
  ) = _$AttributeValueCopyWithImpl<$Res, AttributeValue>;
  @useResult
  $Res call({int attributeValueId, String topic, double price});
}

/// @nodoc
class _$AttributeValueCopyWithImpl<$Res, $Val extends AttributeValue>
    implements $AttributeValueCopyWith<$Res> {
  _$AttributeValueCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of AttributeValue
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? attributeValueId = null,
    Object? topic = null,
    Object? price = null,
  }) {
    return _then(
      _value.copyWith(
            attributeValueId: null == attributeValueId
                ? _value.attributeValueId
                : attributeValueId // ignore: cast_nullable_to_non_nullable
                      as int,
            topic: null == topic
                ? _value.topic
                : topic // ignore: cast_nullable_to_non_nullable
                      as String,
            price: null == price
                ? _value.price
                : price // ignore: cast_nullable_to_non_nullable
                      as double,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$AttributeValueImplCopyWith<$Res>
    implements $AttributeValueCopyWith<$Res> {
  factory _$$AttributeValueImplCopyWith(
    _$AttributeValueImpl value,
    $Res Function(_$AttributeValueImpl) then,
  ) = __$$AttributeValueImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({int attributeValueId, String topic, double price});
}

/// @nodoc
class __$$AttributeValueImplCopyWithImpl<$Res>
    extends _$AttributeValueCopyWithImpl<$Res, _$AttributeValueImpl>
    implements _$$AttributeValueImplCopyWith<$Res> {
  __$$AttributeValueImplCopyWithImpl(
    _$AttributeValueImpl _value,
    $Res Function(_$AttributeValueImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of AttributeValue
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? attributeValueId = null,
    Object? topic = null,
    Object? price = null,
  }) {
    return _then(
      _$AttributeValueImpl(
        attributeValueId: null == attributeValueId
            ? _value.attributeValueId
            : attributeValueId // ignore: cast_nullable_to_non_nullable
                  as int,
        topic: null == topic
            ? _value.topic
            : topic // ignore: cast_nullable_to_non_nullable
                  as String,
        price: null == price
            ? _value.price
            : price // ignore: cast_nullable_to_non_nullable
                  as double,
      ),
    );
  }
}

/// @nodoc

class _$AttributeValueImpl extends _AttributeValue {
  const _$AttributeValueImpl({
    required this.attributeValueId,
    required this.topic,
    required this.price,
  }) : super._();

  @override
  final int attributeValueId;
  @override
  final String topic;
  @override
  final double price;

  @override
  String toString() {
    return 'AttributeValue(attributeValueId: $attributeValueId, topic: $topic, price: $price)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AttributeValueImpl &&
            (identical(other.attributeValueId, attributeValueId) ||
                other.attributeValueId == attributeValueId) &&
            (identical(other.topic, topic) || other.topic == topic) &&
            (identical(other.price, price) || other.price == price));
  }

  @override
  int get hashCode => Object.hash(runtimeType, attributeValueId, topic, price);

  /// Create a copy of AttributeValue
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AttributeValueImplCopyWith<_$AttributeValueImpl> get copyWith =>
      __$$AttributeValueImplCopyWithImpl<_$AttributeValueImpl>(
        this,
        _$identity,
      );
}

abstract class _AttributeValue extends AttributeValue {
  const factory _AttributeValue({
    required final int attributeValueId,
    required final String topic,
    required final double price,
  }) = _$AttributeValueImpl;
  const _AttributeValue._() : super._();

  @override
  int get attributeValueId;
  @override
  String get topic;
  @override
  double get price;

  /// Create a copy of AttributeValue
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AttributeValueImplCopyWith<_$AttributeValueImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
