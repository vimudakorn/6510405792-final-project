// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cart_item_update_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$CartItemUpdateRequest {
  int get quantity => throw _privateConstructorUsedError;
  List<CartItemAttributeValueUpsert> get attributeValues =>
      throw _privateConstructorUsedError;
  String? get additionalRequest => throw _privateConstructorUsedError;

  /// Create a copy of CartItemUpdateRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CartItemUpdateRequestCopyWith<CartItemUpdateRequest> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CartItemUpdateRequestCopyWith<$Res> {
  factory $CartItemUpdateRequestCopyWith(
    CartItemUpdateRequest value,
    $Res Function(CartItemUpdateRequest) then,
  ) = _$CartItemUpdateRequestCopyWithImpl<$Res, CartItemUpdateRequest>;
  @useResult
  $Res call({
    int quantity,
    List<CartItemAttributeValueUpsert> attributeValues,
    String? additionalRequest,
  });
}

/// @nodoc
class _$CartItemUpdateRequestCopyWithImpl<
  $Res,
  $Val extends CartItemUpdateRequest
>
    implements $CartItemUpdateRequestCopyWith<$Res> {
  _$CartItemUpdateRequestCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CartItemUpdateRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? quantity = null,
    Object? attributeValues = null,
    Object? additionalRequest = freezed,
  }) {
    return _then(
      _value.copyWith(
            quantity: null == quantity
                ? _value.quantity
                : quantity // ignore: cast_nullable_to_non_nullable
                      as int,
            attributeValues: null == attributeValues
                ? _value.attributeValues
                : attributeValues // ignore: cast_nullable_to_non_nullable
                      as List<CartItemAttributeValueUpsert>,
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
abstract class _$$CartItemUpdateRequestImplCopyWith<$Res>
    implements $CartItemUpdateRequestCopyWith<$Res> {
  factory _$$CartItemUpdateRequestImplCopyWith(
    _$CartItemUpdateRequestImpl value,
    $Res Function(_$CartItemUpdateRequestImpl) then,
  ) = __$$CartItemUpdateRequestImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int quantity,
    List<CartItemAttributeValueUpsert> attributeValues,
    String? additionalRequest,
  });
}

/// @nodoc
class __$$CartItemUpdateRequestImplCopyWithImpl<$Res>
    extends
        _$CartItemUpdateRequestCopyWithImpl<$Res, _$CartItemUpdateRequestImpl>
    implements _$$CartItemUpdateRequestImplCopyWith<$Res> {
  __$$CartItemUpdateRequestImplCopyWithImpl(
    _$CartItemUpdateRequestImpl _value,
    $Res Function(_$CartItemUpdateRequestImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of CartItemUpdateRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? quantity = null,
    Object? attributeValues = null,
    Object? additionalRequest = freezed,
  }) {
    return _then(
      _$CartItemUpdateRequestImpl(
        quantity: null == quantity
            ? _value.quantity
            : quantity // ignore: cast_nullable_to_non_nullable
                  as int,
        attributeValues: null == attributeValues
            ? _value._attributeValues
            : attributeValues // ignore: cast_nullable_to_non_nullable
                  as List<CartItemAttributeValueUpsert>,
        additionalRequest: freezed == additionalRequest
            ? _value.additionalRequest
            : additionalRequest // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc

class _$CartItemUpdateRequestImpl extends _CartItemUpdateRequest {
  const _$CartItemUpdateRequestImpl({
    required this.quantity,
    required final List<CartItemAttributeValueUpsert> attributeValues,
    this.additionalRequest,
  }) : _attributeValues = attributeValues,
       super._();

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
  final String? additionalRequest;

  @override
  String toString() {
    return 'CartItemUpdateRequest(quantity: $quantity, attributeValues: $attributeValues, additionalRequest: $additionalRequest)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CartItemUpdateRequestImpl &&
            (identical(other.quantity, quantity) ||
                other.quantity == quantity) &&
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
    quantity,
    const DeepCollectionEquality().hash(_attributeValues),
    additionalRequest,
  );

  /// Create a copy of CartItemUpdateRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CartItemUpdateRequestImplCopyWith<_$CartItemUpdateRequestImpl>
  get copyWith =>
      __$$CartItemUpdateRequestImplCopyWithImpl<_$CartItemUpdateRequestImpl>(
        this,
        _$identity,
      );
}

abstract class _CartItemUpdateRequest extends CartItemUpdateRequest {
  const factory _CartItemUpdateRequest({
    required final int quantity,
    required final List<CartItemAttributeValueUpsert> attributeValues,
    final String? additionalRequest,
  }) = _$CartItemUpdateRequestImpl;
  const _CartItemUpdateRequest._() : super._();

  @override
  int get quantity;
  @override
  List<CartItemAttributeValueUpsert> get attributeValues;
  @override
  String? get additionalRequest;

  /// Create a copy of CartItemUpdateRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CartItemUpdateRequestImplCopyWith<_$CartItemUpdateRequestImpl>
  get copyWith => throw _privateConstructorUsedError;
}
