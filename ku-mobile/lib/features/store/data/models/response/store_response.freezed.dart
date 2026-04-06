// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'store_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$StoreResponse {
  int get storeId => throw _privateConstructorUsedError;
  String get storeName => throw _privateConstructorUsedError;
  StoreType get storeType => throw _privateConstructorUsedError;
  StoreStatus get storeStatus => throw _privateConstructorUsedError;
  String get storeImagePath => throw _privateConstructorUsedError;
  String get address => throw _privateConstructorUsedError;
  double get latitude => throw _privateConstructorUsedError;
  double get longitude => throw _privateConstructorUsedError;
  String get phoneNumber => throw _privateConstructorUsedError;
  List<OpenTimeResponse> get openTimes => throw _privateConstructorUsedError;
  List<StoreCategoriesResponse> get storeCategories =>
      throw _privateConstructorUsedError;
  double get rating => throw _privateConstructorUsedError;
  int get reviewCount =>
      throw _privateConstructorUsedError; // Per-star review counts (only for customer-submitted reviews)
  int get star1Count => throw _privateConstructorUsedError;
  int get star2Count => throw _privateConstructorUsedError;
  int get star3Count => throw _privateConstructorUsedError;
  int get star4Count => throw _privateConstructorUsedError;
  int get star5Count => throw _privateConstructorUsedError;
  double? get distance => throw _privateConstructorUsedError;

  /// Delivery price in THB when distance is provided; omit otherwise
  double? get deliveryPrice => throw _privateConstructorUsedError;
  int? get behaviorScore => throw _privateConstructorUsedError;
  bool? get isVerify => throw _privateConstructorUsedError;

  /// Create a copy of StoreResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $StoreResponseCopyWith<StoreResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $StoreResponseCopyWith<$Res> {
  factory $StoreResponseCopyWith(
    StoreResponse value,
    $Res Function(StoreResponse) then,
  ) = _$StoreResponseCopyWithImpl<$Res, StoreResponse>;
  @useResult
  $Res call({
    int storeId,
    String storeName,
    StoreType storeType,
    StoreStatus storeStatus,
    String storeImagePath,
    String address,
    double latitude,
    double longitude,
    String phoneNumber,
    List<OpenTimeResponse> openTimes,
    List<StoreCategoriesResponse> storeCategories,
    double rating,
    int reviewCount,
    int star1Count,
    int star2Count,
    int star3Count,
    int star4Count,
    int star5Count,
    double? distance,
    double? deliveryPrice,
    int? behaviorScore,
    bool? isVerify,
  });
}

