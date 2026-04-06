// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cart_item_create_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$CartItemCreateRequest {
  int get menuId => throw _privateConstructorUsedError;
  int get quantity => throw _privateConstructorUsedError;
  List<CartItemAttributeValueCreateRequest> get attributeValues =>
      throw _privateConstructorUsedError;
  String? get additionalRequest => throw _privateConstructorUsedError;
  TransportType get orderType => throw _privateConstructorUsedError;
  PaymentType? get paymentType =>
      throw _privateConstructorUsedError; // Address snapshot fields (required)
  String get contactName => throw _privateConstructorUsedError;
  String get contactPhoneNumber => throw _privateConstructorUsedError;
  String get addressName => throw _privateConstructorUsedError;
  String get addressLine1 => throw _privateConstructorUsedError;
  String? get addressLine2 => throw _privateConstructorUsedError;
  String get subDistrict => throw _privateConstructorUsedError;
  String get district => throw _privateConstructorUsedError;
  String get province => throw _privateConstructorUsedError;
  String get zipCode => throw _privateConstructorUsedError;
  double get latitude => throw _privateConstructorUsedError;
  double get longitude => throw _privateConstructorUsedError;
  String? get note => throw _privateConstructorUsedError;

  /// Create a copy of CartItemCreateRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CartItemCreateRequestCopyWith<CartItemCreateRequest> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CartItemCreateRequestCopyWith<$Res> {
  factory $CartItemCreateRequestCopyWith(
    CartItemCreateRequest value,
    $Res Function(CartItemCreateRequest) then,
  ) = _$CartItemCreateRequestCopyWithImpl<$Res, CartItemCreateRequest>;
  @useResult
  $Res call({
    int menuId,
    int quantity,
    List<CartItemAttributeValueCreateRequest> attributeValues,
    String? additionalRequest,
    TransportType orderType,
    PaymentType? paymentType,
    String contactName,
    String contactPhoneNumber,
    String addressName,
    String addressLine1,
    String? addressLine2,
    String subDistrict,
    String district,
    String province,
    String zipCode,
    double latitude,
    double longitude,
    String? note,
  });
}

/// @nodoc
class _$CartItemCreateRequestCopyWithImpl<
  $Res,
  $Val extends CartItemCreateRequest
