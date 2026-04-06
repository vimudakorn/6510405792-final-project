// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'store.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$Store {
  int get storeId => throw _privateConstructorUsedError;
  String get storeName => throw _privateConstructorUsedError;
  String? get storeDescription => throw _privateConstructorUsedError;
  String get storeAddress => throw _privateConstructorUsedError;
  String? get storeImage => throw _privateConstructorUsedError;
  String get storeLatitude => throw _privateConstructorUsedError;
  String get storeLongitude => throw _privateConstructorUsedError;
  double get rating => throw _privateConstructorUsedError;
  int get reviewsCount =>
      throw _privateConstructorUsedError; // Per-star review counts (only for customer-submitted reviews)
  int get star1Count => throw _privateConstructorUsedError;
  int get star2Count => throw _privateConstructorUsedError;
  int get star3Count => throw _privateConstructorUsedError;
  int get star4Count => throw _privateConstructorUsedError;
  int get star5Count => throw _privateConstructorUsedError;

  /// Distance in km from user's location (when provided in API)
  double? get distanceInKm => throw _privateConstructorUsedError;

  /// Delivery price in THB when distance is provided
  double? get deliveryPriceInThb => throw _privateConstructorUsedError;
  List<OpenTime> get openTimes => throw _privateConstructorUsedError;
  List<StoreCategory> get storeCategories => throw _privateConstructorUsedError;
  StoreType get storeType => throw _privateConstructorUsedError;
  StoreStatus get storeStatus => throw _privateConstructorUsedError;
  int? get behaviorScore => throw _privateConstructorUsedError;
  bool? get isVerify => throw _privateConstructorUsedError;

  /// Create a copy of Store
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $StoreCopyWith<Store> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $StoreCopyWith<$Res> {
  factory $StoreCopyWith(Store value, $Res Function(Store) then) =
      _$StoreCopyWithImpl<$Res, Store>;
  @useResult
  $Res call({
    int storeId,
    String storeName,
    String? storeDescription,
    String storeAddress,
    String? storeImage,
    String storeLatitude,
    String storeLongitude,
    double rating,
    int reviewsCount,
    int star1Count,
    int star2Count,
    int star3Count,
    int star4Count,
    int star5Count,
    double? distanceInKm,
    double? deliveryPriceInThb,
    List<OpenTime> openTimes,
    List<StoreCategory> storeCategories,
    StoreType storeType,
    StoreStatus storeStatus,
    int? behaviorScore,
    bool? isVerify,
  });
}