/// @nodoc
class _$StoreResponseCopyWithImpl<$Res, $Val extends StoreResponse>
    implements $StoreResponseCopyWith<$Res> {
  _$StoreResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of StoreResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? storeId = null,
    Object? storeName = null,
    Object? storeType = null,
    Object? storeStatus = null,
    Object? storeImagePath = null,
    Object? address = null,
    Object? latitude = null,
    Object? longitude = null,
    Object? phoneNumber = null,
    Object? openTimes = null,
    Object? storeCategories = null,
    Object? rating = null,
    Object? reviewCount = null,
    Object? star1Count = null,
    Object? star2Count = null,
    Object? star3Count = null,
    Object? star4Count = null,
    Object? star5Count = null,
    Object? distance = freezed,
    Object? deliveryPrice = freezed,
    Object? behaviorScore = freezed,
    Object? isVerify = freezed,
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
            storeType: null == storeType
                ? _value.storeType
                : storeType // ignore: cast_nullable_to_non_nullable
                      as StoreType,
            storeStatus: null == storeStatus
                ? _value.storeStatus
                : storeStatus // ignore: cast_nullable_to_non_nullable
                      as StoreStatus,
            storeImagePath: null == storeImagePath
                ? _value.storeImagePath
                : storeImagePath // ignore: cast_nullable_to_non_nullable
                      as String,
            address: null == address
                ? _value.address
                : address // ignore: cast_nullable_to_non_nullable
                      as String,
            latitude: null == latitude
                ? _value.latitude
                : latitude // ignore: cast_nullable_to_non_nullable
                      as double,
            longitude: null == longitude
                ? _value.longitude
                : longitude // ignore: cast_nullable_to_non_nullable
                      as double,
            phoneNumber: null == phoneNumber
                ? _value.phoneNumber
                : phoneNumber // ignore: cast_nullable_to_non_nullable
                      as String,
            openTimes: null == openTimes
                ? _value.openTimes
                : openTimes // ignore: cast_nullable_to_non_nullable
                      as List<OpenTimeResponse>,
            storeCategories: null == storeCategories
                ? _value.storeCategories
                : storeCategories // ignore: cast_nullable_to_non_nullable
                      as List<StoreCategoriesResponse>,
            rating: null == rating
                ? _value.rating
                : rating // ignore: cast_nullable_to_non_nullable
                      as double,
            reviewCount: null == reviewCount
                ? _value.reviewCount
                : reviewCount // ignore: cast_nullable_to_non_nullable
                      as int,
            star1Count: null == star1Count
                ? _value.star1Count
                : star1Count // ignore: cast_nullable_to_non_nullable
                      as int,
            star2Count: null == star2Count
                ? _value.star2Count
                : star2Count // ignore: cast_nullable_to_non_nullable
                      as int,
            star3Count: null == star3Count
                ? _value.star3Count
                : star3Count // ignore: cast_nullable_to_non_nullable
                      as int,
            star4Count: null == star4Count
                ? _value.star4Count
                : star4Count // ignore: cast_nullable_to_non_nullable
                      as int,
            star5Count: null == star5Count
                ? _value.star5Count
                : star5Count // ignore: cast_nullable_to_non_nullable
                      as int,
            distance: freezed == distance
                ? _value.distance
                : distance // ignore: cast_nullable_to_non_nullable
                      as double?,
            deliveryPrice: freezed == deliveryPrice
                ? _value.deliveryPrice
                : deliveryPrice // ignore: cast_nullable_to_non_nullable
                      as double?,
            behaviorScore: freezed == behaviorScore
                ? _value.behaviorScore
                : behaviorScore // ignore: cast_nullable_to_non_nullable
                      as int?,
            isVerify: freezed == isVerify
                ? _value.isVerify
                : isVerify // ignore: cast_nullable_to_non_nullable
                      as bool?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$StoreResponseImplCopyWith<$Res>
    implements $StoreResponseCopyWith<$Res> {
  factory _$$StoreResponseImplCopyWith(
    _$StoreResponseImpl value,
    $Res Function(_$StoreResponseImpl) then,
  ) = __$$StoreResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int storeId,
    String storeName,
    StoreType storeType,
    StoreStatus storeStatus,
    String storeImagePath,
    String address,
    double latitude,
    double longitude,
    String phoneNumber,
    List<OpenTimeResponse> openTimes,
    List<StoreCategoriesResponse> storeCategories,
    double rating,
    int reviewCount,
    int star1Count,
    int star2Count,
    int star3Count,
    int star4Count,
    int star5Count,
    double? distance,
    double? deliveryPrice,
    int? behaviorScore,
    bool? isVerify,
  });
}

/// @nodoc
class __$$StoreResponseImplCopyWithImpl<$Res>
    extends _$StoreResponseCopyWithImpl<$Res, _$StoreResponseImpl>
    implements _$$StoreResponseImplCopyWith<$Res> {
  __$$StoreResponseImplCopyWithImpl(
    _$StoreResponseImpl _value,
    $Res Function(_$StoreResponseImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of StoreResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? storeId = null,
    Object? storeName = null,
    Object? storeType = null,
    Object? storeStatus = null,
    Object? storeImagePath = null,
    Object? address = null,
    Object? latitude = null,
    Object? longitude = null,
    Object? phoneNumber = null,
    Object? openTimes = null,
    Object? storeCategories = null,
    Object? rating = null,
    Object? reviewCount = null,
    Object? star1Count = null,
    Object? star2Count = null,
    Object? star3Count = null,
    Object? star4Count = null,
    Object? star5Count = null,
    Object? distance = freezed,
    Object? deliveryPrice = freezed,
    Object? behaviorScore = freezed,
    Object? isVerify = freezed,
  }) {
    return _then(
      _$StoreResponseImpl(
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
        storeStatus: null == storeStatus
            ? _value.storeStatus
            : storeStatus // ignore: cast_nullable_to_non_nullable
                  as StoreStatus,
        storeImagePath: null == storeImagePath
            ? _value.storeImagePath
            : storeImagePath // ignore: cast_nullable_to_non_nullable
                  as String,
        address: null == address
            ? _value.address
            : address // ignore: cast_nullable_to_non_nullable
                  as String,
        latitude: null == latitude
            ? _value.latitude
            : latitude // ignore: cast_nullable_to_non_nullable
                  as double,
        longitude: null == longitude
            ? _value.longitude
            : longitude // ignore: cast_nullable_to_non_nullable
                  as double,
        phoneNumber: null == phoneNumber
            ? _value.phoneNumber
            : phoneNumber // ignore: cast_nullable_to_non_nullable
                  as String,
        openTimes: null == openTimes
            ? _value._openTimes
            : openTimes // ignore: cast_nullable_to_non_nullable
                  as List<OpenTimeResponse>,
        storeCategories: null == storeCategories
            ? _value._storeCategories
            : storeCategories // ignore: cast_nullable_to_non_nullable
                  as List<StoreCategoriesResponse>,
        rating: null == rating
            ? _value.rating
            : rating // ignore: cast_nullable_to_non_nullable
                  as double,
        reviewCount: null == reviewCount
            ? _value.reviewCount
            : reviewCount // ignore: cast_nullable_to_non_nullable
                  as int,
        star1Count: null == star1Count
            ? _value.star1Count
            : star1Count // ignore: cast_nullable_to_non_nullable
                  as int,
        star2Count: null == star2Count
            ? _value.star2Count
            : star2Count // ignore: cast_nullable_to_non_nullable
                  as int,
        star3Count: null == star3Count
            ? _value.star3Count
            : star3Count // ignore: cast_nullable_to_non_nullable
                  as int,
        star4Count: null == star4Count
            ? _value.star4Count
            : star4Count // ignore: cast_nullable_to_non_nullable
                  as int,
        star5Count: null == star5Count
            ? _value.star5Count
            : star5Count // ignore: cast_nullable_to_non_nullable
                  as int,
        distance: freezed == distance
            ? _value.distance
            : distance // ignore: cast_nullable_to_non_nullable
                  as double?,
        deliveryPrice: freezed == deliveryPrice
            ? _value.deliveryPrice
            : deliveryPrice // ignore: cast_nullable_to_non_nullable
                  as double?,
        behaviorScore: freezed == behaviorScore
            ? _value.behaviorScore
            : behaviorScore // ignore: cast_nullable_to_non_nullable
                  as int?,
        isVerify: freezed == isVerify
            ? _value.isVerify
            : isVerify // ignore: cast_nullable_to_non_nullable
                  as bool?,
      ),
    );
  }
}

