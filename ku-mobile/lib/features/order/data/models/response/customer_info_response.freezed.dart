// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'customer_info_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$CustomerInfoResponse {
  String get customerId => throw _privateConstructorUsedError;
  String get customerFullName => throw _privateConstructorUsedError;
  String get customerPhoneNumber => throw _privateConstructorUsedError;
  String? get shippingAddress => throw _privateConstructorUsedError;
  String get shippingAddressName => throw _privateConstructorUsedError;
  String? get shippingAddressNote => throw _privateConstructorUsedError;

  /// Create a copy of CustomerInfoResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CustomerInfoResponseCopyWith<CustomerInfoResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CustomerInfoResponseCopyWith<$Res> {
  factory $CustomerInfoResponseCopyWith(
    CustomerInfoResponse value,
    $Res Function(CustomerInfoResponse) then,
  ) = _$CustomerInfoResponseCopyWithImpl<$Res, CustomerInfoResponse>;
  @useResult
  $Res call({
    String customerId,
    String customerFullName,
    String customerPhoneNumber,
    String? shippingAddress,
    String shippingAddressName,
    String? shippingAddressNote,
  });
}

/// @nodoc
class _$CustomerInfoResponseCopyWithImpl<
  $Res,
  $Val extends CustomerInfoResponse
>
    implements $CustomerInfoResponseCopyWith<$Res> {
  _$CustomerInfoResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CustomerInfoResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? customerId = null,
    Object? customerFullName = null,
    Object? customerPhoneNumber = null,
    Object? shippingAddress = freezed,
    Object? shippingAddressName = null,
    Object? shippingAddressNote = freezed,
  }) {
    return _then(
      _value.copyWith(
            customerId: null == customerId
                ? _value.customerId
                : customerId // ignore: cast_nullable_to_non_nullable
                      as String,
            customerFullName: null == customerFullName
                ? _value.customerFullName
                : customerFullName // ignore: cast_nullable_to_non_nullable
                      as String,
            customerPhoneNumber: null == customerPhoneNumber
                ? _value.customerPhoneNumber
                : customerPhoneNumber // ignore: cast_nullable_to_non_nullable
                      as String,
            shippingAddress: freezed == shippingAddress
                ? _value.shippingAddress
                : shippingAddress // ignore: cast_nullable_to_non_nullable
                      as String?,
            shippingAddressName: null == shippingAddressName
                ? _value.shippingAddressName
                : shippingAddressName // ignore: cast_nullable_to_non_nullable
                      as String,
            shippingAddressNote: freezed == shippingAddressNote
                ? _value.shippingAddressNote
                : shippingAddressNote // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$CustomerInfoResponseImplCopyWith<$Res>
    implements $CustomerInfoResponseCopyWith<$Res> {
  factory _$$CustomerInfoResponseImplCopyWith(
    _$CustomerInfoResponseImpl value,
    $Res Function(_$CustomerInfoResponseImpl) then,
  ) = __$$CustomerInfoResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String customerId,
    String customerFullName,
    String customerPhoneNumber,
    String? shippingAddress,
    String shippingAddressName,
    String? shippingAddressNote,
  });
}

/// @nodoc
class __$$CustomerInfoResponseImplCopyWithImpl<$Res>
    extends _$CustomerInfoResponseCopyWithImpl<$Res, _$CustomerInfoResponseImpl>
    implements _$$CustomerInfoResponseImplCopyWith<$Res> {
  __$$CustomerInfoResponseImplCopyWithImpl(
    _$CustomerInfoResponseImpl _value,
    $Res Function(_$CustomerInfoResponseImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of CustomerInfoResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? customerId = null,
    Object? customerFullName = null,
    Object? customerPhoneNumber = null,
    Object? shippingAddress = freezed,
    Object? shippingAddressName = null,
    Object? shippingAddressNote = freezed,
  }) {
    return _then(
      _$CustomerInfoResponseImpl(
        customerId: null == customerId
            ? _value.customerId
            : customerId // ignore: cast_nullable_to_non_nullable
                  as String,
        customerFullName: null == customerFullName
            ? _value.customerFullName
            : customerFullName // ignore: cast_nullable_to_non_nullable
                  as String,
        customerPhoneNumber: null == customerPhoneNumber
            ? _value.customerPhoneNumber
            : customerPhoneNumber // ignore: cast_nullable_to_non_nullable
                  as String,
        shippingAddress: freezed == shippingAddress
            ? _value.shippingAddress
            : shippingAddress // ignore: cast_nullable_to_non_nullable
                  as String?,
        shippingAddressName: null == shippingAddressName
            ? _value.shippingAddressName
            : shippingAddressName // ignore: cast_nullable_to_non_nullable
                  as String,
        shippingAddressNote: freezed == shippingAddressNote
            ? _value.shippingAddressNote
            : shippingAddressNote // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc

class _$CustomerInfoResponseImpl extends _CustomerInfoResponse {
  const _$CustomerInfoResponseImpl({
    required this.customerId,
    required this.customerFullName,
    required this.customerPhoneNumber,
    this.shippingAddress,
    required this.shippingAddressName,
    this.shippingAddressNote,
  }) : super._();

  @override
  final String customerId;
  @override
  final String customerFullName;
  @override
  final String customerPhoneNumber;
  @override
  final String? shippingAddress;
  @override
  final String shippingAddressName;
  @override
  final String? shippingAddressNote;

  @override
  String toString() {
    return 'CustomerInfoResponse(customerId: $customerId, customerFullName: $customerFullName, customerPhoneNumber: $customerPhoneNumber, shippingAddress: $shippingAddress, shippingAddressName: $shippingAddressName, shippingAddressNote: $shippingAddressNote)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CustomerInfoResponseImpl &&
            (identical(other.customerId, customerId) ||
                other.customerId == customerId) &&
            (identical(other.customerFullName, customerFullName) ||
                other.customerFullName == customerFullName) &&
            (identical(other.customerPhoneNumber, customerPhoneNumber) ||
                other.customerPhoneNumber == customerPhoneNumber) &&
            (identical(other.shippingAddress, shippingAddress) ||
                other.shippingAddress == shippingAddress) &&
            (identical(other.shippingAddressName, shippingAddressName) ||
                other.shippingAddressName == shippingAddressName) &&
            (identical(other.shippingAddressNote, shippingAddressNote) ||
                other.shippingAddressNote == shippingAddressNote));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    customerId,
    customerFullName,
    customerPhoneNumber,
    shippingAddress,
    shippingAddressName,
    shippingAddressNote,
  );

  /// Create a copy of CustomerInfoResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CustomerInfoResponseImplCopyWith<_$CustomerInfoResponseImpl>
  get copyWith =>
      __$$CustomerInfoResponseImplCopyWithImpl<_$CustomerInfoResponseImpl>(
        this,
        _$identity,
      );
}

abstract class _CustomerInfoResponse extends CustomerInfoResponse {
  const factory _CustomerInfoResponse({
    required final String customerId,
    required final String customerFullName,
    required final String customerPhoneNumber,
    final String? shippingAddress,
    required final String shippingAddressName,
    final String? shippingAddressNote,
  }) = _$CustomerInfoResponseImpl;
  const _CustomerInfoResponse._() : super._();

  @override
  String get customerId;
  @override
  String get customerFullName;
  @override
  String get customerPhoneNumber;
  @override
  String? get shippingAddress;
  @override
  String get shippingAddressName;
  @override
  String? get shippingAddressNote;

  /// Create a copy of CustomerInfoResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CustomerInfoResponseImplCopyWith<_$CustomerInfoResponseImpl>
  get copyWith => throw _privateConstructorUsedError;
}
