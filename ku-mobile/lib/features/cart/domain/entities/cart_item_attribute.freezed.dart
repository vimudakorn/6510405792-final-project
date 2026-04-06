// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cart_item_attribute.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$CartItemAttribute {
  int get cartItemAttributeId => throw _privateConstructorUsedError;
  int get cartItemId => throw _privateConstructorUsedError;
  int get attributeId => throw _privateConstructorUsedError;

  /// Create a copy of CartItemAttribute
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CartItemAttributeCopyWith<CartItemAttribute> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CartItemAttributeCopyWith<$Res> {
  factory $CartItemAttributeCopyWith(
    CartItemAttribute value,
    $Res Function(CartItemAttribute) then,
  ) = _$CartItemAttributeCopyWithImpl<$Res, CartItemAttribute>;
  @useResult
  $Res call({int cartItemAttributeId, int cartItemId, int attributeId});
}

/// @nodoc
class _$CartItemAttributeCopyWithImpl<$Res, $Val extends CartItemAttribute>
    implements $CartItemAttributeCopyWith<$Res> {
  _$CartItemAttributeCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CartItemAttribute
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? cartItemAttributeId = null,
    Object? cartItemId = null,
    Object? attributeId = null,
  }) {
    return _then(
      _value.copyWith(
            cartItemAttributeId: null == cartItemAttributeId
                ? _value.cartItemAttributeId
                : cartItemAttributeId // ignore: cast_nullable_to_non_nullable
                      as int,
            cartItemId: null == cartItemId
                ? _value.cartItemId
                : cartItemId // ignore: cast_nullable_to_non_nullable
                      as int,
            attributeId: null == attributeId
                ? _value.attributeId
                : attributeId // ignore: cast_nullable_to_non_nullable
                      as int,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$CartItemAttributeImplCopyWith<$Res>
    implements $CartItemAttributeCopyWith<$Res> {
  factory _$$CartItemAttributeImplCopyWith(
    _$CartItemAttributeImpl value,
    $Res Function(_$CartItemAttributeImpl) then,
  ) = __$$CartItemAttributeImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({int cartItemAttributeId, int cartItemId, int attributeId});
}

/// @nodoc
class __$$CartItemAttributeImplCopyWithImpl<$Res>
    extends _$CartItemAttributeCopyWithImpl<$Res, _$CartItemAttributeImpl>
    implements _$$CartItemAttributeImplCopyWith<$Res> {
  __$$CartItemAttributeImplCopyWithImpl(
    _$CartItemAttributeImpl _value,
    $Res Function(_$CartItemAttributeImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of CartItemAttribute
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? cartItemAttributeId = null,
    Object? cartItemId = null,
    Object? attributeId = null,
  }) {
    return _then(
      _$CartItemAttributeImpl(
        cartItemAttributeId: null == cartItemAttributeId
            ? _value.cartItemAttributeId
            : cartItemAttributeId // ignore: cast_nullable_to_non_nullable
                  as int,
        cartItemId: null == cartItemId
            ? _value.cartItemId
            : cartItemId // ignore: cast_nullable_to_non_nullable
                  as int,
        attributeId: null == attributeId
            ? _value.attributeId
            : attributeId // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }
}

/// @nodoc

class _$CartItemAttributeImpl implements _CartItemAttribute {
  const _$CartItemAttributeImpl({
    required this.cartItemAttributeId,
    required this.cartItemId,
    required this.attributeId,
  });

  @override
  final int cartItemAttributeId;
  @override
  final int cartItemId;
  @override
  final int attributeId;

  @override
  String toString() {
    return 'CartItemAttribute(cartItemAttributeId: $cartItemAttributeId, cartItemId: $cartItemId, attributeId: $attributeId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CartItemAttributeImpl &&
            (identical(other.cartItemAttributeId, cartItemAttributeId) ||
                other.cartItemAttributeId == cartItemAttributeId) &&
            (identical(other.cartItemId, cartItemId) ||
                other.cartItemId == cartItemId) &&
            (identical(other.attributeId, attributeId) ||
                other.attributeId == attributeId));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, cartItemAttributeId, cartItemId, attributeId);

  /// Create a copy of CartItemAttribute
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CartItemAttributeImplCopyWith<_$CartItemAttributeImpl> get copyWith =>
      __$$CartItemAttributeImplCopyWithImpl<_$CartItemAttributeImpl>(
        this,
        _$identity,
      );
}

abstract class _CartItemAttribute implements CartItemAttribute {
  const factory _CartItemAttribute({
    required final int cartItemAttributeId,
    required final int cartItemId,
    required final int attributeId,
  }) = _$CartItemAttributeImpl;

  @override
  int get cartItemAttributeId;
  @override
  int get cartItemId;
  @override
  int get attributeId;

  /// Create a copy of CartItemAttribute
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CartItemAttributeImplCopyWith<_$CartItemAttributeImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
