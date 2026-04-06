// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cart_item_upsert_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$CartItemUpsertRequest {
  int? get cartItemId => throw _privateConstructorUsedError;
  int get menuId => throw _privateConstructorUsedError;
  int get quantity => throw _privateConstructorUsedError;
  List<CartItemAttributeValueUpsert> get attributeValues =>
      throw _privateConstructorUsedError;

  /// Create a copy of CartItemUpsertRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CartItemUpsertRequestCopyWith<CartItemUpsertRequest> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CartItemUpsertRequestCopyWith<$Res> {
  factory $CartItemUpsertRequestCopyWith(
    CartItemUpsertRequest value,
    $Res Function(CartItemUpsertRequest) then,
  ) = _$CartItemUpsertRequestCopyWithImpl<$Res, CartItemUpsertRequest>;
  @useResult
  $Res call({
    int? cartItemId,
    int menuId,
    int quantity,
    List<CartItemAttributeValueUpsert> attributeValues,
  });
}

/// @nodoc
class _$CartItemUpsertRequestCopyWithImpl<
  $Res,
  $Val extends CartItemUpsertRequest
>
    implements $CartItemUpsertRequestCopyWith<$Res> {
  _$CartItemUpsertRequestCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CartItemUpsertRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? cartItemId = freezed,
    Object? menuId = null,
    Object? quantity = null,
    Object? attributeValues = null,
  }) {
    return _then(
      _value.copyWith(
            cartItemId: freezed == cartItemId
                ? _value.cartItemId
                : cartItemId // ignore: cast_nullable_to_non_nullable
                      as int?,
            menuId: null == menuId
                ? _value.menuId
                : menuId // ignore: cast_nullable_to_non_nullable
                      as int,
            quantity: null == quantity
                ? _value.quantity
                : quantity // ignore: cast_nullable_to_non_nullable
                      as int,
            attributeValues: null == attributeValues
                ? _value.attributeValues
                : attributeValues // ignore: cast_nullable_to_non_nullable
                      as List<CartItemAttributeValueUpsert>,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$CartItemUpsertRequestImplCopyWith<$Res>
    implements $CartItemUpsertRequestCopyWith<$Res> {
  factory _$$CartItemUpsertRequestImplCopyWith(
    _$CartItemUpsertRequestImpl value,
    $Res Function(_$CartItemUpsertRequestImpl) then,
  ) = __$$CartItemUpsertRequestImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int? cartItemId,
    int menuId,
    int quantity,
    List<CartItemAttributeValueUpsert> attributeValues,
  });
}

/// @nodoc
class __$$CartItemUpsertRequestImplCopyWithImpl<$Res>
    extends
        _$CartItemUpsertRequestCopyWithImpl<$Res, _$CartItemUpsertRequestImpl>
    implements _$$CartItemUpsertRequestImplCopyWith<$Res> {
  __$$CartItemUpsertRequestImplCopyWithImpl(
    _$CartItemUpsertRequestImpl _value,
    $Res Function(_$CartItemUpsertRequestImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of CartItemUpsertRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? cartItemId = freezed,
    Object? menuId = null,
    Object? quantity = null,
    Object? attributeValues = null,
  }) {
    return _then(
      _$CartItemUpsertRequestImpl(
        cartItemId: freezed == cartItemId
            ? _value.cartItemId
            : cartItemId // ignore: cast_nullable_to_non_nullable
                  as int?,
        menuId: null == menuId
            ? _value.menuId
            : menuId // ignore: cast_nullable_to_non_nullable
                  as int,
        quantity: null == quantity
            ? _value.quantity
            : quantity // ignore: cast_nullable_to_non_nullable
                  as int,
        attributeValues: null == attributeValues
            ? _value._attributeValues
            : attributeValues // ignore: cast_nullable_to_non_nullable
                  as List<CartItemAttributeValueUpsert>,
      ),
    );
  }
}

/// @nodoc

class _$CartItemUpsertRequestImpl extends _CartItemUpsertRequest {
  const _$CartItemUpsertRequestImpl({
    this.cartItemId,
    required this.menuId,
    required this.quantity,
    required final List<CartItemAttributeValueUpsert> attributeValues,
  }) : _attributeValues = attributeValues,
       super._();

  @override
  final int? cartItemId;
  @override
  final int menuId;
  @override
  final int quantity;
  final List<CartItemAttributeValueUpsert> _attributeValues;
  @override
  List<CartItemAttributeValueUpsert> get attributeValues {
    if (_attributeValues is EqualUnmodifiableListView) return _attributeValues;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_attributeValues);
  }

  @override
  String toString() {
    return 'CartItemUpsertRequest(cartItemId: $cartItemId, menuId: $menuId, quantity: $quantity, attributeValues: $attributeValues)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CartItemUpsertRequestImpl &&
            (identical(other.cartItemId, cartItemId) ||
                other.cartItemId == cartItemId) &&
            (identical(other.menuId, menuId) || other.menuId == menuId) &&
            (identical(other.quantity, quantity) ||
                other.quantity == quantity) &&
            const DeepCollectionEquality().equals(
              other._attributeValues,
              _attributeValues,
            ));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    cartItemId,
    menuId,
    quantity,
    const DeepCollectionEquality().hash(_attributeValues),
  );

  /// Create a copy of CartItemUpsertRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CartItemUpsertRequestImplCopyWith<_$CartItemUpsertRequestImpl>
  get copyWith =>
      __$$CartItemUpsertRequestImplCopyWithImpl<_$CartItemUpsertRequestImpl>(
        this,
        _$identity,
      );
}

