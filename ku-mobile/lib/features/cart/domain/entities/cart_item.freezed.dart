// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cart_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$CartItem {
  int get cartItemId => throw _privateConstructorUsedError;
  int get menuId => throw _privateConstructorUsedError;
  int get quantity => throw _privateConstructorUsedError;
  String get menuName => throw _privateConstructorUsedError;
  double get menuPrice => throw _privateConstructorUsedError;
  List<CartItemAttributeValue> get attributeValues =>
      throw _privateConstructorUsedError;
  String? get additionalRequest => throw _privateConstructorUsedError;

  /// Create a copy of CartItem
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CartItemCopyWith<CartItem> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CartItemCopyWith<$Res> {
  factory $CartItemCopyWith(CartItem value, $Res Function(CartItem) then) =
      _$CartItemCopyWithImpl<$Res, CartItem>;
  @useResult
  $Res call({
    int cartItemId,
    int menuId,
    int quantity,
    String menuName,
    double menuPrice,
    List<CartItemAttributeValue> attributeValues,
    String? additionalRequest,
  });
}

/// @nodoc
class _$CartItemCopyWithImpl<$Res, $Val extends CartItem>
    implements $CartItemCopyWith<$Res> {
  _$CartItemCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CartItem
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? cartItemId = null,
    Object? menuId = null,
    Object? quantity = null,
    Object? menuName = null,
    Object? menuPrice = null,
    Object? attributeValues = null,
    Object? additionalRequest = freezed,
  }) {
    return _then(
      _value.copyWith(
            cartItemId: null == cartItemId
                ? _value.cartItemId
                : cartItemId // ignore: cast_nullable_to_non_nullable
                      as int,
            menuId: null == menuId
                ? _value.menuId
                : menuId // ignore: cast_nullable_to_non_nullable
                      as int,
            quantity: null == quantity
                ? _value.quantity
                : quantity // ignore: cast_nullable_to_non_nullable
                      as int,
            menuName: null == menuName
                ? _value.menuName
                : menuName // ignore: cast_nullable_to_non_nullable
                      as String,
            menuPrice: null == menuPrice
                ? _value.menuPrice
                : menuPrice // ignore: cast_nullable_to_non_nullable
                      as double,
            attributeValues: null == attributeValues
                ? _value.attributeValues
                : attributeValues // ignore: cast_nullable_to_non_nullable
                      as List<CartItemAttributeValue>,
            additionalRequest: freezed == additionalRequest
                ? _value.additionalRequest
                : additionalRequest // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$CartItemImplCopyWith<$Res>
    implements $CartItemCopyWith<$Res> {
  factory _$$CartItemImplCopyWith(
    _$CartItemImpl value,
    $Res Function(_$CartItemImpl) then,
  ) = __$$CartItemImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int cartItemId,
    int menuId,
    int quantity,
    String menuName,
    double menuPrice,
    List<CartItemAttributeValue> attributeValues,
    String? additionalRequest,
  });
}

/// @nodoc
class __$$CartItemImplCopyWithImpl<$Res>
    extends _$CartItemCopyWithImpl<$Res, _$CartItemImpl>
    implements _$$CartItemImplCopyWith<$Res> {
  __$$CartItemImplCopyWithImpl(
    _$CartItemImpl _value,
    $Res Function(_$CartItemImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of CartItem
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? cartItemId = null,
    Object? menuId = null,
    Object? quantity = null,
    Object? menuName = null,
    Object? menuPrice = null,
    Object? attributeValues = null,
    Object? additionalRequest = freezed,
  }) {
    return _then(
      _$CartItemImpl(
        cartItemId: null == cartItemId
            ? _value.cartItemId
            : cartItemId // ignore: cast_nullable_to_non_nullable
                  as int,
        menuId: null == menuId
            ? _value.menuId
            : menuId // ignore: cast_nullable_to_non_nullable
                  as int,
        quantity: null == quantity
            ? _value.quantity
            : quantity // ignore: cast_nullable_to_non_nullable
                  as int,
        menuName: null == menuName
            ? _value.menuName
            : menuName // ignore: cast_nullable_to_non_nullable
                  as String,
        menuPrice: null == menuPrice
            ? _value.menuPrice
            : menuPrice // ignore: cast_nullable_to_non_nullable
                  as double,
        attributeValues: null == attributeValues
            ? _value._attributeValues
            : attributeValues // ignore: cast_nullable_to_non_nullable
                  as List<CartItemAttributeValue>,
        additionalRequest: freezed == additionalRequest
            ? _value.additionalRequest
            : additionalRequest // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc

class _$CartItemImpl extends _CartItem {
  const _$CartItemImpl({
    required this.cartItemId,
    required this.menuId,
    required this.quantity,
    required this.menuName,
    required this.menuPrice,
    required final List<CartItemAttributeValue> attributeValues,
    this.additionalRequest,
  }) : _attributeValues = attributeValues,
       super._();

  @override
  final int cartItemId;
  @override
  final int menuId;
  @override
  final int quantity;
  @override
  final String menuName;
  @override
  final double menuPrice;
  final List<CartItemAttributeValue> _attributeValues;
  @override
  List<CartItemAttributeValue> get attributeValues {
    if (_attributeValues is EqualUnmodifiableListView) return _attributeValues;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_attributeValues);
  }

  @override
  final String? additionalRequest;

  @override
  String toString() {
    return 'CartItem(cartItemId: $cartItemId, menuId: $menuId, quantity: $quantity, menuName: $menuName, menuPrice: $menuPrice, attributeValues: $attributeValues, additionalRequest: $additionalRequest)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CartItemImpl &&
            (identical(other.cartItemId, cartItemId) ||
                other.cartItemId == cartItemId) &&
            (identical(other.menuId, menuId) || other.menuId == menuId) &&
            (identical(other.quantity, quantity) ||
                other.quantity == quantity) &&
            (identical(other.menuName, menuName) ||
                other.menuName == menuName) &&
            (identical(other.menuPrice, menuPrice) ||
                other.menuPrice == menuPrice) &&
            const DeepCollectionEquality().equals(
              other._attributeValues,
              _attributeValues,
            ) &&
            (identical(other.additionalRequest, additionalRequest) ||
                other.additionalRequest == additionalRequest));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    cartItemId,
    menuId,
    quantity,
    menuName,
    menuPrice,
    const DeepCollectionEquality().hash(_attributeValues),
    additionalRequest,
  );

  /// Create a copy of CartItem
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CartItemImplCopyWith<_$CartItemImpl> get copyWith =>
      __$$CartItemImplCopyWithImpl<_$CartItemImpl>(this, _$identity);
}

abstract class _CartItem extends CartItem {
  const factory _CartItem({
    required final int cartItemId,
    required final int menuId,
    required final int quantity,
    required final String menuName,
    required final double menuPrice,
    required final List<CartItemAttributeValue> attributeValues,
    final String? additionalRequest,
  }) = _$CartItemImpl;
  const _CartItem._() : super._();

  @override
  int get cartItemId;
  @override
  int get menuId;
  @override
  int get quantity;
  @override
  String get menuName;
  @override
  double get menuPrice;
  @override
  List<CartItemAttributeValue> get attributeValues;
  @override
  String? get additionalRequest;

  /// Create a copy of CartItem
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CartItemImplCopyWith<_$CartItemImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