/// @nodoc
class _$StoreCopyWithImpl<$Res, $Val extends Store>
    implements $StoreCopyWith<$Res> {
  _$StoreCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Store
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? storeId = null,
    Object? storeName = null,
    Object? storeDescription = freezed,
    Object? storeAddress = null,
    Object? storeImage = freezed,
    Object? storeLatitude = null,
    Object? storeLongitude = null,
    Object? rating = null,
    Object? reviewsCount = null,
    Object? star1Count = null,
    Object? star2Count = null,
    Object? star3Count = null,
    Object? star4Count = null,
    Object? star5Count = null,
    Object? distanceInKm = freezed,
    Object? deliveryPriceInThb = freezed,
    Object? openTimes = null,
    Object? storeCategories = null,
    Object? storeType = null,
    Object? storeStatus = null,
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
            storeDescription: freezed == storeDescription
                ? _value.storeDescription
                : storeDescription // ignore: cast_nullable_to_non_nullable
                      as String?,
            storeAddress: null == storeAddress
                ? _value.storeAddress
                : storeAddress // ignore: cast_nullable_to_non_nullable
                      as String,
            storeImage: freezed == storeImage
                ? _value.storeImage
                : storeImage // ignore: cast_nullable_to_non_nullable
                      as String?,
            storeLatitude: null == storeLatitude
                ? _value.storeLatitude
                : storeLatitude // ignore: cast_nullable_to_non_nullable
                      as String,
            storeLongitude: null == storeLongitude
                ? _value.storeLongitude
                : storeLongitude // ignore: cast_nullable_to_non_nullable
                      as String,
            rating: null == rating
                ? _value.rating
                : rating // ignore: cast_nullable_to_non_nullable
                      as double,
            reviewsCount: null == reviewsCount
                ? _value.reviewsCount
                : reviewsCount // ignore: cast_nullable_to_non_nullable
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
            distanceInKm: freezed == distanceInKm
                ? _value.distanceInKm
                : distanceInKm // ignore: cast_nullable_to_non_nullable
                      as double?,
            deliveryPriceInThb: freezed == deliveryPriceInThb
                ? _value.deliveryPriceInThb
                : deliveryPriceInThb // ignore: cast_nullable_to_non_nullable
                      as double?,
            openTimes: null == openTimes
                ? _value.openTimes
                : openTimes // ignore: cast_nullable_to_non_nullable
                      as List<OpenTime>,
            storeCategories: null == storeCategories
                ? _value.storeCategories
                : storeCategories // ignore: cast_nullable_to_non_nullable
                      as List<StoreCategory>,
            storeType: null == storeType
                ? _value.storeType
                : storeType // ignore: cast_nullable_to_non_nullable
                      as StoreType,
            storeStatus: null == storeStatus
                ? _value.storeStatus
                : storeStatus // ignore: cast_nullable_to_non_nullable
                      as StoreStatus,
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
abstract class _$$StoreImplCopyWith<$Res> implements $StoreCopyWith<$Res> {
  factory _$$StoreImplCopyWith(
    _$StoreImpl value,
    $Res Function(_$StoreImpl) then,
  ) = __$$StoreImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int storeId,
    String storeName,
    String? storeDescription,
    String storeAddress,
    String? storeImage,
    String storeLatitude,
    String storeLongitude,
    double rating,
    int reviewsCount,
    int star1Count,
    int star2Count,
    int star3Count,
    int star4Count,
    int star5Count,
    double? distanceInKm,
    double? deliveryPriceInThb,
    List<OpenTime> openTimes,
    List<StoreCategory> storeCategories,
    StoreType storeType,
    StoreStatus storeStatus,
    int? behaviorScore,
    bool? isVerify,
  });
}

