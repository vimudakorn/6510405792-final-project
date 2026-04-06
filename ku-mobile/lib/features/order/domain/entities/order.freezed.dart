// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'order.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$Order {
  // Core properties
  int get orderId => throw _privateConstructorUsedError;
  DateTime get orderedAt => throw _privateConstructorUsedError;
  OrderStatus get status => throw _privateConstructorUsedError;
  PaymentType? get paymentType => throw _privateConstructorUsedError;
  TransportType get orderType => throw _privateConstructorUsedError; // Pricing
  double get totalPrice => throw _privateConstructorUsedError;
  double get transportPrice => throw _privateConstructorUsedError;
  double? get discount => throw _privateConstructorUsedError;
  double? get subTotal =>
      throw _privateConstructorUsedError; // Store information (nullable for different views)
  int? get storeId => throw _privateConstructorUsedError;
  String? get storeName => throw _privateConstructorUsedError; // For list view
  StoreInfo? get storeInfo =>
      throw _privateConstructorUsedError; // Full info for detail view
  // Customer information (nullable for list view)
  int? get profileId => throw _privateConstructorUsedError;
  CustomerInfo? get customerInfo =>
      throw _privateConstructorUsedError; // Full info for detail view
  // Rider information (nullable until rider is assigned)
  RiderInfo? get riderInfo =>
      throw _privateConstructorUsedError; // Items (nullable for list view)
  List<OrderItem>? get items => throw _privateConstructorUsedError; // Location
  String? get shippingInfo =>
      throw _privateConstructorUsedError; // For list view
  double? get snapshotLatitude => throw _privateConstructorUsedError;
  double? get snapshotLongitude => throw _privateConstructorUsedError;
  double? get riderLatitude => throw _privateConstructorUsedError;
  double? get riderLongitude => throw _privateConstructorUsedError;
  bool? get isStoreReviewed => throw _privateConstructorUsedError;
  bool? get isRiderReviewed => throw _privateConstructorUsedError;

  /// Create a copy of Order
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $OrderCopyWith<Order> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $OrderCopyWith<$Res> {
  factory $OrderCopyWith(Order value, $Res Function(Order) then) =
      _$OrderCopyWithImpl<$Res, Order>;
  @useResult
  $Res call({
    int orderId,
    DateTime orderedAt,
    OrderStatus status,
    PaymentType? paymentType,
    TransportType orderType,
    double totalPrice,
    double transportPrice,
    double? discount,
    double? subTotal,
    int? storeId,
    String? storeName,
    StoreInfo? storeInfo,
    int? profileId,
    CustomerInfo? customerInfo,
    RiderInfo? riderInfo,
    List<OrderItem>? items,
    String? shippingInfo,
    double? snapshotLatitude,
    double? snapshotLongitude,
    double? riderLatitude,
    double? riderLongitude,
    bool? isStoreReviewed,
    bool? isRiderReviewed,
  });

  $StoreInfoCopyWith<$Res>? get storeInfo;
  $CustomerInfoCopyWith<$Res>? get customerInfo;
  $RiderInfoCopyWith<$Res>? get riderInfo;
}

