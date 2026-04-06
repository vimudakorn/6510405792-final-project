// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'order_status_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$OrderStatusResponse {
  int get orderId => throw _privateConstructorUsedError;
  OrderStatus get status => throw _privateConstructorUsedError;
  StoreInfoResponse get storeInfo => throw _privateConstructorUsedError;
  RiderInfoResponse? get riderInfo => throw _privateConstructorUsedError;
  CustomerInfoResponse get customerInfo => throw _privateConstructorUsedError;

  /// Create a copy of OrderStatusResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $OrderStatusResponseCopyWith<OrderStatusResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $OrderStatusResponseCopyWith<$Res> {
  factory $OrderStatusResponseCopyWith(
    OrderStatusResponse value,
    $Res Function(OrderStatusResponse) then,
  ) = _$OrderStatusResponseCopyWithImpl<$Res, OrderStatusResponse>;
  @useResult
  $Res call({
    int orderId,
    OrderStatus status,
    StoreInfoResponse storeInfo,
    RiderInfoResponse? riderInfo,
    CustomerInfoResponse customerInfo,
  });

  $StoreInfoResponseCopyWith<$Res> get storeInfo;
  $RiderInfoResponseCopyWith<$Res>? get riderInfo;
  $CustomerInfoResponseCopyWith<$Res> get customerInfo;
}

