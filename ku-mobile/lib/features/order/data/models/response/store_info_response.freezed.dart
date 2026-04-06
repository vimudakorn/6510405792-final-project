// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'store_info_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$StoreInfoResponse {
  int get storeId => throw _privateConstructorUsedError;
  String get storeName => throw _privateConstructorUsedError;
  String get phoneNumber => throw _privateConstructorUsedError;
  String get address => throw _privateConstructorUsedError;

  /// Create a copy of StoreInfoResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $StoreInfoResponseCopyWith<StoreInfoResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $StoreInfoResponseCopyWith<$Res> {
  factory $StoreInfoResponseCopyWith(
    StoreInfoResponse value,
    $Res Function(StoreInfoResponse) then,
  ) = _$StoreInfoResponseCopyWithImpl<$Res, StoreInfoResponse>;
  @useResult
  $Res call({
    int storeId,
    String storeName,
    String phoneNumber,
    String address,
  });
}

/// @nodoc
class _$StoreInfoResponseCopyWithImpl<$Res, $Val extends StoreInfoResponse>
    implements $StoreInfoResponseCopyWith<$Res> {
  _$StoreInfoResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of StoreInfoResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? storeId = null,
    Object? storeName = null,
    Object? phoneNumber = null,
    Object? address = null,
  }) {
    return _then(
      _value.copyWith(
            storeId: null == storeId
                ? _value.storeId
                : storeId // ignore: cast_nullable_to_non_nullable
                      as int,
            storeName: null == storeName
                ? _value.storeName
                : storeName // ignore: cast_nullable_to_non_nullable
                      as String,
            phoneNumber: null == phoneNumber
                ? _value.phoneNumber
                : phoneNumber // ignore: cast_nullable_to_non_nullable
                      as String,
            address: null == address
                ? _value.address
                : address // ignore: cast_nullable_to_non_nullable
                      as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$StoreInfoResponseImplCopyWith<$Res>
    implements $StoreInfoResponseCopyWith<$Res> {
  factory _$$StoreInfoResponseImplCopyWith(
    _$StoreInfoResponseImpl value,
    $Res Function(_$StoreInfoResponseImpl) then,
  ) = __$$StoreInfoResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int storeId,
    String storeName,
    String phoneNumber,
    String address,
  });
}

/// @nodoc
class __$$StoreInfoResponseImplCopyWithImpl<$Res>
    extends _$StoreInfoResponseCopyWithImpl<$Res, _$StoreInfoResponseImpl>
    implements _$$StoreInfoResponseImplCopyWith<$Res> {
  __$$StoreInfoResponseImplCopyWithImpl(
    _$StoreInfoResponseImpl _value,
    $Res Function(_$StoreInfoResponseImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of StoreInfoResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? storeId = null,
    Object? storeName = null,
    Object? phoneNumber = null,
    Object? address = null,
  }) {
    return _then(
      _$StoreInfoResponseImpl(
        storeId: null == storeId
            ? _value.storeId
            : storeId // ignore: cast_nullable_to_non_nullable
                  as int,
        storeName: null == storeName
            ? _value.storeName
            : storeName // ignore: cast_nullable_to_non_nullable
                  as String,
        phoneNumber: null == phoneNumber
            ? _value.phoneNumber
            : phoneNumber // ignore: cast_nullable_to_non_nullable
                  as String,
        address: null == address
            ? _value.address
            : address // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc

class _$StoreInfoResponseImpl extends _StoreInfoResponse {
  const _$StoreInfoResponseImpl({
    required this.storeId,
    required this.storeName,
    required this.phoneNumber,
    required this.address,
  }) : super._();

  @override
  final int storeId;
  @override
  final String storeName;
  @override
  final String phoneNumber;
  @override
  final String address;

  @override
  String toString() {
    return 'StoreInfoResponse(storeId: $storeId, storeName: $storeName, phoneNumber: $phoneNumber, address: $address)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$StoreInfoResponseImpl &&
            (identical(other.storeId, storeId) || other.storeId == storeId) &&
            (identical(other.storeName, storeName) ||
                other.storeName == storeName) &&
            (identical(other.phoneNumber, phoneNumber) ||
                other.phoneNumber == phoneNumber) &&
            (identical(other.address, address) || other.address == address));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, storeId, storeName, phoneNumber, address);

  /// Create a copy of StoreInfoResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$StoreInfoResponseImplCopyWith<_$StoreInfoResponseImpl> get copyWith =>
      __$$StoreInfoResponseImplCopyWithImpl<_$StoreInfoResponseImpl>(
        this,
        _$identity,
      );
}

abstract class _StoreInfoResponse extends StoreInfoResponse {
  const factory _StoreInfoResponse({
    required final int storeId,
    required final String storeName,
    required final String phoneNumber,
    required final String address,
  }) = _$StoreInfoResponseImpl;
  const _StoreInfoResponse._() : super._();

  @override
  int get storeId;
  @override
  String get storeName;
  @override
  String get phoneNumber;
  @override
  String get address;

  /// Create a copy of StoreInfoResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$StoreInfoResponseImplCopyWith<_$StoreInfoResponseImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