>
    implements $CartItemCreateRequestCopyWith<$Res> {
  _$CartItemCreateRequestCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CartItemCreateRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? menuId = null,
    Object? quantity = null,
    Object? attributeValues = null,
    Object? additionalRequest = freezed,
    Object? orderType = null,
    Object? paymentType = freezed,
    Object? contactName = null,
    Object? contactPhoneNumber = null,
    Object? addressName = null,
    Object? addressLine1 = null,
    Object? addressLine2 = freezed,
    Object? subDistrict = null,
    Object? district = null,
    Object? province = null,
    Object? zipCode = null,
    Object? latitude = null,
    Object? longitude = null,
    Object? note = freezed,
  }) {
    return _then(
      _value.copyWith(
            menuId: null == menuId
                ? _value.menuId
                : menuId // ignore: cast_nullable_to_non_nullable
                      as int,
            quantity: null == quantity
                ? _value.quantity
                : quantity // ignore: cast_nullable_to_non_nullable
                      as int,
            attributeValues: null == attributeValues
                ? _value.attributeValues
                : attributeValues // ignore: cast_nullable_to_non_nullable
                      as List<CartItemAttributeValueCreateRequest>,
            additionalRequest: freezed == additionalRequest
                ? _value.additionalRequest
                : additionalRequest // ignore: cast_nullable_to_non_nullable
                      as String?,
            orderType: null == orderType
                ? _value.orderType
                : orderType // ignore: cast_nullable_to_non_nullable
                      as TransportType,
            paymentType: freezed == paymentType
                ? _value.paymentType
                : paymentType // ignore: cast_nullable_to_non_nullable
                      as PaymentType?,
            contactName: null == contactName
                ? _value.contactName
                : contactName // ignore: cast_nullable_to_non_nullable
                      as String,
            contactPhoneNumber: null == contactPhoneNumber
                ? _value.contactPhoneNumber
                : contactPhoneNumber // ignore: cast_nullable_to_non_nullable
                      as String,
            addressName: null == addressName
                ? _value.addressName
                : addressName // ignore: cast_nullable_to_non_nullable
                      as String,
            addressLine1: null == addressLine1
                ? _value.addressLine1
                : addressLine1 // ignore: cast_nullable_to_non_nullable
                      as String,
            addressLine2: freezed == addressLine2
                ? _value.addressLine2
                : addressLine2 // ignore: cast_nullable_to_non_nullable
                      as String?,
            subDistrict: null == subDistrict
                ? _value.subDistrict
                : subDistrict // ignore: cast_nullable_to_non_nullable
                      as String,
            district: null == district
                ? _value.district
                : district // ignore: cast_nullable_to_non_nullable
                      as String,
            province: null == province
                ? _value.province
                : province // ignore: cast_nullable_to_non_nullable
                      as String,
            zipCode: null == zipCode
                ? _value.zipCode
                : zipCode // ignore: cast_nullable_to_non_nullable
                      as String,
            latitude: null == latitude
                ? _value.latitude
                : latitude // ignore: cast_nullable_to_non_nullable
                      as double,
            longitude: null == longitude
                ? _value.longitude
                : longitude // ignore: cast_nullable_to_non_nullable
                      as double,
            note: freezed == note
                ? _value.note
                : note // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$CartItemCreateRequestImplCopyWith<$Res>
    implements $CartItemCreateRequestCopyWith<$Res> {
  factory _$$CartItemCreateRequestImplCopyWith(
    _$CartItemCreateRequestImpl value,
    $Res Function(_$CartItemCreateRequestImpl) then,
  ) = __$$CartItemCreateRequestImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int menuId,
    int quantity,
    List<CartItemAttributeValueCreateRequest> attributeValues,
    String? additionalRequest,
    TransportType orderType,
    PaymentType? paymentType,
    String contactName,
    String contactPhoneNumber,
    String addressName,
    String addressLine1,
    String? addressLine2,
    String subDistrict,
    String district,
    String province,
    String zipCode,
    double latitude,
    double longitude,
    String? note,
  });
}

/// @nodoc
class __$$CartItemCreateRequestImplCopyWithImpl<$Res>
    extends
        _$CartItemCreateRequestCopyWithImpl<$Res, _$CartItemCreateRequestImpl>
    implements _$$CartItemCreateRequestImplCopyWith<$Res> {
  __$$CartItemCreateRequestImplCopyWithImpl(
    _$CartItemCreateRequestImpl _value,
    $Res Function(_$CartItemCreateRequestImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of CartItemCreateRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? menuId = null,
    Object? quantity = null,
    Object? attributeValues = null,
    Object? additionalRequest = freezed,
    Object? orderType = null,
    Object? paymentType = freezed,
    Object? contactName = null,
    Object? contactPhoneNumber = null,
    Object? addressName = null,
    Object? addressLine1 = null,
    Object? addressLine2 = freezed,
    Object? subDistrict = null,
    Object? district = null,
    Object? province = null,
    Object? zipCode = null,
    Object? latitude = null,
    Object? longitude = null,
    Object? note = freezed,
  }) {
    return _then(
      _$CartItemCreateRequestImpl(
        menuId: null == menuId
            ? _value.menuId
            : menuId // ignore: cast_nullable_to_non_nullable
                  as int,
        quantity: null == quantity
            ? _value.quantity
            : quantity // ignore: cast_nullable_to_non_nullable
                  as int,
        attributeValues: null == attributeValues
            ? _value._attributeValues
            : attributeValues // ignore: cast_nullable_to_non_nullable
                  as List<CartItemAttributeValueCreateRequest>,
        additionalRequest: freezed == additionalRequest
            ? _value.additionalRequest
            : additionalRequest // ignore: cast_nullable_to_non_nullable
                  as String?,
        orderType: null == orderType
            ? _value.orderType
            : orderType // ignore: cast_nullable_to_non_nullable
                  as TransportType,
        paymentType: freezed == paymentType
            ? _value.paymentType
            : paymentType // ignore: cast_nullable_to_non_nullable
                  as PaymentType?,
        contactName: null == contactName
            ? _value.contactName
            : contactName // ignore: cast_nullable_to_non_nullable
                  as String,
        contactPhoneNumber: null == contactPhoneNumber
            ? _value.contactPhoneNumber
            : contactPhoneNumber // ignore: cast_nullable_to_non_nullable
                  as String,
        addressName: null == addressName
            ? _value.addressName
            : addressName // ignore: cast_nullable_to_non_nullable
                  as String,
        addressLine1: null == addressLine1
            ? _value.addressLine1
            : addressLine1 // ignore: cast_nullable_to_non_nullable
                  as String,
        addressLine2: freezed == addressLine2
            ? _value.addressLine2
            : addressLine2 // ignore: cast_nullable_to_non_nullable
                  as String?,
        subDistrict: null == subDistrict
            ? _value.subDistrict
            : subDistrict // ignore: cast_nullable_to_non_nullable
                  as String,
        district: null == district
            ? _value.district
            : district // ignore: cast_nullable_to_non_nullable
                  as String,
        province: null == province
            ? _value.province
            : province // ignore: cast_nullable_to_non_nullable
                  as String,
        zipCode: null == zipCode
            ? _value.zipCode
            : zipCode // ignore: cast_nullable_to_non_nullable
                  as String,
        latitude: null == latitude
            ? _value.latitude
            : latitude // ignore: cast_nullable_to_non_nullable
                  as double,
        longitude: null == longitude
            ? _value.longitude
            : longitude // ignore: cast_nullable_to_non_nullable
                  as double,
        note: freezed == note
            ? _value.note
            : note // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc

class _$CartItemCreateRequestImpl extends _CartItemCreateRequest {
  const _$CartItemCreateRequestImpl({
    required this.menuId,
    required this.quantity,
    required final List<CartItemAttributeValueCreateRequest> attributeValues,
    this.additionalRequest,
    required this.orderType,
    required this.paymentType,
    required this.contactName,
    required this.contactPhoneNumber,
    required this.addressName,
    required this.addressLine1,
    this.addressLine2,
    required this.subDistrict,
    required this.district,
    required this.province,
    required this.zipCode,
    required this.latitude,
    required this.longitude,
    this.note,
  }) : _attributeValues = attributeValues,
       super._();

  @override
  final int menuId;
  @override
  final int quantity;
  final List<CartItemAttributeValueCreateRequest> _attributeValues;
  @override
  List<CartItemAttributeValueCreateRequest> get attributeValues {
    if (_attributeValues is EqualUnmodifiableListView) return _attributeValues;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_attributeValues);
  }

  @override
  final String? additionalRequest;
  @override
  final TransportType orderType;
  @override
  final PaymentType? paymentType;
  // Address snapshot fields (required)
  @override
  final String contactName;
  @override
  final String contactPhoneNumber;
  @override
  final String addressName;
  @override
  final String addressLine1;
  @override
  final String? addressLine2;
  @override
  final String subDistrict;
  @override
  final String district;
  @override
  final String province;
  @override
  final String zipCode;
  @override
  final double latitude;
  @override
  final double longitude;
  @override
  final String? note;

  @override
  String toString() {
    return 'CartItemCreateRequest(menuId: $menuId, quantity: $quantity, attributeValues: $attributeValues, additionalRequest: $additionalRequest, orderType: $orderType, paymentType: $paymentType, contactName: $contactName, contactPhoneNumber: $contactPhoneNumber, addressName: $addressName, addressLine1: $addressLine1, addressLine2: $addressLine2, subDistrict: $subDistrict, district: $district, province: $province, zipCode: $zipCode, latitude: $latitude, longitude: $longitude, note: $note)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CartItemCreateRequestImpl &&
            (identical(other.menuId, menuId) || other.menuId == menuId) &&
            (identical(other.quantity, quantity) ||
                other.quantity == quantity) &&
            const DeepCollectionEquality().equals(
              other._attributeValues,
              _attributeValues,
            ) &&
            (identical(other.additionalRequest, additionalRequest) ||
                other.additionalRequest == additionalRequest) &&
            (identical(other.orderType, orderType) ||
                other.orderType == orderType) &&
            (identical(other.paymentType, paymentType) ||
                other.paymentType == paymentType) &&
            (identical(other.contactName, contactName) ||
                other.contactName == contactName) &&
            (identical(other.contactPhoneNumber, contactPhoneNumber) ||
                other.contactPhoneNumber == contactPhoneNumber) &&
            (identical(other.addressName, addressName) ||
                other.addressName == addressName) &&
            (identical(other.addressLine1, addressLine1) ||
                other.addressLine1 == addressLine1) &&
            (identical(other.addressLine2, addressLine2) ||
                other.addressLine2 == addressLine2) &&
            (identical(other.subDistrict, subDistrict) ||
                other.subDistrict == subDistrict) &&
            (identical(other.district, district) ||
                other.district == district) &&
            (identical(other.province, province) ||
                other.province == province) &&
            (identical(other.zipCode, zipCode) || other.zipCode == zipCode) &&
            (identical(other.latitude, latitude) ||
                other.latitude == latitude) &&
            (identical(other.longitude, longitude) ||
                other.longitude == longitude) &&
            (identical(other.note, note) || other.note == note));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    menuId,
    quantity,
    const DeepCollectionEquality().hash(_attributeValues),
    additionalRequest,
    orderType,
    paymentType,
    contactName,
    contactPhoneNumber,
    addressName,
    addressLine1,
    addressLine2,
    subDistrict,
    district,
    province,
    zipCode,
    latitude,
    longitude,
    note,
  );

  /// Create a copy of CartItemCreateRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CartItemCreateRequestImplCopyWith<_$CartItemCreateRequestImpl>
  get copyWith =>
      __$$CartItemCreateRequestImplCopyWithImpl<_$CartItemCreateRequestImpl>(
        this,
        _$identity,
      );
}

abstract class _CartItemCreateRequest extends CartItemCreateRequest {
  const factory _CartItemCreateRequest({
    required final int menuId,
    required final int quantity,
    required final List<CartItemAttributeValueCreateRequest> attributeValues,
    final String? additionalRequest,
    required final TransportType orderType,
    required final PaymentType? paymentType,
    required final String contactName,
    required final String contactPhoneNumber,
    required final String addressName,
    required final String addressLine1,
    final String? addressLine2,
    required final String subDistrict,
    required final String district,
    required final String province,
    required final String zipCode,
    required final double latitude,
    required final double longitude,
    final String? note,
  }) = _$CartItemCreateRequestImpl;
  const _CartItemCreateRequest._() : super._();

  @override
  int get menuId;
  @override
  int get quantity;
  @override
  List<CartItemAttributeValueCreateRequest> get attributeValues;
  @override
  String? get additionalRequest;
  @override
  TransportType get orderType;
  @override
  PaymentType? get paymentType; // Address snapshot fields (required)
  @override
  String get contactName;
  @override
  String get contactPhoneNumber;
  @override
  String get addressName;
  @override
  String get addressLine1;
  @override
  String? get addressLine2;
  @override
  String get subDistrict;
  @override
  String get district;
  @override
  String get province;
  @override
  String get zipCode;
  @override
  double get latitude;
  @override
  double get longitude;
  @override
  String? get note;

  /// Create a copy of CartItemCreateRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CartItemCreateRequestImplCopyWith<_$CartItemCreateRequestImpl>
  get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$CartItemAttributeValueCreateRequest {
  int get attributeId => throw _privateConstructorUsedError;
  int get attributeValueId => throw _privateConstructorUsedError;

  /// Create a copy of CartItemAttributeValueCreateRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CartItemAttributeValueCreateRequestCopyWith<
    CartItemAttributeValueCreateRequest
  >
  get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CartItemAttributeValueCreateRequestCopyWith<$Res> {
  factory $CartItemAttributeValueCreateRequestCopyWith(
    CartItemAttributeValueCreateRequest value,
    $Res Function(CartItemAttributeValueCreateRequest) then,
  ) =
      _$CartItemAttributeValueCreateRequestCopyWithImpl<
        $Res,
        CartItemAttributeValueCreateRequest
      >;
  @useResult
  $Res call({int attributeId, int attributeValueId});
}

/// @nodoc
class _$CartItemAttributeValueCreateRequestCopyWithImpl<
  $Res,
  $Val extends CartItemAttributeValueCreateRequest
>
    implements $CartItemAttributeValueCreateRequestCopyWith<$Res> {
  _$CartItemAttributeValueCreateRequestCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CartItemAttributeValueCreateRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? attributeId = null, Object? attributeValueId = null}) {
    return _then(
      _value.copyWith(
            attributeId: null == attributeId
                ? _value.attributeId
                : attributeId // ignore: cast_nullable_to_non_nullable
                      as int,
            attributeValueId: null == attributeValueId
                ? _value.attributeValueId
                : attributeValueId // ignore: cast_nullable_to_non_nullable
                      as int,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$CartItemAttributeValueCreateRequestImplCopyWith<$Res>
    implements $CartItemAttributeValueCreateRequestCopyWith<$Res> {
  factory _$$CartItemAttributeValueCreateRequestImplCopyWith(
    _$CartItemAttributeValueCreateRequestImpl value,
    $Res Function(_$CartItemAttributeValueCreateRequestImpl) then,
  ) = __$$CartItemAttributeValueCreateRequestImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({int attributeId, int attributeValueId});
}

/// @nodoc
class __$$CartItemAttributeValueCreateRequestImplCopyWithImpl<$Res>
    extends
        _$CartItemAttributeValueCreateRequestCopyWithImpl<
          $Res,
          _$CartItemAttributeValueCreateRequestImpl
        >
    implements _$$CartItemAttributeValueCreateRequestImplCopyWith<$Res> {
  __$$CartItemAttributeValueCreateRequestImplCopyWithImpl(
    _$CartItemAttributeValueCreateRequestImpl _value,
    $Res Function(_$CartItemAttributeValueCreateRequestImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of CartItemAttributeValueCreateRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? attributeId = null, Object? attributeValueId = null}) {
    return _then(
      _$CartItemAttributeValueCreateRequestImpl(
        attributeId: null == attributeId
            ? _value.attributeId
            : attributeId // ignore: cast_nullable_to_non_nullable
                  as int,
        attributeValueId: null == attributeValueId
            ? _value.attributeValueId
            : attributeValueId // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }
}

/// @nodoc

class _$CartItemAttributeValueCreateRequestImpl
    extends _CartItemAttributeValueCreateRequest {
  const _$CartItemAttributeValueCreateRequestImpl({
    required this.attributeId,
    required this.attributeValueId,
  }) : super._();

  @override
  final int attributeId;
  @override
  final int attributeValueId;

  @override
  String toString() {
    return 'CartItemAttributeValueCreateRequest(attributeId: $attributeId, attributeValueId: $attributeValueId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CartItemAttributeValueCreateRequestImpl &&
            (identical(other.attributeId, attributeId) ||
                other.attributeId == attributeId) &&
            (identical(other.attributeValueId, attributeValueId) ||
                other.attributeValueId == attributeValueId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, attributeId, attributeValueId);

  /// Create a copy of CartItemAttributeValueCreateRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CartItemAttributeValueCreateRequestImplCopyWith<
    _$CartItemAttributeValueCreateRequestImpl
  >
  get copyWith =>
      __$$CartItemAttributeValueCreateRequestImplCopyWithImpl<
        _$CartItemAttributeValueCreateRequestImpl
      >(this, _$identity);
}

abstract class _CartItemAttributeValueCreateRequest
    extends CartItemAttributeValueCreateRequest {
  const factory _CartItemAttributeValueCreateRequest({
    required final int attributeId,
    required final int attributeValueId,
  }) = _$CartItemAttributeValueCreateRequestImpl;
  const _CartItemAttributeValueCreateRequest._() : super._();

  @override
  int get attributeId;
  @override
  int get attributeValueId;

  /// Create a copy of CartItemAttributeValueCreateRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CartItemAttributeValueCreateRequestImplCopyWith<
    _$CartItemAttributeValueCreateRequestImpl
  >
  get copyWith => throw _privateConstructorUsedError;
}
