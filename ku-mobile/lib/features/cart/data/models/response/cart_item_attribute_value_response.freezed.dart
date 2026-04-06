// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cart_item_attribute_value_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$CartItemAttributeValueResponse {
  int get cartItemAttributeValueId => throw _privateConstructorUsedError;
  int get attributeValueId => throw _privateConstructorUsedError;
  String get attributeValueTopic => throw _privateConstructorUsedError;
  double get attributeValuePrice => throw _privateConstructorUsedError;
  bool get isActive => throw _privateConstructorUsedError;

  /// Create a copy of CartItemAttributeValueResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CartItemAttributeValueResponseCopyWith<CartItemAttributeValueResponse>
  get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CartItemAttributeValueResponseCopyWith<$Res> {
  factory $CartItemAttributeValueResponseCopyWith(
    CartItemAttributeValueResponse value,
    $Res Function(CartItemAttributeValueResponse) then,
  ) =
      _$CartItemAttributeValueResponseCopyWithImpl<
        $Res,
        CartItemAttributeValueResponse
      >;
  @useResult
  $Res call({
    int cartItemAttributeValueId,
    int attributeValueId,
    String attributeValueTopic,
    double attributeValuePrice,
    bool isActive,
  });
}

/// @nodoc
class _$CartItemAttributeValueResponseCopyWithImpl<
  $Res,
  $Val extends CartItemAttributeValueResponse
>
    implements $CartItemAttributeValueResponseCopyWith<$Res> {
  _$CartItemAttributeValueResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CartItemAttributeValueResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? cartItemAttributeValueId = null,
    Object? attributeValueId = null,
    Object? attributeValueTopic = null,
    Object? attributeValuePrice = null,
    Object? isActive = null,
  }) {
    return _then(
      _value.copyWith(
            cartItemAttributeValueId: null == cartItemAttributeValueId
                ? _value.cartItemAttributeValueId
                : cartItemAttributeValueId // ignore: cast_nullable_to_non_nullable
                      as int,
            attributeValueId: null == attributeValueId
                ? _value.attributeValueId
                : attributeValueId // ignore: cast_nullable_to_non_nullable
                      as int,
            attributeValueTopic: null == attributeValueTopic
                ? _value.attributeValueTopic
                : attributeValueTopic // ignore: cast_nullable_to_non_nullable
                      as String,
            attributeValuePrice: null == attributeValuePrice
                ? _value.attributeValuePrice
                : attributeValuePrice // ignore: cast_nullable_to_non_nullable
                      as double,
            isActive: null == isActive
                ? _value.isActive
                : isActive // ignore: cast_nullable_to_non_nullable
                      as bool,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$CartItemAttributeValueResponseImplCopyWith<$Res>
    implements $CartItemAttributeValueResponseCopyWith<$Res> {
  factory _$$CartItemAttributeValueResponseImplCopyWith(
    _$CartItemAttributeValueResponseImpl value,
    $Res Function(_$CartItemAttributeValueResponseImpl) then,
  ) = __$$CartItemAttributeValueResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int cartItemAttributeValueId,
    int attributeValueId,
    String attributeValueTopic,
    double attributeValuePrice,
    bool isActive,
  });
}

/// @nodoc
class __$$CartItemAttributeValueResponseImplCopyWithImpl<$Res>
    extends
        _$CartItemAttributeValueResponseCopyWithImpl<
          $Res,
          _$CartItemAttributeValueResponseImpl
        >
    implements _$$CartItemAttributeValueResponseImplCopyWith<$Res> {
  __$$CartItemAttributeValueResponseImplCopyWithImpl(
    _$CartItemAttributeValueResponseImpl _value,
    $Res Function(_$CartItemAttributeValueResponseImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of CartItemAttributeValueResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? cartItemAttributeValueId = null,
    Object? attributeValueId = null,
    Object? attributeValueTopic = null,
    Object? attributeValuePrice = null,
    Object? isActive = null,
  }) {
    return _then(
      _$CartItemAttributeValueResponseImpl(
        cartItemAttributeValueId: null == cartItemAttributeValueId
            ? _value.cartItemAttributeValueId
            : cartItemAttributeValueId // ignore: cast_nullable_to_non_nullable
                  as int,
        attributeValueId: null == attributeValueId
            ? _value.attributeValueId
            : attributeValueId // ignore: cast_nullable_to_non_nullable
                  as int,
        attributeValueTopic: null == attributeValueTopic
            ? _value.attributeValueTopic
            : attributeValueTopic // ignore: cast_nullable_to_non_nullable
                  as String,
        attributeValuePrice: null == attributeValuePrice
            ? _value.attributeValuePrice
            : attributeValuePrice // ignore: cast_nullable_to_non_nullable
                  as double,
        isActive: null == isActive
            ? _value.isActive
            : isActive // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }
}

/// @nodoc

class _$CartItemAttributeValueResponseImpl
    extends _CartItemAttributeValueResponse {
  const _$CartItemAttributeValueResponseImpl({
    required this.cartItemAttributeValueId,
    required this.attributeValueId,
    required this.attributeValueTopic,
    required this.attributeValuePrice,
    required this.isActive,
  }) : super._();

  @override
  final int cartItemAttributeValueId;
  @override
  final int attributeValueId;
  @override
  final String attributeValueTopic;
  @override
  final double attributeValuePrice;
  @override
  final bool isActive;

  @override
  String toString() {
    return 'CartItemAttributeValueResponse(cartItemAttributeValueId: $cartItemAttributeValueId, attributeValueId: $attributeValueId, attributeValueTopic: $attributeValueTopic, attributeValuePrice: $attributeValuePrice, isActive: $isActive)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CartItemAttributeValueResponseImpl &&
            (identical(
                  other.cartItemAttributeValueId,
                  cartItemAttributeValueId,
                ) ||
                other.cartItemAttributeValueId == cartItemAttributeValueId) &&
            (identical(other.attributeValueId, attributeValueId) ||
                other.attributeValueId == attributeValueId) &&
            (identical(other.attributeValueTopic, attributeValueTopic) ||
                other.attributeValueTopic == attributeValueTopic) &&
            (identical(other.attributeValuePrice, attributeValuePrice) ||
                other.attributeValuePrice == attributeValuePrice) &&
            (identical(other.isActive, isActive) ||
                other.isActive == isActive));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    cartItemAttributeValueId,
    attributeValueId,
    attributeValueTopic,
    attributeValuePrice,
    isActive,
  );

  /// Create a copy of CartItemAttributeValueResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CartItemAttributeValueResponseImplCopyWith<
    _$CartItemAttributeValueResponseImpl
  >
  get copyWith =>
      __$$CartItemAttributeValueResponseImplCopyWithImpl<
        _$CartItemAttributeValueResponseImpl
      >(this, _$identity);
}

abstract class _CartItemAttributeValueResponse
    extends CartItemAttributeValueResponse {
  const factory _CartItemAttributeValueResponse({
    required final int cartItemAttributeValueId,
    required final int attributeValueId,
    required final String attributeValueTopic,
    required final double attributeValuePrice,
    required final bool isActive,
  }) = _$CartItemAttributeValueResponseImpl;
  const _CartItemAttributeValueResponse._() : super._();

  @override
  int get cartItemAttributeValueId;
  @override
  int get attributeValueId;
  @override
  String get attributeValueTopic;
  @override
  double get attributeValuePrice;
  @override
  bool get isActive;

  /// Create a copy of CartItemAttributeValueResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CartItemAttributeValueResponseImplCopyWith<
    _$CartItemAttributeValueResponseImpl
  >
  get copyWith => throw _privateConstructorUsedError;
}
