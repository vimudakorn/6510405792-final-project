// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cart_item_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$CartItemResponse {
  int get cartItemId => throw _privateConstructorUsedError;
  int get menuId => throw _privateConstructorUsedError;
  String get menuName => throw _privateConstructorUsedError;
  double get menuPrice => throw _privateConstructorUsedError;
  int get quantity => throw _privateConstructorUsedError;
  List<CartItemAttributeValueResponse> get cartItemAttributeValues =>
      throw _privateConstructorUsedError;
  String? get additionalRequest => throw _privateConstructorUsedError;

  /// Create a copy of CartItemResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CartItemResponseCopyWith<CartItemResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CartItemResponseCopyWith<$Res> {
  factory $CartItemResponseCopyWith(
    CartItemResponse value,
    $Res Function(CartItemResponse) then,
  ) = _$CartItemResponseCopyWithImpl<$Res, CartItemResponse>;
  @useResult
  $Res call({
    int cartItemId,
    int menuId,
    String menuName,
    double menuPrice,
    int quantity,
    List<CartItemAttributeValueResponse> cartItemAttributeValues,
    String? additionalRequest,
  });
}

/// @nodoc
class _$CartItemResponseCopyWithImpl<$Res, $Val extends CartItemResponse>
    implements $CartItemResponseCopyWith<$Res> {
  _$CartItemResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CartItemResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? cartItemId = null,
    Object? menuId = null,
    Object? menuName = null,
    Object? menuPrice = null,
    Object? quantity = null,
    Object? cartItemAttributeValues = null,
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
            menuName: null == menuName
                ? _value.menuName
                : menuName // ignore: cast_nullable_to_non_nullable
                      as String,
            menuPrice: null == menuPrice
                ? _value.menuPrice
                : menuPrice // ignore: cast_nullable_to_non_nullable
                      as double,
            quantity: null == quantity
                ? _value.quantity
                : quantity // ignore: cast_nullable_to_non_nullable
                      as int,
            cartItemAttributeValues: null == cartItemAttributeValues
                ? _value.cartItemAttributeValues
                : cartItemAttributeValues // ignore: cast_nullable_to_non_nullable
                      as List<CartItemAttributeValueResponse>,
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
abstract class _$$CartItemResponseImplCopyWith<$Res>
    implements $CartItemResponseCopyWith<$Res> {
  factory _$$CartItemResponseImplCopyWith(
    _$CartItemResponseImpl value,
    $Res Function(_$CartItemResponseImpl) then,
  ) = __$$CartItemResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int cartItemId,
    int menuId,
    String menuName,
    double menuPrice,
    int quantity,
    List<CartItemAttributeValueResponse> cartItemAttributeValues,
    String? additionalRequest,
  });
}

/// @nodoc
class __$$CartItemResponseImplCopyWithImpl<$Res>
    extends _$CartItemResponseCopyWithImpl<$Res, _$CartItemResponseImpl>
    implements _$$CartItemResponseImplCopyWith<$Res> {
  __$$CartItemResponseImplCopyWithImpl(
    _$CartItemResponseImpl _value,
    $Res Function(_$CartItemResponseImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of CartItemResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? cartItemId = null,
    Object? menuId = null,
    Object? menuName = null,
    Object? menuPrice = null,
    Object? quantity = null,
    Object? cartItemAttributeValues = null,
    Object? additionalRequest = freezed,
  }) {
    return _then(
      _$CartItemResponseImpl(
        cartItemId: null == cartItemId
            ? _value.cartItemId
            : cartItemId // ignore: cast_nullable_to_non_nullable
                  as int,
        menuId: null == menuId
            ? _value.menuId
            : menuId // ignore: cast_nullable_to_non_nullable
                  as int,
        menuName: null == menuName
            ? _value.menuName
            : menuName // ignore: cast_nullable_to_non_nullable
                  as String,
        menuPrice: null == menuPrice
            ? _value.menuPrice
            : menuPrice // ignore: cast_nullable_to_non_nullable
                  as double,
        quantity: null == quantity
            ? _value.quantity
            : quantity // ignore: cast_nullable_to_non_nullable
                  as int,
        cartItemAttributeValues: null == cartItemAttributeValues
            ? _value._cartItemAttributeValues
            : cartItemAttributeValues // ignore: cast_nullable_to_non_nullable
                  as List<CartItemAttributeValueResponse>,
        additionalRequest: freezed == additionalRequest
            ? _value.additionalRequest
            : additionalRequest // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc

class _$CartItemResponseImpl extends _CartItemResponse {
  const _$CartItemResponseImpl({
    required this.cartItemId,
    required this.menuId,
    required this.menuName,
    required this.menuPrice,
    required this.quantity,
    required final List<CartItemAttributeValueResponse> cartItemAttributeValues,
    this.additionalRequest,
  }) : _cartItemAttributeValues = cartItemAttributeValues,
       super._();

  @override
  final int cartItemId;
  @override
  final int menuId;
  @override
  final String menuName;
  @override
  final double menuPrice;
  @override
  final int quantity;
  final List<CartItemAttributeValueResponse> _cartItemAttributeValues;
  @override
  List<CartItemAttributeValueResponse> get cartItemAttributeValues {
    if (_cartItemAttributeValues is EqualUnmodifiableListView)
      return _cartItemAttributeValues;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_cartItemAttributeValues);
  }

  @override
  final String? additionalRequest;

  @override
  String toString() {
    return 'CartItemResponse(cartItemId: $cartItemId, menuId: $menuId, menuName: $menuName, menuPrice: $menuPrice, quantity: $quantity, cartItemAttributeValues: $cartItemAttributeValues, additionalRequest: $additionalRequest)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CartItemResponseImpl &&
            (identical(other.cartItemId, cartItemId) ||
                other.cartItemId == cartItemId) &&
            (identical(other.menuId, menuId) || other.menuId == menuId) &&
            (identical(other.menuName, menuName) ||
                other.menuName == menuName) &&
            (identical(other.menuPrice, menuPrice) ||
                other.menuPrice == menuPrice) &&
            (identical(other.quantity, quantity) ||
                other.quantity == quantity) &&
            const DeepCollectionEquality().equals(
              other._cartItemAttributeValues,
              _cartItemAttributeValues,
            ) &&
            (identical(other.additionalRequest, additionalRequest) ||
                other.additionalRequest == additionalRequest));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    cartItemId,
    menuId,
    menuName,
    menuPrice,
    quantity,
    const DeepCollectionEquality().hash(_cartItemAttributeValues),
    additionalRequest,
  );

  /// Create a copy of CartItemResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CartItemResponseImplCopyWith<_$CartItemResponseImpl> get copyWith =>
      __$$CartItemResponseImplCopyWithImpl<_$CartItemResponseImpl>(
        this,
        _$identity,
      );
}

abstract class _CartItemResponse extends CartItemResponse {
  const factory _CartItemResponse({
    required final int cartItemId,
    required final int menuId,
    required final String menuName,
    required final double menuPrice,
    required final int quantity,
    required final List<CartItemAttributeValueResponse> cartItemAttributeValues,
    final String? additionalRequest,
  }) = _$CartItemResponseImpl;
  const _CartItemResponse._() : super._();

  @override
  int get cartItemId;
  @override
  int get menuId;
  @override
  String get menuName;
  @override
  double get menuPrice;
  @override
  int get quantity;
  @override
  List<CartItemAttributeValueResponse> get cartItemAttributeValues;
  @override
  String? get additionalRequest;

  /// Create a copy of CartItemResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CartItemResponseImplCopyWith<_$CartItemResponseImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
