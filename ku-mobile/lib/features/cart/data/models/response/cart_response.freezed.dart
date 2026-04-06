// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cart_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$CartResponse {
  int get cartId => throw _privateConstructorUsedError;
  int get storeId => throw _privateConstructorUsedError;
  String get storeName => throw _privateConstructorUsedError;
  StoreType get storeType => throw _privateConstructorUsedError;
  String get storeImageUrl => throw _privateConstructorUsedError;
  double get storeLatitude => throw _privateConstructorUsedError;
  double get storeLongitude => throw _privateConstructorUsedError;
  String get storeAddress => throw _privateConstructorUsedError;
  TransportType get orderType => throw _privateConstructorUsedError;
  PaymentType? get paymentType => throw _privateConstructorUsedError;
  bool get isOpen => throw _privateConstructorUsedError;
  double get transportPrice => throw _privateConstructorUsedError;
  List<CartItemResponse> get cartItems =>
      throw _privateConstructorUsedError; // Address snapshot fields
  String get snapshotContactName => throw _privateConstructorUsedError;
  String get snapshotContactPhoneNumber => throw _privateConstructorUsedError;
  String get snapshotAddressName => throw _privateConstructorUsedError;
  String get snapshotAddressLine1 => throw _privateConstructorUsedError;
  String? get snapshotAddressLine2 => throw _privateConstructorUsedError;
  String get snapshotSubDistrict => throw _privateConstructorUsedError;
  String get snapshotDistrict => throw _privateConstructorUsedError;
  String get snapshotProvince => throw _privateConstructorUsedError;
  String get snapshotZipCode => throw _privateConstructorUsedError;
  double get snapshotLatitude => throw _privateConstructorUsedError;
  double get snapshotLongitude => throw _privateConstructorUsedError;
  String? get snapshotNote => throw _privateConstructorUsedError;

  /// Create a copy of CartResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CartResponseCopyWith<CartResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CartResponseCopyWith<$Res> {
  factory $CartResponseCopyWith(
    CartResponse value,
    $Res Function(CartResponse) then,
  ) = _$CartResponseCopyWithImpl<$Res, CartResponse>;
  @useResult
  $Res call({
    int cartId,
    int storeId,
    String storeName,
    StoreType storeType,
    String storeImageUrl,
    double storeLatitude,
    double storeLongitude,
    String storeAddress,
    TransportType orderType,
    PaymentType? paymentType,
    bool isOpen,
    double transportPrice,
    List<CartItemResponse> cartItems,
    String snapshotContactName,
    String snapshotContactPhoneNumber,
    String snapshotAddressName,
    String snapshotAddressLine1,
    String? snapshotAddressLine2,
    String snapshotSubDistrict,
    String snapshotDistrict,
    String snapshotProvince,
    String snapshotZipCode,
    double snapshotLatitude,
    double snapshotLongitude,
    String? snapshotNote,
  });
}