/// @nodoc
class _$OrderCopyWithImpl<$Res, $Val extends Order>
    implements $OrderCopyWith<$Res> {
  _$OrderCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Order
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? orderId = null,
    Object? orderedAt = null,
    Object? status = null,
    Object? paymentType = freezed,
    Object? orderType = null,
    Object? totalPrice = null,
    Object? transportPrice = null,
    Object? discount = freezed,
    Object? subTotal = freezed,
    Object? storeId = freezed,
    Object? storeName = freezed,
    Object? storeInfo = freezed,
    Object? profileId = freezed,
    Object? customerInfo = freezed,
    Object? riderInfo = freezed,
    Object? items = freezed,
    Object? shippingInfo = freezed,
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
                      as DateTime,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as OrderStatus,
            paymentType: freezed == paymentType
                ? _value.paymentType
                : paymentType // ignore: cast_nullable_to_non_nullable
                      as PaymentType?,
            orderType: null == orderType
                ? _value.orderType
                : orderType // ignore: cast_nullable_to_non_nullable
                      as TransportType,
            totalPrice: null == totalPrice
                ? _value.totalPrice
                : totalPrice // ignore: cast_nullable_to_non_nullable
                      as double,
            transportPrice: null == transportPrice
                ? _value.transportPrice
                : transportPrice // ignore: cast_nullable_to_non_nullable
                      as double,
            discount: freezed == discount
                ? _value.discount
                : discount // ignore: cast_nullable_to_non_nullable
                      as double?,
            subTotal: freezed == subTotal
                ? _value.subTotal
                : subTotal // ignore: cast_nullable_to_non_nullable
                      as double?,
            storeId: freezed == storeId
                ? _value.storeId
                : storeId // ignore: cast_nullable_to_non_nullable
                      as int?,
            storeName: freezed == storeName
                ? _value.storeName
                : storeName // ignore: cast_nullable_to_non_nullable
                      as String?,
            storeInfo: freezed == storeInfo
                ? _value.storeInfo
                : storeInfo // ignore: cast_nullable_to_non_nullable
                      as StoreInfo?,
            profileId: freezed == profileId
                ? _value.profileId
                : profileId // ignore: cast_nullable_to_non_nullable
                      as int?,
            customerInfo: freezed == customerInfo
                ? _value.customerInfo
                : customerInfo // ignore: cast_nullable_to_non_nullable
                      as CustomerInfo?,
            riderInfo: freezed == riderInfo
                ? _value.riderInfo
                : riderInfo // ignore: cast_nullable_to_non_nullable
                      as RiderInfo?,
            items: freezed == items
                ? _value.items
                : items // ignore: cast_nullable_to_non_nullable
                      as List<OrderItem>?,
            shippingInfo: freezed == shippingInfo
                ? _value.shippingInfo
                : shippingInfo // ignore: cast_nullable_to_non_nullable
                      as String?,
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

  /// Create a copy of Order
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $StoreInfoCopyWith<$Res>? get storeInfo {
    if (_value.storeInfo == null) {
      return null;
    }

    return $StoreInfoCopyWith<$Res>(_value.storeInfo!, (value) {
      return _then(_value.copyWith(storeInfo: value) as $Val);
    });
  }

  /// Create a copy of Order
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $CustomerInfoCopyWith<$Res>? get customerInfo {
    if (_value.customerInfo == null) {
      return null;
    }

    return $CustomerInfoCopyWith<$Res>(_value.customerInfo!, (value) {
      return _then(_value.copyWith(customerInfo: value) as $Val);
    });
  }

  /// Create a copy of Order
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $RiderInfoCopyWith<$Res>? get riderInfo {
    if (_value.riderInfo == null) {
      return null;
    }

    return $RiderInfoCopyWith<$Res>(_value.riderInfo!, (value) {
      return _then(_value.copyWith(riderInfo: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$OrderImplCopyWith<$Res> implements $OrderCopyWith<$Res> {
  factory _$$OrderImplCopyWith(
    _$OrderImpl value,
    $Res Function(_$OrderImpl) then,
  ) = __$$OrderImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int orderId,
    DateTime orderedAt,
    OrderStatus status,
    PaymentType? paymentType,
    TransportType orderType,
    double totalPrice,
    double transportPrice,
    double? discount,
    double? subTotal,
    int? storeId,
    String? storeName,
    StoreInfo? storeInfo,
    int? profileId,
    CustomerInfo? customerInfo,
    RiderInfo? riderInfo,
    List<OrderItem>? items,
    String? shippingInfo,
    double? snapshotLatitude,
    double? snapshotLongitude,
    double? riderLatitude,
    double? riderLongitude,
    bool? isStoreReviewed,
    bool? isRiderReviewed,
  });

  @override
  $StoreInfoCopyWith<$Res>? get storeInfo;
  @override
  $CustomerInfoCopyWith<$Res>? get customerInfo;
  @override
  $RiderInfoCopyWith<$Res>? get riderInfo;
}

/// @nodoc
class __$$OrderImplCopyWithImpl<$Res>
    extends _$OrderCopyWithImpl<$Res, _$OrderImpl>
    implements _$$OrderImplCopyWith<$Res> {
  __$$OrderImplCopyWithImpl(
    _$OrderImpl _value,
    $Res Function(_$OrderImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of Order
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? orderId = null,
    Object? orderedAt = null,
    Object? status = null,
    Object? paymentType = freezed,
    Object? orderType = null,
    Object? totalPrice = null,
    Object? transportPrice = null,
    Object? discount = freezed,
    Object? subTotal = freezed,
    Object? storeId = freezed,
    Object? storeName = freezed,
    Object? storeInfo = freezed,
    Object? profileId = freezed,
    Object? customerInfo = freezed,
    Object? riderInfo = freezed,
    Object? items = freezed,
    Object? shippingInfo = freezed,
    Object? snapshotLatitude = freezed,
    Object? snapshotLongitude = freezed,
    Object? riderLatitude = freezed,
    Object? riderLongitude = freezed,
    Object? isStoreReviewed = freezed,
    Object? isRiderReviewed = freezed,
  }) {
    return _then(
      _$OrderImpl(
        orderId: null == orderId
            ? _value.orderId
            : orderId // ignore: cast_nullable_to_non_nullable
                  as int,
        orderedAt: null == orderedAt
            ? _value.orderedAt
            : orderedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as OrderStatus,
        paymentType: freezed == paymentType
            ? _value.paymentType
            : paymentType // ignore: cast_nullable_to_non_nullable
                  as PaymentType?,
        orderType: null == orderType
            ? _value.orderType
            : orderType // ignore: cast_nullable_to_non_nullable
                  as TransportType,
        totalPrice: null == totalPrice
            ? _value.totalPrice
            : totalPrice // ignore: cast_nullable_to_non_nullable
                  as double,
        transportPrice: null == transportPrice
            ? _value.transportPrice
            : transportPrice // ignore: cast_nullable_to_non_nullable
                  as double,
        discount: freezed == discount
            ? _value.discount
            : discount // ignore: cast_nullable_to_non_nullable
                  as double?,
        subTotal: freezed == subTotal
            ? _value.subTotal
            : subTotal // ignore: cast_nullable_to_non_nullable
                  as double?,
        storeId: freezed == storeId
            ? _value.storeId
            : storeId // ignore: cast_nullable_to_non_nullable
                  as int?,
        storeName: freezed == storeName
            ? _value.storeName
            : storeName // ignore: cast_nullable_to_non_nullable
                  as String?,
        storeInfo: freezed == storeInfo
            ? _value.storeInfo
            : storeInfo // ignore: cast_nullable_to_non_nullable
                  as StoreInfo?,
        profileId: freezed == profileId
            ? _value.profileId
            : profileId // ignore: cast_nullable_to_non_nullable
                  as int?,
        customerInfo: freezed == customerInfo
            ? _value.customerInfo
            : customerInfo // ignore: cast_nullable_to_non_nullable
                  as CustomerInfo?,
        riderInfo: freezed == riderInfo
            ? _value.riderInfo
            : riderInfo // ignore: cast_nullable_to_non_nullable
                  as RiderInfo?,
        items: freezed == items
            ? _value._items
            : items // ignore: cast_nullable_to_non_nullable
                  as List<OrderItem>?,
        shippingInfo: freezed == shippingInfo
            ? _value.shippingInfo
            : shippingInfo // ignore: cast_nullable_to_non_nullable
                  as String?,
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

class _$OrderImpl extends _Order {
  const _$OrderImpl({
    required this.orderId,
    required this.orderedAt,
    required this.status,
    this.paymentType,
    required this.orderType,
    required this.totalPrice,
    required this.transportPrice,
    this.discount,
    this.subTotal,
    this.storeId,
    this.storeName,
    this.storeInfo,
    this.profileId,
    this.customerInfo,
    this.riderInfo,
    final List<OrderItem>? items,
    this.shippingInfo,
    this.snapshotLatitude,
    this.snapshotLongitude,
    this.riderLatitude,
    this.riderLongitude,
    this.isStoreReviewed,
    this.isRiderReviewed,
  }) : _items = items,
       super._();

  // Core properties
  @override
  final int orderId;
  @override
  final DateTime orderedAt;
  @override
  final OrderStatus status;
  @override
  final PaymentType? paymentType;
  @override
  final TransportType orderType;
  // Pricing
  @override
  final double totalPrice;
  @override
  final double transportPrice;
  @override
  final double? discount;
  @override
  final double? subTotal;
  // Store information (nullable for different views)
  @override
  final int? storeId;
  @override
  final String? storeName;
  // For list view
  @override
  final StoreInfo? storeInfo;
  // Full info for detail view
  // Customer information (nullable for list view)
  @override
  final int? profileId;
  @override
  final CustomerInfo? customerInfo;
  // Full info for detail view
  // Rider information (nullable until rider is assigned)
  @override
  final RiderInfo? riderInfo;
  // Items (nullable for list view)
  final List<OrderItem>? _items;
  // Items (nullable for list view)
  @override
  List<OrderItem>? get items {
    final value = _items;
    if (value == null) return null;
    if (_items is EqualUnmodifiableListView) return _items;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  // Location
  @override
  final String? shippingInfo;
  // For list view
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
    return 'Order(orderId: $orderId, orderedAt: $orderedAt, status: $status, paymentType: $paymentType, orderType: $orderType, totalPrice: $totalPrice, transportPrice: $transportPrice, discount: $discount, subTotal: $subTotal, storeId: $storeId, storeName: $storeName, storeInfo: $storeInfo, profileId: $profileId, customerInfo: $customerInfo, riderInfo: $riderInfo, items: $items, shippingInfo: $shippingInfo, snapshotLatitude: $snapshotLatitude, snapshotLongitude: $snapshotLongitude, riderLatitude: $riderLatitude, riderLongitude: $riderLongitude, isStoreReviewed: $isStoreReviewed, isRiderReviewed: $isRiderReviewed)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$OrderImpl &&
            (identical(other.orderId, orderId) || other.orderId == orderId) &&
            (identical(other.orderedAt, orderedAt) ||
                other.orderedAt == orderedAt) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.paymentType, paymentType) ||
                other.paymentType == paymentType) &&
            (identical(other.orderType, orderType) ||
                other.orderType == orderType) &&
            (identical(other.totalPrice, totalPrice) ||
                other.totalPrice == totalPrice) &&
            (identical(other.transportPrice, transportPrice) ||
                other.transportPrice == transportPrice) &&
            (identical(other.discount, discount) ||
                other.discount == discount) &&
            (identical(other.subTotal, subTotal) ||
                other.subTotal == subTotal) &&
            (identical(other.storeId, storeId) || other.storeId == storeId) &&
            (identical(other.storeName, storeName) ||
                other.storeName == storeName) &&
            (identical(other.storeInfo, storeInfo) ||
                other.storeInfo == storeInfo) &&
            (identical(other.profileId, profileId) ||
                other.profileId == profileId) &&
            (identical(other.customerInfo, customerInfo) ||
                other.customerInfo == customerInfo) &&
            (identical(other.riderInfo, riderInfo) ||
                other.riderInfo == riderInfo) &&
            const DeepCollectionEquality().equals(other._items, _items) &&
            (identical(other.shippingInfo, shippingInfo) ||
                other.shippingInfo == shippingInfo) &&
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
  int get hashCode => Object.hashAll([
    runtimeType,
    orderId,
    orderedAt,
    status,
    paymentType,
    orderType,
    totalPrice,
    transportPrice,
    discount,
    subTotal,
    storeId,
    storeName,
    storeInfo,
    profileId,
    customerInfo,
    riderInfo,
    const DeepCollectionEquality().hash(_items),
    shippingInfo,
    snapshotLatitude,
    snapshotLongitude,
    riderLatitude,
    riderLongitude,
    isStoreReviewed,
    isRiderReviewed,
  ]);

  /// Create a copy of Order
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$OrderImplCopyWith<_$OrderImpl> get copyWith =>
      __$$OrderImplCopyWithImpl<_$OrderImpl>(this, _$identity);
}

abstract class _Order extends Order {
  const factory _Order({
    required final int orderId,
    required final DateTime orderedAt,
    required final OrderStatus status,
    final PaymentType? paymentType,
    required final TransportType orderType,
    required final double totalPrice,
    required final double transportPrice,
    final double? discount,
    final double? subTotal,
    final int? storeId,
    final String? storeName,
    final StoreInfo? storeInfo,
    final int? profileId,
    final CustomerInfo? customerInfo,
    final RiderInfo? riderInfo,
    final List<OrderItem>? items,
    final String? shippingInfo,
    final double? snapshotLatitude,
    final double? snapshotLongitude,
    final double? riderLatitude,
    final double? riderLongitude,
    final bool? isStoreReviewed,
    final bool? isRiderReviewed,
  }) = _$OrderImpl;
  const _Order._() : super._();

  // Core properties
  @override
  int get orderId;
  @override
  DateTime get orderedAt;
  @override
  OrderStatus get status;
  @override
  PaymentType? get paymentType;
  @override
  TransportType get orderType; // Pricing
  @override
  double get totalPrice;
  @override
  double get transportPrice;
  @override
  double? get discount;
  @override
  double? get subTotal; // Store information (nullable for different views)
  @override
  int? get storeId;
  @override
  String? get storeName; // For list view
  @override
  StoreInfo? get storeInfo; // Full info for detail view
  // Customer information (nullable for list view)
  @override
  int? get profileId;
  @override
  CustomerInfo? get customerInfo; // Full info for detail view
  // Rider information (nullable until rider is assigned)
  @override
  RiderInfo? get riderInfo; // Items (nullable for list view)
  @override
  List<OrderItem>? get items; // Location
  @override
  String? get shippingInfo; // For list view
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

  /// Create a copy of Order
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$OrderImplCopyWith<_$OrderImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
