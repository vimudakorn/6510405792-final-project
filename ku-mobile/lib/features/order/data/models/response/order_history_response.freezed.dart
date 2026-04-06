// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'order_history_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$OrderHistoryResponse {
  int get orderId => throw _privateConstructorUsedError;
  String get orderedAt => throw _privateConstructorUsedError;
  String get storeName => throw _privateConstructorUsedError;
  TransportType get orderType => throw _privateConstructorUsedError;
  double get totalPrice => throw _privateConstructorUsedError;
  OrderStatus get status => throw _privateConstructorUsedError;
  double get transportPrice => throw _privateConstructorUsedError;
  String get shippingInfo => throw _privateConstructorUsedError;
  StoreInfoResponse? get storeInfo => throw _privateConstructorUsedError;
  CustomerInfoResponse? get customerInfo => throw _privateConstructorUsedError;
  RiderInfoResponse? get riderInfo => throw _privateConstructorUsedError;

  /// Create a copy of OrderHistoryResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $OrderHistoryResponseCopyWith<OrderHistoryResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $OrderHistoryResponseCopyWith<$Res> {
  factory $OrderHistoryResponseCopyWith(
    OrderHistoryResponse value,
    $Res Function(OrderHistoryResponse) then,
  ) = _$OrderHistoryResponseCopyWithImpl<$Res, OrderHistoryResponse>;
  @useResult
  $Res call({
    int orderId,
    String orderedAt,
    String storeName,
    TransportType orderType,
    double totalPrice,
    OrderStatus status,
    double transportPrice,
    String shippingInfo,
    StoreInfoResponse? storeInfo,
    CustomerInfoResponse? customerInfo,
    RiderInfoResponse? riderInfo,
  });

  $StoreInfoResponseCopyWith<$Res>? get storeInfo;
  $CustomerInfoResponseCopyWith<$Res>? get customerInfo;
  $RiderInfoResponseCopyWith<$Res>? get riderInfo;
}

/// @nodoc
class _$OrderHistoryResponseCopyWithImpl<
  $Res,
  $Val extends OrderHistoryResponse
>
    implements $OrderHistoryResponseCopyWith<$Res> {
  _$OrderHistoryResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of OrderHistoryResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? orderId = null,
    Object? orderedAt = null,
    Object? storeName = null,
    Object? orderType = null,
    Object? totalPrice = null,
    Object? status = null,
    Object? transportPrice = null,
    Object? shippingInfo = null,
    Object? storeInfo = freezed,
    Object? customerInfo = freezed,
    Object? riderInfo = freezed,
  }) {
    return _then(
      _value.copyWith(
            orderId: null == orderId
                ? _value.orderId
                : orderId // ignore: cast_nullable_to_non_nullable
                      as int,
            orderedAt: null == orderedAt
                ? _value.orderedAt
                : orderedAt // ignore: cast_nullable_to_non_nullable
                      as String,
            storeName: null == storeName
                ? _value.storeName
                : storeName // ignore: cast_nullable_to_non_nullable
                      as String,
            orderType: null == orderType
                ? _value.orderType
                : orderType // ignore: cast_nullable_to_non_nullable
                      as TransportType,
            totalPrice: null == totalPrice
                ? _value.totalPrice
                : totalPrice // ignore: cast_nullable_to_non_nullable
                      as double,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as OrderStatus,
            transportPrice: null == transportPrice
                ? _value.transportPrice
                : transportPrice // ignore: cast_nullable_to_non_nullable
                      as double,
            shippingInfo: null == shippingInfo
                ? _value.shippingInfo
                : shippingInfo // ignore: cast_nullable_to_non_nullable
                      as String,
            storeInfo: freezed == storeInfo
                ? _value.storeInfo
                : storeInfo // ignore: cast_nullable_to_non_nullable
                      as StoreInfoResponse?,
            customerInfo: freezed == customerInfo
                ? _value.customerInfo
                : customerInfo // ignore: cast_nullable_to_non_nullable
                      as CustomerInfoResponse?,
            riderInfo: freezed == riderInfo
                ? _value.riderInfo
                : riderInfo // ignore: cast_nullable_to_non_nullable
                      as RiderInfoResponse?,
          )
          as $Val,
    );
  }

  /// Create a copy of OrderHistoryResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $StoreInfoResponseCopyWith<$Res>? get storeInfo {
    if (_value.storeInfo == null) {
      return null;
    }

    return $StoreInfoResponseCopyWith<$Res>(_value.storeInfo!, (value) {
      return _then(_value.copyWith(storeInfo: value) as $Val);
    });
  }

  /// Create a copy of OrderHistoryResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $CustomerInfoResponseCopyWith<$Res>? get customerInfo {
    if (_value.customerInfo == null) {
      return null;
    }

    return $CustomerInfoResponseCopyWith<$Res>(_value.customerInfo!, (value) {
      return _then(_value.copyWith(customerInfo: value) as $Val);
    });
  }

  /// Create a copy of OrderHistoryResponse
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
}

