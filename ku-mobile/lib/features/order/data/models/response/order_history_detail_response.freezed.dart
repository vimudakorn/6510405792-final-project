// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'order_history_detail_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$OrderHistoryDetailResponse {
  int get orderId => throw _privateConstructorUsedError;
  String get orderedAt => throw _privateConstructorUsedError;
  CustomerInfoResponse get customerInfo => throw _privateConstructorUsedError;
  StoreInfoResponse get storeInfo => throw _privateConstructorUsedError;
  RiderInfoResponse? get riderInfo => throw _privateConstructorUsedError;
  OrderStatus get status => throw _privateConstructorUsedError;
  PaymentType get paymentType => throw _privateConstructorUsedError;
  List<OrderItemResponse> get items => throw _privateConstructorUsedError;
  double get transportPrice => throw _privateConstructorUsedError;
  TransportType get orderType => throw _privateConstructorUsedError;
  double? get snapshotLatitude => throw _privateConstructorUsedError;
  double? get snapshotLongitude => throw _privateConstructorUsedError;
  double? get riderLatitude => throw _privateConstructorUsedError;
  double? get riderLongitude => throw _privateConstructorUsedError;
  bool? get isStoreReviewed => throw _privateConstructorUsedError;
  bool? get isRiderReviewed => throw _privateConstructorUsedError;

  /// Create a copy of OrderHistoryDetailResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $OrderHistoryDetailResponseCopyWith<OrderHistoryDetailResponse>
  get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $OrderHistoryDetailResponseCopyWith<$Res> {
  factory $OrderHistoryDetailResponseCopyWith(
    OrderHistoryDetailResponse value,
    $Res Function(OrderHistoryDetailResponse) then,
  ) =
      _$OrderHistoryDetailResponseCopyWithImpl<
        $Res,
        OrderHistoryDetailResponse
      >;
  @useResult
  $Res call({
    int orderId,
    String orderedAt,
    CustomerInfoResponse customerInfo,
    StoreInfoResponse storeInfo,
    RiderInfoResponse? riderInfo,
    OrderStatus status,
    PaymentType paymentType,
    List<OrderItemResponse> items,
    double transportPrice,
    TransportType orderType,
    double? snapshotLatitude,
    double? snapshotLongitude,
    double? riderLatitude,
    double? riderLongitude,
    bool? isStoreReviewed,
    bool? isRiderReviewed,
  });

  $CustomerInfoResponseCopyWith<$Res> get customerInfo;
  $StoreInfoResponseCopyWith<$Res> get storeInfo;
  $RiderInfoResponseCopyWith<$Res>? get riderInfo;
}

/// @nodoc
class _$OrderHistoryDetailResponseCopyWithImpl<
  $Res,
  $Val extends OrderHistoryDetailResponse