abstract class _CartItemUpsertRequest extends CartItemUpsertRequest {
  const factory _CartItemUpsertRequest({
    final int? cartItemId,
    required final int menuId,
    required final int quantity,
    required final List<CartItemAttributeValueUpsert> attributeValues,
  }) = _$CartItemUpsertRequestImpl;
  const _CartItemUpsertRequest._() : super._();

  @override
  int? get cartItemId;
  @override
  int get menuId;
  @override
  int get quantity;
  @override
  List<CartItemAttributeValueUpsert> get attributeValues;

  /// Create a copy of CartItemUpsertRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CartItemUpsertRequestImplCopyWith<_$CartItemUpsertRequestImpl>
  get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$CartItemAttributeValueUpsert {
  int get attributeValueId => throw _privateConstructorUsedError;

  /// Create a copy of CartItemAttributeValueUpsert
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CartItemAttributeValueUpsertCopyWith<CartItemAttributeValueUpsert>
  get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CartItemAttributeValueUpsertCopyWith<$Res> {
  factory $CartItemAttributeValueUpsertCopyWith(
    CartItemAttributeValueUpsert value,
    $Res Function(CartItemAttributeValueUpsert) then,
  ) =
      _$CartItemAttributeValueUpsertCopyWithImpl<
        $Res,
        CartItemAttributeValueUpsert
      >;
  @useResult
  $Res call({int attributeValueId});
}

/// @nodoc
class _$CartItemAttributeValueUpsertCopyWithImpl<
  $Res,
  $Val extends CartItemAttributeValueUpsert
>
    implements $CartItemAttributeValueUpsertCopyWith<$Res> {
  _$CartItemAttributeValueUpsertCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CartItemAttributeValueUpsert
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? attributeValueId = null}) {
    return _then(
      _value.copyWith(
            attributeValueId: null == attributeValueId
                ? _value.attributeValueId
                : attributeValueId // ignore: cast_nullable_to_non_nullable
                      as int,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$CartItemAttributeValueUpsertImplCopyWith<$Res>
    implements $CartItemAttributeValueUpsertCopyWith<$Res> {
  factory _$$CartItemAttributeValueUpsertImplCopyWith(
    _$CartItemAttributeValueUpsertImpl value,
    $Res Function(_$CartItemAttributeValueUpsertImpl) then,
  ) = __$$CartItemAttributeValueUpsertImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({int attributeValueId});
}

/// @nodoc
class __$$CartItemAttributeValueUpsertImplCopyWithImpl<$Res>
    extends
        _$CartItemAttributeValueUpsertCopyWithImpl<
          $Res,
          _$CartItemAttributeValueUpsertImpl
        >
    implements _$$CartItemAttributeValueUpsertImplCopyWith<$Res> {
  __$$CartItemAttributeValueUpsertImplCopyWithImpl(
    _$CartItemAttributeValueUpsertImpl _value,
    $Res Function(_$CartItemAttributeValueUpsertImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of CartItemAttributeValueUpsert
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? attributeValueId = null}) {
    return _then(
      _$CartItemAttributeValueUpsertImpl(
        attributeValueId: null == attributeValueId
            ? _value.attributeValueId
            : attributeValueId // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }
}

/// @nodoc

class _$CartItemAttributeValueUpsertImpl extends _CartItemAttributeValueUpsert {
  const _$CartItemAttributeValueUpsertImpl({required this.attributeValueId})
    : super._();

  @override
  final int attributeValueId;

  @override
  String toString() {
    return 'CartItemAttributeValueUpsert(attributeValueId: $attributeValueId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CartItemAttributeValueUpsertImpl &&
            (identical(other.attributeValueId, attributeValueId) ||
                other.attributeValueId == attributeValueId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, attributeValueId);

  /// Create a copy of CartItemAttributeValueUpsert
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CartItemAttributeValueUpsertImplCopyWith<
    _$CartItemAttributeValueUpsertImpl
  >
  get copyWith =>
      __$$CartItemAttributeValueUpsertImplCopyWithImpl<
        _$CartItemAttributeValueUpsertImpl
      >(this, _$identity);
}

abstract class _CartItemAttributeValueUpsert
    extends CartItemAttributeValueUpsert {
  const factory _CartItemAttributeValueUpsert({
    required final int attributeValueId,
  }) = _$CartItemAttributeValueUpsertImpl;
  const _CartItemAttributeValueUpsert._() : super._();

  @override
  int get attributeValueId;

  /// Create a copy of CartItemAttributeValueUpsert
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CartItemAttributeValueUpsertImplCopyWith<
    _$CartItemAttributeValueUpsertImpl
  >
  get copyWith => throw _privateConstructorUsedError;
}