/// @nodoc
class _$OrderStatusResponseCopyWithImpl<$Res, $Val extends OrderStatusResponse>
    implements $OrderStatusResponseCopyWith<$Res> {
  _$OrderStatusResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of OrderStatusResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? orderId = null,
    Object? status = null,
    Object? storeInfo = null,
    Object? riderInfo = freezed,
    Object? customerInfo = null,
  }) {
    return _then(
      _value.copyWith(
            orderId: null == orderId
                ? _value.orderId
                : orderId // ignore: cast_nullable_to_non_nullable
                      as int,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as OrderStatus,
            storeInfo: null == storeInfo
                ? _value.storeInfo
                : storeInfo // ignore: cast_nullable_to_non_nullable
                      as StoreInfoResponse,
            riderInfo: freezed == riderInfo
                ? _value.riderInfo
                : riderInfo // ignore: cast_nullable_to_non_nullable
                      as RiderInfoResponse?,
            customerInfo: null == customerInfo
                ? _value.customerInfo
                : customerInfo // ignore: cast_nullable_to_non_nullable
                      as CustomerInfoResponse,
          )
          as $Val,
    );
  }

  /// Create a copy of OrderStatusResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $StoreInfoResponseCopyWith<$Res> get storeInfo {
    return $StoreInfoResponseCopyWith<$Res>(_value.storeInfo, (value) {
      return _then(_value.copyWith(storeInfo: value) as $Val);
    });
  }

  /// Create a copy of OrderStatusResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $RiderInfoResponseCopyWith<$Res>? get riderInfo {
    if (_value.riderInfo == null) {
      return null;
    }

    return $RiderInfoResponseCopyWith<$Res>(_value.riderInfo!, (value) {
      return _then(_value.copyWith(riderInfo: value) as $Val);
    });
  }

  /// Create a copy of OrderStatusResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $CustomerInfoResponseCopyWith<$Res> get customerInfo {
    return $CustomerInfoResponseCopyWith<$Res>(_value.customerInfo, (value) {
      return _then(_value.copyWith(customerInfo: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$OrderStatusResponseImplCopyWith<$Res>
    implements $OrderStatusResponseCopyWith<$Res> {
  factory _$$OrderStatusResponseImplCopyWith(
    _$OrderStatusResponseImpl value,
    $Res Function(_$OrderStatusResponseImpl) then,
  ) = __$$OrderStatusResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int orderId,
    OrderStatus status,
    StoreInfoResponse storeInfo,
    RiderInfoResponse? riderInfo,
    CustomerInfoResponse customerInfo,
  });

  @override
  $StoreInfoResponseCopyWith<$Res> get storeInfo;
  @override
  $RiderInfoResponseCopyWith<$Res>? get riderInfo;
  @override
  $CustomerInfoResponseCopyWith<$Res> get customerInfo;
}

/// @nodoc
class __$$OrderStatusResponseImplCopyWithImpl<$Res>
    extends _$OrderStatusResponseCopyWithImpl<$Res, _$OrderStatusResponseImpl>
    implements _$$OrderStatusResponseImplCopyWith<$Res> {
  __$$OrderStatusResponseImplCopyWithImpl(
    _$OrderStatusResponseImpl _value,
    $Res Function(_$OrderStatusResponseImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of OrderStatusResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? orderId = null,
    Object? status = null,
    Object? storeInfo = null,
    Object? riderInfo = freezed,
    Object? customerInfo = null,
  }) {
    return _then(
      _$OrderStatusResponseImpl(
        orderId: null == orderId
            ? _value.orderId
            : orderId // ignore: cast_nullable_to_non_nullable
                  as int,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as OrderStatus,
        storeInfo: null == storeInfo
            ? _value.storeInfo
            : storeInfo // ignore: cast_nullable_to_non_nullable
                  as StoreInfoResponse,
        riderInfo: freezed == riderInfo
            ? _value.riderInfo
            : riderInfo // ignore: cast_nullable_to_non_nullable
                  as RiderInfoResponse?,
        customerInfo: null == customerInfo
            ? _value.customerInfo
            : customerInfo // ignore: cast_nullable_to_non_nullable
                  as CustomerInfoResponse,
      ),
    );
  }
}

/// @nodoc

class _$OrderStatusResponseImpl extends _OrderStatusResponse {
  const _$OrderStatusResponseImpl({
    required this.orderId,
    required this.status,
    required this.storeInfo,
    this.riderInfo,
    required this.customerInfo,
  }) : super._();

  @override
  final int orderId;
  @override
  final OrderStatus status;
  @override
  final StoreInfoResponse storeInfo;
  @override
  final RiderInfoResponse? riderInfo;
  @override
  final CustomerInfoResponse customerInfo;

  @override
  String toString() {
    return 'OrderStatusResponse(orderId: $orderId, status: $status, storeInfo: $storeInfo, riderInfo: $riderInfo, customerInfo: $customerInfo)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$OrderStatusResponseImpl &&
            (identical(other.orderId, orderId) || other.orderId == orderId) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.storeInfo, storeInfo) ||
                other.storeInfo == storeInfo) &&
            (identical(other.riderInfo, riderInfo) ||
                other.riderInfo == riderInfo) &&
            (identical(other.customerInfo, customerInfo) ||
                other.customerInfo == customerInfo));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    orderId,
    status,
    storeInfo,
    riderInfo,
    customerInfo,
  );

  /// Create a copy of OrderStatusResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$OrderStatusResponseImplCopyWith<_$OrderStatusResponseImpl> get copyWith =>
      __$$OrderStatusResponseImplCopyWithImpl<_$OrderStatusResponseImpl>(
        this,
        _$identity,
      );
}

abstract class _OrderStatusResponse extends OrderStatusResponse {
  const factory _OrderStatusResponse({
    required final int orderId,
    required final OrderStatus status,
    required final StoreInfoResponse storeInfo,
    final RiderInfoResponse? riderInfo,
    required final CustomerInfoResponse customerInfo,
  }) = _$OrderStatusResponseImpl;
  const _OrderStatusResponse._() : super._();

  @override
  int get orderId;
  @override
  OrderStatus get status;
  @override
  StoreInfoResponse get storeInfo;
  @override
  RiderInfoResponse? get riderInfo;
  @override
  CustomerInfoResponse get customerInfo;

  /// Create a copy of OrderStatusResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$OrderStatusResponseImplCopyWith<_$OrderStatusResponseImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