/// @nodoc
class __$$StoreImplCopyWithImpl<$Res>
    extends _$StoreCopyWithImpl<$Res, _$StoreImpl>
    implements _$$StoreImplCopyWith<$Res> {
  __$$StoreImplCopyWithImpl(
    _$StoreImpl _value,
    $Res Function(_$StoreImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of Store
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? storeId = null,
    Object? storeName = null,
    Object? storeDescription = freezed,
    Object? storeAddress = null,
    Object? storeImage = freezed,
    Object? storeLatitude = null,
    Object? storeLongitude = null,
    Object? rating = null,
    Object? reviewsCount = null,
    Object? star1Count = null,
    Object? star2Count = null,
    Object? star3Count = null,
    Object? star4Count = null,
    Object? star5Count = null,
    Object? distanceInKm = freezed,
    Object? deliveryPriceInThb = freezed,
    Object? openTimes = null,
    Object? storeCategories = null,
    Object? storeType = null,
    Object? storeStatus = null,
    Object? behaviorScore = freezed,
    Object? isVerify = freezed,
  }) {
    return _then(
      _$StoreImpl(
        storeId: null == storeId
            ? _value.storeId
            : storeId // ignore: cast_nullable_to_non_nullable
                  as int,
        storeName: null == storeName
            ? _value.storeName
            : storeName // ignore: cast_nullable_to_non_nullable
                  as String,
        storeDescription: freezed == storeDescription
            ? _value.storeDescription
            : storeDescription // ignore: cast_nullable_to_non_nullable
                  as String?,
        storeAddress: null == storeAddress
            ? _value.storeAddress
            : storeAddress // ignore: cast_nullable_to_non_nullable
                  as String,
        storeImage: freezed == storeImage
            ? _value.storeImage
            : storeImage // ignore: cast_nullable_to_non_nullable
                  as String?,
        storeLatitude: null == storeLatitude
            ? _value.storeLatitude
            : storeLatitude // ignore: cast_nullable_to_non_nullable
                  as String,
        storeLongitude: null == storeLongitude
            ? _value.storeLongitude
            : storeLongitude // ignore: cast_nullable_to_non_nullable
                  as String,
        rating: null == rating
            ? _value.rating
            : rating // ignore: cast_nullable_to_non_nullable
                  as double,
        reviewsCount: null == reviewsCount
            ? _value.reviewsCount
            : reviewsCount // ignore: cast_nullable_to_non_nullable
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
        distanceInKm: freezed == distanceInKm
            ? _value.distanceInKm
            : distanceInKm // ignore: cast_nullable_to_non_nullable
                  as double?,
        deliveryPriceInThb: freezed == deliveryPriceInThb
            ? _value.deliveryPriceInThb
            : deliveryPriceInThb // ignore: cast_nullable_to_non_nullable
                  as double?,
        openTimes: null == openTimes
            ? _value._openTimes
            : openTimes // ignore: cast_nullable_to_non_nullable
                  as List<OpenTime>,
        storeCategories: null == storeCategories
            ? _value._storeCategories
            : storeCategories // ignore: cast_nullable_to_non_nullable
                  as List<StoreCategory>,
        storeType: null == storeType
            ? _value.storeType
            : storeType // ignore: cast_nullable_to_non_nullable
                  as StoreType,
        storeStatus: null == storeStatus
            ? _value.storeStatus
            : storeStatus // ignore: cast_nullable_to_non_nullable
                  as StoreStatus,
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

class _$StoreImpl extends _Store {
  const _$StoreImpl({
    required this.storeId,
    required this.storeName,
    this.storeDescription,
    required this.storeAddress,
    this.storeImage,
    required this.storeLatitude,
    required this.storeLongitude,
    required this.rating,
    required this.reviewsCount,
    this.star1Count = 0,
    this.star2Count = 0,
    this.star3Count = 0,
    this.star4Count = 0,
    this.star5Count = 0,
    this.distanceInKm,
    this.deliveryPriceInThb,
    required final List<OpenTime> openTimes,
    required final List<StoreCategory> storeCategories,
    required this.storeType,
    required this.storeStatus,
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
  final String? storeDescription;
  @override
  final String storeAddress;
  @override
  final String? storeImage;
  @override
  final String storeLatitude;
  @override
  final String storeLongitude;
  @override
  final double rating;
  @override
  final int reviewsCount;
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

  /// Distance in km from user's location (when provided in API)
  @override
  final double? distanceInKm;

  /// Delivery price in THB when distance is provided
  @override
  final double? deliveryPriceInThb;
  final List<OpenTime> _openTimes;
  @override
  List<OpenTime> get openTimes {
    if (_openTimes is EqualUnmodifiableListView) return _openTimes;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_openTimes);
  }

  final List<StoreCategory> _storeCategories;
  @override
  List<StoreCategory> get storeCategories {
    if (_storeCategories is EqualUnmodifiableListView) return _storeCategories;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_storeCategories);
  }

  @override
  final StoreType storeType;
  @override
  final StoreStatus storeStatus;
  @override
  final int? behaviorScore;
  @override
  final bool? isVerify;

  @override
  String toString() {
    return 'Store(storeId: $storeId, storeName: $storeName, storeDescription: $storeDescription, storeAddress: $storeAddress, storeImage: $storeImage, storeLatitude: $storeLatitude, storeLongitude: $storeLongitude, rating: $rating, reviewsCount: $reviewsCount, star1Count: $star1Count, star2Count: $star2Count, star3Count: $star3Count, star4Count: $star4Count, star5Count: $star5Count, distanceInKm: $distanceInKm, deliveryPriceInThb: $deliveryPriceInThb, openTimes: $openTimes, storeCategories: $storeCategories, storeType: $storeType, storeStatus: $storeStatus, behaviorScore: $behaviorScore, isVerify: $isVerify)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$StoreImpl &&
            (identical(other.storeId, storeId) || other.storeId == storeId) &&
            (identical(other.storeName, storeName) ||
                other.storeName == storeName) &&
            (identical(other.storeDescription, storeDescription) ||
                other.storeDescription == storeDescription) &&
            (identical(other.storeAddress, storeAddress) ||
                other.storeAddress == storeAddress) &&
            (identical(other.storeImage, storeImage) ||
                other.storeImage == storeImage) &&
            (identical(other.storeLatitude, storeLatitude) ||
                other.storeLatitude == storeLatitude) &&
            (identical(other.storeLongitude, storeLongitude) ||
                other.storeLongitude == storeLongitude) &&
            (identical(other.rating, rating) || other.rating == rating) &&
            (identical(other.reviewsCount, reviewsCount) ||
                other.reviewsCount == reviewsCount) &&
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
            (identical(other.distanceInKm, distanceInKm) ||
                other.distanceInKm == distanceInKm) &&
            (identical(other.deliveryPriceInThb, deliveryPriceInThb) ||
                other.deliveryPriceInThb == deliveryPriceInThb) &&
            const DeepCollectionEquality().equals(
              other._openTimes,
              _openTimes,
            ) &&
            const DeepCollectionEquality().equals(
              other._storeCategories,
              _storeCategories,
            ) &&
            (identical(other.storeType, storeType) ||
                other.storeType == storeType) &&
            (identical(other.storeStatus, storeStatus) ||
                other.storeStatus == storeStatus) &&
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
    storeDescription,
    storeAddress,
    storeImage,
    storeLatitude,
    storeLongitude,
    rating,
    reviewsCount,
    star1Count,
    star2Count,
    star3Count,
    star4Count,
    star5Count,
    distanceInKm,
    deliveryPriceInThb,
    const DeepCollectionEquality().hash(_openTimes),
    const DeepCollectionEquality().hash(_storeCategories),
    storeType,
    storeStatus,
    behaviorScore,
    isVerify,
  ]);

  /// Create a copy of Store
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$StoreImplCopyWith<_$StoreImpl> get copyWith =>
      __$$StoreImplCopyWithImpl<_$StoreImpl>(this, _$identity);
}

abstract class _Store extends Store {
  const factory _Store({
    required final int storeId,
    required final String storeName,
    final String? storeDescription,
    required final String storeAddress,
    final String? storeImage,
    required final String storeLatitude,
    required final String storeLongitude,
    required final double rating,
    required final int reviewsCount,
    final int star1Count,
    final int star2Count,
    final int star3Count,
    final int star4Count,
    final int star5Count,
    final double? distanceInKm,
    final double? deliveryPriceInThb,
    required final List<OpenTime> openTimes,
    required final List<StoreCategory> storeCategories,
    required final StoreType storeType,
    required final StoreStatus storeStatus,
    final int? behaviorScore,
    final bool? isVerify,
  }) = _$StoreImpl;
  const _Store._() : super._();

  @override
  int get storeId;
  @override
  String get storeName;
  @override
  String? get storeDescription;
  @override
  String get storeAddress;
  @override
  String? get storeImage;
  @override
  String get storeLatitude;
  @override
  String get storeLongitude;
  @override
  double get rating;
  @override
  int get reviewsCount; // Per-star review counts (only for customer-submitted reviews)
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

  /// Distance in km from user's location (when provided in API)
  @override
  double? get distanceInKm;

  /// Delivery price in THB when distance is provided
  @override
  double? get deliveryPriceInThb;
  @override
  List<OpenTime> get openTimes;
  @override
  List<StoreCategory> get storeCategories;
  @override
  StoreType get storeType;
  @override
  StoreStatus get storeStatus;
  @override
  int? get behaviorScore;
  @override
  bool? get isVerify;

  /// Create a copy of Store
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$StoreImplCopyWith<_$StoreImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