>
    implements $OrderHistoryDetailResponseCopyWith<$Res> {
  _$OrderHistoryDetailResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of OrderHistoryDetailResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? orderId = null,
    Object? orderedAt = null,
    Object? customerInfo = null,
    Object? storeInfo = null,
    Object? riderInfo = freezed,
    Object? status = null,
    Object? paymentType = null,
    Object? items = null,
    Object? transportPrice = null,
    Object? orderType = null,
    Object? snapshotLatitude = freezed,
    Object? snapshotLongitude = freezed,
    Object? riderLatitude = freezed,
    Object? riderLongitude = freezed,
    Object? isStoreReviewed = freezed,
    Object? isRiderReviewed = freezed,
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
            customerInfo: null == customerInfo
                ? _value.customerInfo
                : customerInfo // ignore: cast_nullable_to_non_nullable
                      as CustomerInfoResponse,
            storeInfo: null == storeInfo
                ? _value.storeInfo
                : storeInfo // ignore: cast_nullable_to_non_nullable
                      as StoreInfoResponse,
            riderInfo: freezed == riderInfo
                ? _value.riderInfo
                : riderInfo // ignore: cast_nullable_to_non_nullable
                      as RiderInfoResponse?,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as OrderStatus,
            paymentType: null == paymentType
                ? _value.paymentType
                : paymentType // ignore: cast_nullable_to_non_nullable
                      as PaymentType,
            items: null == items
                ? _value.items
                : items // ignore: cast_nullable_to_non_nullable
                      as List<OrderItemResponse>,
            transportPrice: null == transportPrice
                ? _value.transportPrice
                : transportPrice // ignore: cast_nullable_to_non_nullable
                      as double,
            orderType: null == orderType
                ? _value.orderType
                : orderType // ignore: cast_nullable_to_non_nullable
                      as TransportType,
            snapshotLatitude: freezed == snapshotLatitude
                ? _value.snapshotLatitude
                : snapshotLatitude // ignore: cast_nullable_to_non_nullable
                      as double?,
            snapshotLongitude: freezed == snapshotLongitude
                ? _value.snapshotLongitude
                : snapshotLongitude // ignore: cast_nullable_to_non_nullable
                      as double?,
            riderLatitude: freezed == riderLatitude
                ? _value.riderLatitude
                : riderLatitude // ignore: cast_nullable_to_non_nullable
                      as double?,
            riderLongitude: freezed == riderLongitude
                ? _value.riderLongitude
                : riderLongitude // ignore: cast_nullable_to_non_nullable
                      as double?,
            isStoreReviewed: freezed == isStoreReviewed
                ? _value.isStoreReviewed
                : isStoreReviewed // ignore: cast_nullable_to_non_nullable
                      as bool?,
            isRiderReviewed: freezed == isRiderReviewed
                ? _value.isRiderReviewed
                : isRiderReviewed // ignore: cast_nullable_to_non_nullable
                      as bool?,
          )
          as $Val,
    );
  }

  /// Create a copy of OrderHistoryDetailResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $CustomerInfoResponseCopyWith<$Res> get customerInfo {
    return $CustomerInfoResponseCopyWith<$Res>(_value.customerInfo, (value) {
      return _then(_value.copyWith(customerInfo: value) as $Val);
    });
  }

  /// Create a copy of OrderHistoryDetailResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $StoreInfoResponseCopyWith<$Res> get storeInfo {
    return $StoreInfoResponseCopyWith<$Res>(_value.storeInfo, (value) {
      return _then(_value.copyWith(storeInfo: value) as $Val);
    });
  }

  /// Create a copy of OrderHistoryDetailResponse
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
abstract class _$$OrderHistoryDetailResponseImplCopyWith<$Res>
    implements $OrderHistoryDetailResponseCopyWith<$Res> {
  factory _$$OrderHistoryDetailResponseImplCopyWith(
    _$OrderHistoryDetailResponseImpl value,
    $Res Function(_$OrderHistoryDetailResponseImpl) then,
  ) = __$$OrderHistoryDetailResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int orderId,
    String orderedAt,
    CustomerInfoResponse customerInfo,
    StoreInfoResponse storeInfo,
    RiderInfoResponse? riderInfo,
    OrderStatus status,
    PaymentType paymentType,
    List<OrderItemResponse> items,
    double transportPrice,
    TransportType orderType,
    double? snapshotLatitude,
    double? snapshotLongitude,
    double? riderLatitude,
    double? riderLongitude,
    bool? isStoreReviewed,
    bool? isRiderReviewed,
  });

  @override
  $CustomerInfoResponseCopyWith<$Res> get customerInfo;
  @override
  $StoreInfoResponseCopyWith<$Res> get storeInfo;
  @override
  $RiderInfoResponseCopyWith<$Res>? get riderInfo;
}