/// @nodoc
class _$CartResponseCopyWithImpl<$Res, $Val extends CartResponse>
    implements $CartResponseCopyWith<$Res> {
  _$CartResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CartResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? cartId = null,
    Object? storeId = null,
    Object? storeName = null,
    Object? storeType = null,
    Object? storeImageUrl = null,
    Object? storeLatitude = null,
    Object? storeLongitude = null,
    Object? storeAddress = null,
    Object? orderType = null,
    Object? paymentType = freezed,
    Object? isOpen = null,
    Object? transportPrice = null,
    Object? cartItems = null,
    Object? snapshotContactName = null,
    Object? snapshotContactPhoneNumber = null,
    Object? snapshotAddressName = null,
    Object? snapshotAddressLine1 = null,
    Object? snapshotAddressLine2 = freezed,
    Object? snapshotSubDistrict = null,
    Object? snapshotDistrict = null,
    Object? snapshotProvince = null,
    Object? snapshotZipCode = null,
    Object? snapshotLatitude = null,
    Object? snapshotLongitude = null,
    Object? snapshotNote = freezed,
  }) {
    return _then(
      _value.copyWith(
            cartId: null == cartId
                ? _value.cartId
                : cartId // ignore: cast_nullable_to_non_nullable
                      as int,
            storeId: null == storeId
                ? _value.storeId
                : storeId // ignore: cast_nullable_to_non_nullable
                      as int,
            storeName: null == storeName
                ? _value.storeName
                : storeName // ignore: cast_nullable_to_non_nullable
                      as String,
            storeType: null == storeType
                ? _value.storeType
                : storeType // ignore: cast_nullable_to_non_nullable
                      as StoreType,
            storeImageUrl: null == storeImageUrl
                ? _value.storeImageUrl
                : storeImageUrl // ignore: cast_nullable_to_non_nullable
                      as String,
            storeLatitude: null == storeLatitude
                ? _value.storeLatitude
                : storeLatitude // ignore: cast_nullable_to_non_nullable
                      as double,
            storeLongitude: null == storeLongitude
                ? _value.storeLongitude
                : storeLongitude // ignore: cast_nullable_to_non_nullable
                      as double,
            storeAddress: null == storeAddress
                ? _value.storeAddress
                : storeAddress // ignore: cast_nullable_to_non_nullable
                      as String,
            orderType: null == orderType
                ? _value.orderType
                : orderType // ignore: cast_nullable_to_non_nullable
                      as TransportType,
            paymentType: freezed == paymentType
                ? _value.paymentType
                : paymentType // ignore: cast_nullable_to_non_nullable
                      as PaymentType?,
            isOpen: null == isOpen
                ? _value.isOpen
                : isOpen // ignore: cast_nullable_to_non_nullable
                      as bool,
            transportPrice: null == transportPrice
                ? _value.transportPrice
                : transportPrice // ignore: cast_nullable_to_non_nullable
                      as double,
            cartItems: null == cartItems
                ? _value.cartItems
                : cartItems // ignore: cast_nullable_to_non_nullable
                      as List<CartItemResponse>,
            snapshotContactName: null == snapshotContactName
                ? _value.snapshotContactName
                : snapshotContactName // ignore: cast_nullable_to_non_nullable
                      as String,
            snapshotContactPhoneNumber: null == snapshotContactPhoneNumber
                ? _value.snapshotContactPhoneNumber
                : snapshotContactPhoneNumber // ignore: cast_nullable_to_non_nullable
                      as String,
            snapshotAddressName: null == snapshotAddressName
                ? _value.snapshotAddressName
                : snapshotAddressName // ignore: cast_nullable_to_non_nullable
                      as String,
            snapshotAddressLine1: null == snapshotAddressLine1
                ? _value.snapshotAddressLine1
                : snapshotAddressLine1 // ignore: cast_nullable_to_non_nullable
                      as String,
            snapshotAddressLine2: freezed == snapshotAddressLine2
                ? _value.snapshotAddressLine2
                : snapshotAddressLine2 // ignore: cast_nullable_to_non_nullable
                      as String?,
            snapshotSubDistrict: null == snapshotSubDistrict
                ? _value.snapshotSubDistrict
                : snapshotSubDistrict // ignore: cast_nullable_to_non_nullable
                      as String,
            snapshotDistrict: null == snapshotDistrict
                ? _value.snapshotDistrict
                : snapshotDistrict // ignore: cast_nullable_to_non_nullable
                      as String,
            snapshotProvince: null == snapshotProvince
                ? _value.snapshotProvince
                : snapshotProvince // ignore: cast_nullable_to_non_nullable
                      as String,
            snapshotZipCode: null == snapshotZipCode
                ? _value.snapshotZipCode
                : snapshotZipCode // ignore: cast_nullable_to_non_nullable
                      as String,
            snapshotLatitude: null == snapshotLatitude
                ? _value.snapshotLatitude
                : snapshotLatitude // ignore: cast_nullable_to_non_nullable
                      as double,
            snapshotLongitude: null == snapshotLongitude
                ? _value.snapshotLongitude
                : snapshotLongitude // ignore: cast_nullable_to_non_nullable
                      as double,
            snapshotNote: freezed == snapshotNote
                ? _value.snapshotNote
                : snapshotNote // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$CartResponseImplCopyWith<$Res>
    implements $CartResponseCopyWith<$Res> {
  factory _$$CartResponseImplCopyWith(
    _$CartResponseImpl value,
    $Res Function(_$CartResponseImpl) then,
  ) = __$$CartResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int cartId,
    int storeId,
    String storeName,
    StoreType storeType,
    String storeImageUrl,
    double storeLatitude,
    double storeLongitude,
    String storeAddress,
    TransportType orderType,
    PaymentType? paymentType,
    bool isOpen,
    double transportPrice,
    List<CartItemResponse> cartItems,
    String snapshotContactName,
    String snapshotContactPhoneNumber,
    String snapshotAddressName,
    String snapshotAddressLine1,
    String? snapshotAddressLine2,
    String snapshotSubDistrict,
    String snapshotDistrict,
    String snapshotProvince,
    String snapshotZipCode,
    double snapshotLatitude,
    double snapshotLongitude,
    String? snapshotNote,
  });
}

/// @nodoc
class __$$CartResponseImplCopyWithImpl<$Res>
    extends _$CartResponseCopyWithImpl<$Res, _$CartResponseImpl>
    implements _$$CartResponseImplCopyWith<$Res> {
  __$$CartResponseImplCopyWithImpl(
    _$CartResponseImpl _value,
    $Res Function(_$CartResponseImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of CartResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? cartId = null,
    Object? storeId = null,
    Object? storeName = null,
    Object? storeType = null,
    Object? storeImageUrl = null,
    Object? storeLatitude = null,
    Object? storeLongitude = null,
    Object? storeAddress = null,
    Object? orderType = null,
    Object? paymentType = freezed,
    Object? isOpen = null,
    Object? transportPrice = null,
    Object? cartItems = null,
    Object? snapshotContactName = null,
    Object? snapshotContactPhoneNumber = null,
    Object? snapshotAddressName = null,
    Object? snapshotAddressLine1 = null,
    Object? snapshotAddressLine2 = freezed,
    Object? snapshotSubDistrict = null,
    Object? snapshotDistrict = null,
    Object? snapshotProvince = null,
    Object? snapshotZipCode = null,
    Object? snapshotLatitude = null,
    Object? snapshotLongitude = null,
    Object? snapshotNote = freezed,
  }) {
    return _then(
      _$CartResponseImpl(
        cartId: null == cartId
            ? _value.cartId
            : cartId // ignore: cast_nullable_to_non_nullable
                  as int,
        storeId: null == storeId
            ? _value.storeId
            : storeId // ignore: cast_nullable_to_non_nullable
                  as int,
        storeName: null == storeName
            ? _value.storeName
            : storeName // ignore: cast_nullable_to_non_nullable
                  as String,
        storeType: null == storeType
            ? _value.storeType
            : storeType // ignore: cast_nullable_to_non_nullable
                  as StoreType,
        storeImageUrl: null == storeImageUrl
            ? _value.storeImageUrl
            : storeImageUrl // ignore: cast_nullable_to_non_nullable
                  as String,
        storeLatitude: null == storeLatitude
            ? _value.storeLatitude
            : storeLatitude // ignore: cast_nullable_to_non_nullable
                  as double,
        storeLongitude: null == storeLongitude
            ? _value.storeLongitude
            : storeLongitude // ignore: cast_nullable_to_non_nullable
                  as double,
        storeAddress: null == storeAddress
            ? _value.storeAddress
            : storeAddress // ignore: cast_nullable_to_non_nullable
                  as String,
        orderType: null == orderType
            ? _value.orderType
            : orderType // ignore: cast_nullable_to_non_nullable
                  as TransportType,
        paymentType: freezed == paymentType
            ? _value.paymentType
            : paymentType // ignore: cast_nullable_to_non_nullable
                  as PaymentType?,
        isOpen: null == isOpen
            ? _value.isOpen
            : isOpen // ignore: cast_nullable_to_non_nullable
                  as bool,
        transportPrice: null == transportPrice
            ? _value.transportPrice
            : transportPrice // ignore: cast_nullable_to_non_nullable
                  as double,
        cartItems: null == cartItems
            ? _value._cartItems
            : cartItems // ignore: cast_nullable_to_non_nullable
                  as List<CartItemResponse>,
        snapshotContactName: null == snapshotContactName
            ? _value.snapshotContactName
            : snapshotContactName // ignore: cast_nullable_to_non_nullable
                  as String,
        snapshotContactPhoneNumber: null == snapshotContactPhoneNumber
            ? _value.snapshotContactPhoneNumber
            : snapshotContactPhoneNumber // ignore: cast_nullable_to_non_nullable
                  as String,
        snapshotAddressName: null == snapshotAddressName
            ? _value.snapshotAddressName
            : snapshotAddressName // ignore: cast_nullable_to_non_nullable
                  as String,
        snapshotAddressLine1: null == snapshotAddressLine1
            ? _value.snapshotAddressLine1
            : snapshotAddressLine1 // ignore: cast_nullable_to_non_nullable
                  as String,
        snapshotAddressLine2: freezed == snapshotAddressLine2
            ? _value.snapshotAddressLine2
            : snapshotAddressLine2 // ignore: cast_nullable_to_non_nullable
                  as String?,
        snapshotSubDistrict: null == snapshotSubDistrict
            ? _value.snapshotSubDistrict
            : snapshotSubDistrict // ignore: cast_nullable_to_non_nullable
                  as String,
        snapshotDistrict: null == snapshotDistrict
            ? _value.snapshotDistrict
            : snapshotDistrict // ignore: cast_nullable_to_non_nullable
                  as String,
        snapshotProvince: null == snapshotProvince
            ? _value.snapshotProvince
            : snapshotProvince // ignore: cast_nullable_to_non_nullable
                  as String,
        snapshotZipCode: null == snapshotZipCode
            ? _value.snapshotZipCode
            : snapshotZipCode // ignore: cast_nullable_to_non_nullable
                  as String,
        snapshotLatitude: null == snapshotLatitude
            ? _value.snapshotLatitude
            : snapshotLatitude // ignore: cast_nullable_to_non_nullable
                  as double,
        snapshotLongitude: null == snapshotLongitude
            ? _value.snapshotLongitude
            : snapshotLongitude // ignore: cast_nullable_to_non_nullable
                  as double,
        snapshotNote: freezed == snapshotNote
            ? _value.snapshotNote
            : snapshotNote // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc

class _$CartResponseImpl extends _CartResponse {
  const _$CartResponseImpl({
    required this.cartId,
    required this.storeId,
    required this.storeName,
    required this.storeType,
    required this.storeImageUrl,
    required this.storeLatitude,
    required this.storeLongitude,
    required this.storeAddress,
    required this.orderType,
    this.paymentType,
    required this.isOpen,
    this.transportPrice = 0.0,
    required final List<CartItemResponse> cartItems,
    required this.snapshotContactName,
    required this.snapshotContactPhoneNumber,
    required this.snapshotAddressName,
    required this.snapshotAddressLine1,
    this.snapshotAddressLine2,
    required this.snapshotSubDistrict,
    required this.snapshotDistrict,
    required this.snapshotProvince,
    required this.snapshotZipCode,
    required this.snapshotLatitude,
    required this.snapshotLongitude,
    this.snapshotNote,
  }) : _cartItems = cartItems,
       super._();

  @override
  final int cartId;
  @override
  final int storeId;
  @override
  final String storeName;
  @override
  final StoreType storeType;
  @override
  final String storeImageUrl;
  @override
  final double storeLatitude;
  @override
  final double storeLongitude;
  @override
  final String storeAddress;
  @override
  final TransportType orderType;
  @override
  final PaymentType? paymentType;
  @override
  final bool isOpen;
  @override
  @JsonKey()
  final double transportPrice;
  final List<CartItemResponse> _cartItems;
  @override
  List<CartItemResponse> get cartItems {
    if (_cartItems is EqualUnmodifiableListView) return _cartItems;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_cartItems);
  }

  // Address snapshot fields
  @override
  final String snapshotContactName;
  @override
  final String snapshotContactPhoneNumber;
  @override
  final String snapshotAddressName;
  @override
  final String snapshotAddressLine1;
  @override
  final String? snapshotAddressLine2;
  @override
  final String snapshotSubDistrict;
  @override
  final String snapshotDistrict;
  @override
  final String snapshotProvince;
  @override
  final String snapshotZipCode;
  @override
  final double snapshotLatitude;
  @override
  final double snapshotLongitude;
  @override
  final String? snapshotNote;

  @override
  String toString() {
    return 'CartResponse(cartId: $cartId, storeId: $storeId, storeName: $storeName, storeType: $storeType, storeImageUrl: $storeImageUrl, storeLatitude: $storeLatitude, storeLongitude: $storeLongitude, storeAddress: $storeAddress, orderType: $orderType, paymentType: $paymentType, isOpen: $isOpen, transportPrice: $transportPrice, cartItems: $cartItems, snapshotContactName: $snapshotContactName, snapshotContactPhoneNumber: $snapshotContactPhoneNumber, snapshotAddressName: $snapshotAddressName, snapshotAddressLine1: $snapshotAddressLine1, snapshotAddressLine2: $snapshotAddressLine2, snapshotSubDistrict: $snapshotSubDistrict, snapshotDistrict: $snapshotDistrict, snapshotProvince: $snapshotProvince, snapshotZipCode: $snapshotZipCode, snapshotLatitude: $snapshotLatitude, snapshotLongitude: $snapshotLongitude, snapshotNote: $snapshotNote)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CartResponseImpl &&
            (identical(other.cartId, cartId) || other.cartId == cartId) &&
            (identical(other.storeId, storeId) || other.storeId == storeId) &&
            (identical(other.storeName, storeName) ||
                other.storeName == storeName) &&
            (identical(other.storeType, storeType) ||
                other.storeType == storeType) &&
            (identical(other.storeImageUrl, storeImageUrl) ||
                other.storeImageUrl == storeImageUrl) &&
            (identical(other.storeLatitude, storeLatitude) ||
                other.storeLatitude == storeLatitude) &&
            (identical(other.storeLongitude, storeLongitude) ||
                other.storeLongitude == storeLongitude) &&
            (identical(other.storeAddress, storeAddress) ||
                other.storeAddress == storeAddress) &&
            (identical(other.orderType, orderType) ||
                other.orderType == orderType) &&
            (identical(other.paymentType, paymentType) ||
                other.paymentType == paymentType) &&
            (identical(other.isOpen, isOpen) || other.isOpen == isOpen) &&
            (identical(other.transportPrice, transportPrice) ||
                other.transportPrice == transportPrice) &&
            const DeepCollectionEquality().equals(
              other._cartItems,
              _cartItems,
            ) &&
            (identical(other.snapshotContactName, snapshotContactName) ||
                other.snapshotContactName == snapshotContactName) &&
            (identical(
                  other.snapshotContactPhoneNumber,
                  snapshotContactPhoneNumber,
                ) ||
                other.snapshotContactPhoneNumber ==
                    snapshotContactPhoneNumber) &&
            (identical(other.snapshotAddressName, snapshotAddressName) ||
                other.snapshotAddressName == snapshotAddressName) &&
            (identical(other.snapshotAddressLine1, snapshotAddressLine1) ||
                other.snapshotAddressLine1 == snapshotAddressLine1) &&
            (identical(other.snapshotAddressLine2, snapshotAddressLine2) ||
                other.snapshotAddressLine2 == snapshotAddressLine2) &&
            (identical(other.snapshotSubDistrict, snapshotSubDistrict) ||
                other.snapshotSubDistrict == snapshotSubDistrict) &&
            (identical(other.snapshotDistrict, snapshotDistrict) ||
                other.snapshotDistrict == snapshotDistrict) &&
            (identical(other.snapshotProvince, snapshotProvince) ||
                other.snapshotProvince == snapshotProvince) &&
            (identical(other.snapshotZipCode, snapshotZipCode) ||
                other.snapshotZipCode == snapshotZipCode) &&
            (identical(other.snapshotLatitude, snapshotLatitude) ||
                other.snapshotLatitude == snapshotLatitude) &&
            (identical(other.snapshotLongitude, snapshotLongitude) ||
                other.snapshotLongitude == snapshotLongitude) &&
            (identical(other.snapshotNote, snapshotNote) ||
                other.snapshotNote == snapshotNote));
  }

  @override
  int get hashCode => Object.hashAll([
    runtimeType,
    cartId,
    storeId,
    storeName,
    storeType,
    storeImageUrl,
    storeLatitude,
    storeLongitude,
    storeAddress,
    orderType,
    paymentType,
    isOpen,
    transportPrice,
    const DeepCollectionEquality().hash(_cartItems),
    snapshotContactName,
    snapshotContactPhoneNumber,
    snapshotAddressName,
    snapshotAddressLine1,
    snapshotAddressLine2,
    snapshotSubDistrict,
    snapshotDistrict,
    snapshotProvince,
    snapshotZipCode,
    snapshotLatitude,
    snapshotLongitude,
    snapshotNote,
  ]);

  /// Create a copy of CartResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CartResponseImplCopyWith<_$CartResponseImpl> get copyWith =>
      __$$CartResponseImplCopyWithImpl<_$CartResponseImpl>(this, _$identity);
}

abstract class _CartResponse extends CartResponse {
  const factory _CartResponse({
    required final int cartId,
    required final int storeId,
    required final String storeName,
    required final StoreType storeType,
    required final String storeImageUrl,
    required final double storeLatitude,
    required final double storeLongitude,
    required final String storeAddress,
    required final TransportType orderType,
    final PaymentType? paymentType,
    required final bool isOpen,
    final double transportPrice,
    required final List<CartItemResponse> cartItems,
    required final String snapshotContactName,
    required final String snapshotContactPhoneNumber,
    required final String snapshotAddressName,
    required final String snapshotAddressLine1,
    final String? snapshotAddressLine2,
    required final String snapshotSubDistrict,
    required final String snapshotDistrict,
    required final String snapshotProvince,
    required final String snapshotZipCode,
    required final double snapshotLatitude,
    required final double snapshotLongitude,
    final String? snapshotNote,
  }) = _$CartResponseImpl;
  const _CartResponse._() : super._();

  @override
  int get cartId;
  @override
  int get storeId;
  @override
  String get storeName;
  @override
  StoreType get storeType;
  @override
  String get storeImageUrl;
  @override
  double get storeLatitude;
  @override
  double get storeLongitude;
  @override
  String get storeAddress;
  @override
  TransportType get orderType;
  @override
  PaymentType? get paymentType;
  @override
  bool get isOpen;
  @override
  double get transportPrice;
  @override
  List<CartItemResponse> get cartItems; // Address snapshot fields
  @override
  String get snapshotContactName;
  @override
  String get snapshotContactPhoneNumber;
  @override
  String get snapshotAddressName;
  @override
  String get snapshotAddressLine1;
  @override
  String? get snapshotAddressLine2;
  @override
  String get snapshotSubDistrict;
  @override
  String get snapshotDistrict;
  @override
  String get snapshotProvince;
  @override
  String get snapshotZipCode;
  @override
  double get snapshotLatitude;
  @override
  double get snapshotLongitude;
  @override
  String? get snapshotNote;

  /// Create a copy of CartResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CartResponseImplCopyWith<_$CartResponseImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