/// @nodoc
abstract class _$$OrderHistoryResponseImplCopyWith<$Res>
    implements $OrderHistoryResponseCopyWith<$Res> {
  factory _$$OrderHistoryResponseImplCopyWith(
    _$OrderHistoryResponseImpl value,
    $Res Function(_$OrderHistoryResponseImpl) then,
  ) = __$$OrderHistoryResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int orderId,
    String orderedAt,
    String storeName,
    TransportType orderType,
    double totalPrice,
    OrderStatus status,
    double transportPrice,
    String shippingInfo,
    StoreInfoResponse? storeInfo,
    CustomerInfoResponse? customerInfo,
    RiderInfoResponse? riderInfo,
  });

  @override
  $StoreInfoResponseCopyWith<$Res>? get storeInfo;
  @override
  $CustomerInfoResponseCopyWith<$Res>? get customerInfo;
  @override
  $RiderInfoResponseCopyWith<$Res>? get riderInfo;
}

/// @nodoc
class __$$OrderHistoryResponseImplCopyWithImpl<$Res>
    extends _$OrderHistoryResponseCopyWithImpl<$Res, _$OrderHistoryResponseImpl>
    implements _$$OrderHistoryResponseImplCopyWith<$Res> {
  __$$OrderHistoryResponseImplCopyWithImpl(
    _$OrderHistoryResponseImpl _value,
    $Res Function(_$OrderHistoryResponseImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of OrderHistoryResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? orderId = null,
    Object? orderedAt = null,
    Object? storeName = null,
    Object? orderType = null,
    Object? totalPrice = null,
    Object? status = null,
    Object? transportPrice = null,
    Object? shippingInfo = null,
    Object? storeInfo = freezed,
    Object? customerInfo = freezed,
    Object? riderInfo = freezed,
  }) {
    return _then(
      _$OrderHistoryResponseImpl(
        orderId: null == orderId
            ? _value.orderId
            : orderId // ignore: cast_nullable_to_non_nullable
                  as int,
        orderedAt: null == orderedAt
            ? _value.orderedAt
            : orderedAt // ignore: cast_nullable_to_non_nullable
                  as String,
        storeName: null == storeName
            ? _value.storeName
            : storeName // ignore: cast_nullable_to_non_nullable
                  as String,
        orderType: null == orderType
            ? _value.orderType
            : orderType // ignore: cast_nullable_to_non_nullable
                  as TransportType,
        totalPrice: null == totalPrice
            ? _value.totalPrice
            : totalPrice // ignore: cast_nullable_to_non_nullable
                  as double,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as OrderStatus,
        transportPrice: null == transportPrice
            ? _value.transportPrice
            : transportPrice // ignore: cast_nullable_to_non_nullable
                  as double,
        shippingInfo: null == shippingInfo
            ? _value.shippingInfo
            : shippingInfo // ignore: cast_nullable_to_non_nullable
                  as String,
        storeInfo: freezed == storeInfo
            ? _value.storeInfo
            : storeInfo // ignore: cast_nullable_to_non_nullable
                  as StoreInfoResponse?,
        customerInfo: freezed == customerInfo
            ? _value.customerInfo
            : customerInfo // ignore: cast_nullable_to_non_nullable
                  as CustomerInfoResponse?,
        riderInfo: freezed == riderInfo
            ? _value.riderInfo
            : riderInfo // ignore: cast_nullable_to_non_nullable
                  as RiderInfoResponse?,
      ),
    );
  }
}