/// @nodoc
class __$$OrderHistoryDetailResponseImplCopyWithImpl<$Res>
    extends
        _$OrderHistoryDetailResponseCopyWithImpl<
          $Res,
          _$OrderHistoryDetailResponseImpl
        >
    implements _$$OrderHistoryDetailResponseImplCopyWith<$Res> {
  __$$OrderHistoryDetailResponseImplCopyWithImpl(
    _$OrderHistoryDetailResponseImpl _value,
    $Res Function(_$OrderHistoryDetailResponseImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of OrderHistoryDetailResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? orderId = null,
    Object? orderedAt = null,
    Object? customerInfo = null,
    Object? storeInfo = null,
    Object? riderInfo = freezed,
    Object? status = null,
    Object? paymentType = null,
    Object? items = null,
    Object? transportPrice = null,
    Object? orderType = null,
    Object? snapshotLatitude = freezed,
    Object? snapshotLongitude = freezed,
    Object? riderLatitude = freezed,
    Object? riderLongitude = freezed,
    Object? isStoreReviewed = freezed,
    Object? isRiderReviewed = freezed,
  }) {
    return _then(
      _$OrderHistoryDetailResponseImpl(
        orderId: null == orderId
            ? _value.orderId
            : orderId // ignore: cast_nullable_to_non_nullable
                  as int,
        orderedAt: null == orderedAt
            ? _value.orderedAt
            : orderedAt // ignore: cast_nullable_to_non_nullable
                  as String,
        customerInfo: null == customerInfo
            ? _value.customerInfo
            : customerInfo // ignore: cast_nullable_to_non_nullable
                  as CustomerInfoResponse,
        storeInfo: null == storeInfo
            ? _value.storeInfo
            : storeInfo // ignore: cast_nullable_to_non_nullable
                  as StoreInfoResponse,
        riderInfo: freezed == riderInfo
            ? _value.riderInfo
            : riderInfo // ignore: cast_nullable_to_non_nullable
                  as RiderInfoResponse?,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as OrderStatus,
        paymentType: null == paymentType
            ? _value.paymentType
            : paymentType // ignore: cast_nullable_to_non_nullable
                  as PaymentType,
        items: null == items
            ? _value._items
            : items // ignore: cast_nullable_to_non_nullable
                  as List<OrderItemResponse>,
        transportPrice: null == transportPrice
            ? _value.transportPrice
            : transportPrice // ignore: cast_nullable_to_non_nullable
                  as double,
        orderType: null == orderType
            ? _value.orderType
            : orderType // ignore: cast_nullable_to_non_nullable
                  as TransportType,
        snapshotLatitude: freezed == snapshotLatitude
            ? _value.snapshotLatitude
            : snapshotLatitude // ignore: cast_nullable_to_non_nullable
                  as double?,
        snapshotLongitude: freezed == snapshotLongitude
            ? _value.snapshotLongitude
            : snapshotLongitude // ignore: cast_nullable_to_non_nullable
                  as double?,
        riderLatitude: freezed == riderLatitude
            ? _value.riderLatitude
            : riderLatitude // ignore: cast_nullable_to_non_nullable
                  as double?,
        riderLongitude: freezed == riderLongitude
            ? _value.riderLongitude
            : riderLongitude // ignore: cast_nullable_to_non_nullable
                  as double?,
        isStoreReviewed: freezed == isStoreReviewed
            ? _value.isStoreReviewed
            : isStoreReviewed // ignore: cast_nullable_to_non_nullable
                  as bool?,
        isRiderReviewed: freezed == isRiderReviewed
            ? _value.isRiderReviewed
            : isRiderReviewed // ignore: cast_nullable_to_non_nullable
                  as bool?,
      ),
    );
  }
}

/// @nodoc

class _$OrderHistoryDetailResponseImpl extends _OrderHistoryDetailResponse {
  const _$OrderHistoryDetailResponseImpl({
    required this.orderId,
    required this.orderedAt,
    required this.customerInfo,
    required this.storeInfo,
    this.riderInfo,
    required this.status,
    required this.paymentType,
    required final List<OrderItemResponse> items,
    required this.transportPrice,
    required this.orderType,
    this.snapshotLatitude,
    this.snapshotLongitude,
    this.riderLatitude,
    this.riderLongitude,
    this.isStoreReviewed,
    this.isRiderReviewed,
  }) : _items = items,
       super._();