/// @nodoc

class _$StoreResponseImpl extends _StoreResponse {
  const _$StoreResponseImpl({
    required this.storeId,
    required this.storeName,
    required this.storeType,
    required this.storeStatus,
    required this.storeImagePath,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.phoneNumber,
    required final List<OpenTimeResponse> openTimes,
    required final List<StoreCategoriesResponse> storeCategories,
    required this.rating,
    this.reviewCount = 0,
    this.star1Count = 0,
    this.star2Count = 0,
    this.star3Count = 0,
    this.star4Count = 0,
    this.star5Count = 0,
    this.distance,
    this.deliveryPrice,
    this.behaviorScore,
    this.isVerify,
  }) : _openTimes = openTimes,
       _storeCategories = storeCategories,
       super._();

  @override
  final int storeId;
  @override
  final String storeName;
  @override
  final StoreType storeType;
  @override
  final StoreStatus storeStatus;
  @override
  final String storeImagePath;
  @override
  final String address;
  @override
  final double latitude;
  @override
  final double longitude;
  @override
  final String phoneNumber;
  final List<OpenTimeResponse> _openTimes;
  @override
  List<OpenTimeResponse> get openTimes {
    if (_openTimes is EqualUnmodifiableListView) return _openTimes;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_openTimes);
  }

  final List<StoreCategoriesResponse> _storeCategories;
  @override
  List<StoreCategoriesResponse> get storeCategories {
    if (_storeCategories is EqualUnmodifiableListView) return _storeCategories;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_storeCategories);
  }

  @override
  final double rating;
  @override
  @JsonKey()
  final int reviewCount;
  // Per-star review counts (only for customer-submitted reviews)
  @override
  @JsonKey()
  final int star1Count;
  @override
  @JsonKey()
  final int star2Count;
  @override
  @JsonKey()
  final int star3Count;
  @override
  @JsonKey()
  final int star4Count;
  @override
  @JsonKey()
  final int star5Count;
  @override
  final double? distance;

  /// Delivery price in THB when distance is provided; omit otherwise
  @override
  final double? deliveryPrice;
  @override
  final int? behaviorScore;
  @override
  final bool? isVerify;

  @override
  String toString() {
    return 'StoreResponse(storeId: $storeId, storeName: $storeName, storeType: $storeType, storeStatus: $storeStatus, storeImagePath: $storeImagePath, address: $address, latitude: $latitude, longitude: $longitude, phoneNumber: $phoneNumber, openTimes: $openTimes, storeCategories: $storeCategories, rating: $rating, reviewCount: $reviewCount, star1Count: $star1Count, star2Count: $star2Count, star3Count: $star3Count, star4Count: $star4Count, star5Count: $star5Count, distance: $distance, deliveryPrice: $deliveryPrice, behaviorScore: $behaviorScore, isVerify: $isVerify)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$StoreResponseImpl &&
            (identical(other.storeId, storeId) || other.storeId == storeId) &&
            (identical(other.storeName, storeName) ||
                other.storeName == storeName) &&
            (identical(other.storeType, storeType) ||
                other.storeType == storeType) &&
            (identical(other.storeStatus, storeStatus) ||
                other.storeStatus == storeStatus) &&
            (identical(other.storeImagePath, storeImagePath) ||
                other.storeImagePath == storeImagePath) &&
            (identical(other.address, address) || other.address == address) &&
            (identical(other.latitude, latitude) ||
                other.latitude == latitude) &&
            (identical(other.longitude, longitude) ||
                other.longitude == longitude) &&
            (identical(other.phoneNumber, phoneNumber) ||
                other.phoneNumber == phoneNumber) &&
            const DeepCollectionEquality().equals(
              other._openTimes,
              _openTimes,
            ) &&
            const DeepCollectionEquality().equals(
              other._storeCategories,
              _storeCategories,
            ) &&
            (identical(other.rating, rating) || other.rating == rating) &&
            (identical(other.reviewCount, reviewCount) ||
                other.reviewCount == reviewCount) &&
            (identical(other.star1Count, star1Count) ||
                other.star1Count == star1Count) &&
            (identical(other.star2Count, star2Count) ||
                other.star2Count == star2Count) &&
            (identical(other.star3Count, star3Count) ||
                other.star3Count == star3Count) &&
            (identical(other.star4Count, star4Count) ||
                other.star4Count == star4Count) &&
            (identical(other.star5Count, star5Count) ||
                other.star5Count == star5Count) &&
            (identical(other.distance, distance) ||
                other.distance == distance) &&
            (identical(other.deliveryPrice, deliveryPrice) ||
                other.deliveryPrice == deliveryPrice) &&
            (identical(other.behaviorScore, behaviorScore) ||
                other.behaviorScore == behaviorScore) &&
            (identical(other.isVerify, isVerify) ||
                other.isVerify == isVerify));
  }

  @override
  int get hashCode => Object.hashAll([
    runtimeType,
    storeId,
    storeName,
    storeType,
    storeStatus,
    storeImagePath,
    address,
    latitude,
    longitude,
    phoneNumber,
    const DeepCollectionEquality().hash(_openTimes),
    const DeepCollectionEquality().hash(_storeCategories),
    rating,
    reviewCount,
    star1Count,
    star2Count,
    star3Count,
    star4Count,
    star5Count,
    distance,
    deliveryPrice,
    behaviorScore,
    isVerify,
  ]);

  /// Create a copy of StoreResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$StoreResponseImplCopyWith<_$StoreResponseImpl> get copyWith =>
      __$$StoreResponseImplCopyWithImpl<_$StoreResponseImpl>(this, _$identity);
}