/// @nodoc

class _$OrderHistoryResponseImpl extends _OrderHistoryResponse {
  const _$OrderHistoryResponseImpl({
    required this.orderId,
    required this.orderedAt,
    required this.storeName,
    required this.orderType,
    required this.totalPrice,
    required this.status,
    required this.transportPrice,
    required this.shippingInfo,
    this.storeInfo,
    this.customerInfo,
    this.riderInfo,
  }) : super._();

  @override
  final int orderId;
  @override
  final String orderedAt;
  @override
  final String storeName;
  @override
  final TransportType orderType;
  @override
  final double totalPrice;
  @override
  final OrderStatus status;
  @override
  final double transportPrice;
  @override
  final String shippingInfo;
  @override
  final StoreInfoResponse? storeInfo;
  @override
  final CustomerInfoResponse? customerInfo;
  @override
  final RiderInfoResponse? riderInfo;

  @override
  String toString() {
    return 'OrderHistoryResponse(orderId: $orderId, orderedAt: $orderedAt, storeName: $storeName, orderType: $orderType, totalPrice: $totalPrice, status: $status, transportPrice: $transportPrice, shippingInfo: $shippingInfo, storeInfo: $storeInfo, customerInfo: $customerInfo, riderInfo: $riderInfo)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$OrderHistoryResponseImpl &&
            (identical(other.orderId, orderId) || other.orderId == orderId) &&
            (identical(other.orderedAt, orderedAt) ||
                other.orderedAt == orderedAt) &&
            (identical(other.storeName, storeName) ||
                other.storeName == storeName) &&
            (identical(other.orderType, orderType) ||
                other.orderType == orderType) &&
            (identical(other.totalPrice, totalPrice) ||
                other.totalPrice == totalPrice) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.transportPrice, transportPrice) ||
                other.transportPrice == transportPrice) &&
            (identical(other.shippingInfo, shippingInfo) ||
                other.shippingInfo == shippingInfo) &&
            (identical(other.storeInfo, storeInfo) ||
                other.storeInfo == storeInfo) &&
            (identical(other.customerInfo, customerInfo) ||
                other.customerInfo == customerInfo) &&
            (identical(other.riderInfo, riderInfo) ||
                other.riderInfo == riderInfo));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    orderId,
    orderedAt,
    storeName,
    orderType,
    totalPrice,
    status,
    transportPrice,
    shippingInfo,
    storeInfo,
    customerInfo,
    riderInfo,
  );

  /// Create a copy of OrderHistoryResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$OrderHistoryResponseImplCopyWith<_$OrderHistoryResponseImpl>
  get copyWith =>
      __$$OrderHistoryResponseImplCopyWithImpl<_$OrderHistoryResponseImpl>(
        this,
        _$identity,
      );
}

abstract class _OrderHistoryResponse extends OrderHistoryResponse {
  const factory _OrderHistoryResponse({
    required final int orderId,
    required final String orderedAt,
    required final String storeName,
    required final TransportType orderType,
    required final double totalPrice,
    required final OrderStatus status,
    required final double transportPrice,
    required final String shippingInfo,
    final StoreInfoResponse? storeInfo,
    final CustomerInfoResponse? customerInfo,
    final RiderInfoResponse? riderInfo,
  }) = _$OrderHistoryResponseImpl;
  const _OrderHistoryResponse._() : super._();

  @override
  int get orderId;
  @override
  String get orderedAt;
  @override
  String get storeName;
  @override
  TransportType get orderType;
  @override
  double get totalPrice;
  @override
  OrderStatus get status;
  @override
  double get transportPrice;
  @override
  String get shippingInfo;
  @override
  StoreInfoResponse? get storeInfo;
  @override
  CustomerInfoResponse? get customerInfo;
  @override
  RiderInfoResponse? get riderInfo;

  /// Create a copy of OrderHistoryResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$OrderHistoryResponseImplCopyWith<_$OrderHistoryResponseImpl>
  get copyWith => throw _privateConstructorUsedError;
}
