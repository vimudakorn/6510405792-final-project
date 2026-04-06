// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rider_info.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$RiderInfo {
  int get riderId => throw _privateConstructorUsedError;
  String get riderProfileId => throw _privateConstructorUsedError;
  String get riderFullName => throw _privateConstructorUsedError;
  String get riderPhoneNumber => throw _privateConstructorUsedError;
  String? get riderImageUrl => throw _privateConstructorUsedError;
  double? get rating => throw _privateConstructorUsedError;

  /// Create a copy of RiderInfo
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $RiderInfoCopyWith<RiderInfo> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RiderInfoCopyWith<$Res> {
  factory $RiderInfoCopyWith(RiderInfo value, $Res Function(RiderInfo) then) =
      _$RiderInfoCopyWithImpl<$Res, RiderInfo>;
  @useResult
  $Res call({
    int riderId,
    String riderProfileId,
    String riderFullName,
    String riderPhoneNumber,
    String? riderImageUrl,
    double? rating,
  });
}

/// @nodoc
class _$RiderInfoCopyWithImpl<$Res, $Val extends RiderInfo>
    implements $RiderInfoCopyWith<$Res> {
  _$RiderInfoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of RiderInfo
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? riderId = null,
    Object? riderProfileId = null,
    Object? riderFullName = null,
    Object? riderPhoneNumber = null,
    Object? riderImageUrl = freezed,
    Object? rating = freezed,
  }) {
    return _then(
      _value.copyWith(
            riderId: null == riderId
                ? _value.riderId
                : riderId // ignore: cast_nullable_to_non_nullable
                      as int,
            riderProfileId: null == riderProfileId
                ? _value.riderProfileId
                : riderProfileId // ignore: cast_nullable_to_non_nullable
                      as String,
            riderFullName: null == riderFullName
                ? _value.riderFullName
                : riderFullName // ignore: cast_nullable_to_non_nullable
                      as String,
            riderPhoneNumber: null == riderPhoneNumber
                ? _value.riderPhoneNumber
                : riderPhoneNumber // ignore: cast_nullable_to_non_nullable
                      as String,
            riderImageUrl: freezed == riderImageUrl
                ? _value.riderImageUrl
                : riderImageUrl // ignore: cast_nullable_to_non_nullable
                      as String?,
            rating: freezed == rating
                ? _value.rating
                : rating // ignore: cast_nullable_to_non_nullable
                      as double?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$RiderInfoImplCopyWith<$Res>
    implements $RiderInfoCopyWith<$Res> {
  factory _$$RiderInfoImplCopyWith(
    _$RiderInfoImpl value,
    $Res Function(_$RiderInfoImpl) then,
  ) = __$$RiderInfoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int riderId,
    String riderProfileId,
    String riderFullName,
    String riderPhoneNumber,
    String? riderImageUrl,
    double? rating,
  });
}

/// @nodoc
class __$$RiderInfoImplCopyWithImpl<$Res>
    extends _$RiderInfoCopyWithImpl<$Res, _$RiderInfoImpl>
    implements _$$RiderInfoImplCopyWith<$Res> {
  __$$RiderInfoImplCopyWithImpl(
    _$RiderInfoImpl _value,
    $Res Function(_$RiderInfoImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of RiderInfo
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? riderId = null,
    Object? riderProfileId = null,
    Object? riderFullName = null,
    Object? riderPhoneNumber = null,
    Object? riderImageUrl = freezed,
    Object? rating = freezed,
  }) {
    return _then(
      _$RiderInfoImpl(
        riderId: null == riderId
            ? _value.riderId
            : riderId // ignore: cast_nullable_to_non_nullable
                  as int,
        riderProfileId: null == riderProfileId
            ? _value.riderProfileId
            : riderProfileId // ignore: cast_nullable_to_non_nullable
                  as String,
        riderFullName: null == riderFullName
            ? _value.riderFullName
            : riderFullName // ignore: cast_nullable_to_non_nullable
                  as String,
        riderPhoneNumber: null == riderPhoneNumber
            ? _value.riderPhoneNumber
            : riderPhoneNumber // ignore: cast_nullable_to_non_nullable
                  as String,
        riderImageUrl: freezed == riderImageUrl
            ? _value.riderImageUrl
            : riderImageUrl // ignore: cast_nullable_to_non_nullable
                  as String?,
        rating: freezed == rating
            ? _value.rating
            : rating // ignore: cast_nullable_to_non_nullable
                  as double?,
      ),
    );
  }
}

/// @nodoc

class _$RiderInfoImpl implements _RiderInfo {
  const _$RiderInfoImpl({
    required this.riderId,
    required this.riderProfileId,
    required this.riderFullName,
    required this.riderPhoneNumber,
    this.riderImageUrl,
    this.rating,
  });

  @override
  final int riderId;
  @override
  final String riderProfileId;
  @override
  final String riderFullName;
  @override
  final String riderPhoneNumber;
  @override
  final String? riderImageUrl;
  @override
  final double? rating;

  @override
  String toString() {
    return 'RiderInfo(riderId: $riderId, riderProfileId: $riderProfileId, riderFullName: $riderFullName, riderPhoneNumber: $riderPhoneNumber, riderImageUrl: $riderImageUrl, rating: $rating)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RiderInfoImpl &&
            (identical(other.riderId, riderId) || other.riderId == riderId) &&
            (identical(other.riderProfileId, riderProfileId) ||
                other.riderProfileId == riderProfileId) &&
            (identical(other.riderFullName, riderFullName) ||
                other.riderFullName == riderFullName) &&
            (identical(other.riderPhoneNumber, riderPhoneNumber) ||
                other.riderPhoneNumber == riderPhoneNumber) &&
            (identical(other.riderImageUrl, riderImageUrl) ||
                other.riderImageUrl == riderImageUrl) &&
            (identical(other.rating, rating) || other.rating == rating));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    riderId,
    riderProfileId,
    riderFullName,
    riderPhoneNumber,
    riderImageUrl,
    rating,
  );

  /// Create a copy of RiderInfo
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$RiderInfoImplCopyWith<_$RiderInfoImpl> get copyWith =>
      __$$RiderInfoImplCopyWithImpl<_$RiderInfoImpl>(this, _$identity);
}

abstract class _RiderInfo implements RiderInfo {
  const factory _RiderInfo({
    required final int riderId,
    required final String riderProfileId,
    required final String riderFullName,
    required final String riderPhoneNumber,
    final String? riderImageUrl,
    final double? rating,
  }) = _$RiderInfoImpl;

  @override
  int get riderId;
  @override
  String get riderProfileId;
  @override
  String get riderFullName;
  @override
  String get riderPhoneNumber;
  @override
  String? get riderImageUrl;
  @override
  double? get rating;

  /// Create a copy of RiderInfo
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$RiderInfoImplCopyWith<_$RiderInfoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