abstract class _StoreResponse extends StoreResponse {
  const factory _StoreResponse({
    required final int storeId,
    required final String storeName,
    required final StoreType storeType,
    required final StoreStatus storeStatus,
    required final String storeImagePath,
    required final String address,
    required final double latitude,
    required final double longitude,
    required final String phoneNumber,
    required final List<OpenTimeResponse> openTimes,
    required final List<StoreCategoriesResponse> storeCategories,
    required final double rating,
    final int reviewCount,
    final int star1Count,
    final int star2Count,
    final int star3Count,
    final int star4Count,
    final int star5Count,
    final double? distance,
    final double? deliveryPrice,
    final int? behaviorScore,
    final bool? isVerify,
  }) = _$StoreResponseImpl;
  const _StoreResponse._() : super._();

  @override
  int get storeId;
  @override
  String get storeName;
  @override
  StoreType get storeType;
  @override
  StoreStatus get storeStatus;
  @override
  String get storeImagePath;
  @override
  String get address;
  @override
  double get latitude;
  @override
  double get longitude;
  @override
  String get phoneNumber;
  @override
  List<OpenTimeResponse> get openTimes;
  @override
  List<StoreCategoriesResponse> get storeCategories;
  @override
  double get rating;
  @override
  int get reviewCount; // Per-star review counts (only for customer-submitted reviews)
  @override
  int get star1Count;
  @override
  int get star2Count;
  @override
  int get star3Count;
  @override
  int get star4Count;
  @override
  int get star5Count;
  @override
  double? get distance;

  /// Delivery price in THB when distance is provided; omit otherwise
  @override
  double? get deliveryPrice;
  @override
  int? get behaviorScore;
  @override
  bool? get isVerify;

  /// Create a copy of StoreResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$StoreResponseImplCopyWith<_$StoreResponseImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