  @override
  final int orderId;
  @override
  final String orderedAt;
  @override
  final CustomerInfoResponse customerInfo;
  @override
  final StoreInfoResponse storeInfo;
  @override
  final RiderInfoResponse? riderInfo;
  @override
  final OrderStatus status;
  @override
  final PaymentType paymentType;
  final List<OrderItemResponse> _items;
  @override
  List<OrderItemResponse> get items {
    if (_items is EqualUnmodifiableListView) return _items;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_items);
  }

  @override
  final double transportPrice;
  @override
  final TransportType orderType;
  @override
  final double? snapshotLatitude;
  @override
  final double? snapshotLongitude;
  @override
  final double? riderLatitude;
  @override
  final double? riderLongitude;
  @override
  final bool? isStoreReviewed;
  @override
  final bool? isRiderReviewed;

  @override
  String toString() {
    return 'OrderHistoryDetailResponse(orderId: $orderId, orderedAt: $orderedAt, customerInfo: $customerInfo, storeInfo: $storeInfo, riderInfo: $riderInfo, status: $status, paymentType: $paymentType, items: $items, transportPrice: $transportPrice, orderType: $orderType, snapshotLatitude: $snapshotLatitude, snapshotLongitude: $snapshotLongitude, riderLatitude: $riderLatitude, riderLongitude: $riderLongitude, isStoreReviewed: $isStoreReviewed, isRiderReviewed: $isRiderReviewed)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$OrderHistoryDetailResponseImpl &&
            (identical(other.orderId, orderId) || other.orderId == orderId) &&
            (identical(other.orderedAt, orderedAt) ||
                other.orderedAt == orderedAt) &&
            (identical(other.customerInfo, customerInfo) ||
                other.customerInfo == customerInfo) &&
            (identical(other.storeInfo, storeInfo) ||
                other.storeInfo == storeInfo) &&
            (identical(other.riderInfo, riderInfo) ||
                other.riderInfo == riderInfo) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.paymentType, paymentType) ||
                other.paymentType == paymentType) &&
            const DeepCollectionEquality().equals(other._items, _items) &&
            (identical(other.transportPrice, transportPrice) ||
                other.transportPrice == transportPrice) &&
            (identical(other.orderType, orderType) ||
                other.orderType == orderType) &&
            (identical(other.snapshotLatitude, snapshotLatitude) ||
                other.snapshotLatitude == snapshotLatitude) &&
            (identical(other.snapshotLongitude, snapshotLongitude) ||
                other.snapshotLongitude == snapshotLongitude) &&
            (identical(other.riderLatitude, riderLatitude) ||
                other.riderLatitude == riderLatitude) &&
            (identical(other.riderLongitude, riderLongitude) ||
                other.riderLongitude == riderLongitude) &&
            (identical(other.isStoreReviewed, isStoreReviewed) ||
                other.isStoreReviewed == isStoreReviewed) &&
            (identical(other.isRiderReviewed, isRiderReviewed) ||
                other.isRiderReviewed == isRiderReviewed));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    orderId,
    orderedAt,
    customerInfo,
    storeInfo,
    riderInfo,
    status,
    paymentType,
    const DeepCollectionEquality().hash(_items),
    transportPrice,
    orderType,
    snapshotLatitude,
    snapshotLongitude,
    riderLatitude,
    riderLongitude,
    isStoreReviewed,
    isRiderReviewed,
  );

  /// Create a copy of OrderHistoryDetailResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$OrderHistoryDetailResponseImplCopyWith<_$OrderHistoryDetailResponseImpl>
  get copyWith =>
      __$$OrderHistoryDetailResponseImplCopyWithImpl<
        _$OrderHistoryDetailResponseImpl
      >(this, _$identity);
}

abstract class _OrderHistoryDetailResponse extends OrderHistoryDetailResponse {
  const factory _OrderHistoryDetailResponse({
    required final int orderId,
    required final String orderedAt,
    required final CustomerInfoResponse customerInfo,
    required final StoreInfoResponse storeInfo,
    final RiderInfoResponse? riderInfo,
    required final OrderStatus status,
    required final PaymentType paymentType,
    required final List<OrderItemResponse> items,
    required final double transportPrice,
    required final TransportType orderType,
    final double? snapshotLatitude,
    final double? snapshotLongitude,
    final double? riderLatitude,
    final double? riderLongitude,
    final bool? isStoreReviewed,
    final bool? isRiderReviewed,
  }) = _$OrderHistoryDetailResponseImpl;
  const _OrderHistoryDetailResponse._() : super._();

  @override
  int get orderId;
  @override
  String get orderedAt;
  @override
  CustomerInfoResponse get customerInfo;
  @override
  StoreInfoResponse get storeInfo;
  @override
  RiderInfoResponse? get riderInfo;
  @override
  OrderStatus get status;
  @override
  PaymentType get paymentType;
  @override
  List<OrderItemResponse> get items;
  @override
  double get transportPrice;
  @override
  TransportType get orderType;
  @override
  double? get snapshotLatitude;
  @override
  double? get snapshotLongitude;
  @override
  double? get riderLatitude;
  @override
  double? get riderLongitude;
  @override
  bool? get isStoreReviewed;
  @override
  bool? get isRiderReviewed;

  /// Create a copy of OrderHistoryDetailResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$OrderHistoryDetailResponseImplCopyWith<_$OrderHistoryDetailResponseImpl>
  get copyWith => throw _privateConstructorUsedError;
}
