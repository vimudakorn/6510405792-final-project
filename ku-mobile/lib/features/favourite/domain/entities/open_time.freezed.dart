// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'open_time.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$OpenTime {
  int get dayOfWeek => throw _privateConstructorUsedError;
  String? get openTime => throw _privateConstructorUsedError;
  String? get closeTime => throw _privateConstructorUsedError;

  /// Create a copy of OpenTime
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $OpenTimeCopyWith<OpenTime> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $OpenTimeCopyWith<$Res> {
  factory $OpenTimeCopyWith(OpenTime value, $Res Function(OpenTime) then) =
      _$OpenTimeCopyWithImpl<$Res, OpenTime>;
  @useResult
  $Res call({int dayOfWeek, String? openTime, String? closeTime});
}

/// @nodoc
class _$OpenTimeCopyWithImpl<$Res, $Val extends OpenTime>
    implements $OpenTimeCopyWith<$Res> {
  _$OpenTimeCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of OpenTime
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? dayOfWeek = null,
    Object? openTime = freezed,
    Object? closeTime = freezed,
  }) {
    return _then(
      _value.copyWith(
            dayOfWeek: null == dayOfWeek
                ? _value.dayOfWeek
                : dayOfWeek // ignore: cast_nullable_to_non_nullable
                      as int,
            openTime: freezed == openTime
                ? _value.openTime
                : openTime // ignore: cast_nullable_to_non_nullable
                      as String?,
            closeTime: freezed == closeTime
                ? _value.closeTime
                : closeTime // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$OpenTimeImplCopyWith<$Res>
    implements $OpenTimeCopyWith<$Res> {
  factory _$$OpenTimeImplCopyWith(
    _$OpenTimeImpl value,
    $Res Function(_$OpenTimeImpl) then,
  ) = __$$OpenTimeImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({int dayOfWeek, String? openTime, String? closeTime});
}

/// @nodoc
class __$$OpenTimeImplCopyWithImpl<$Res>
    extends _$OpenTimeCopyWithImpl<$Res, _$OpenTimeImpl>
    implements _$$OpenTimeImplCopyWith<$Res> {
  __$$OpenTimeImplCopyWithImpl(
    _$OpenTimeImpl _value,
    $Res Function(_$OpenTimeImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of OpenTime
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? dayOfWeek = null,
    Object? openTime = freezed,
    Object? closeTime = freezed,
  }) {
    return _then(
      _$OpenTimeImpl(
        dayOfWeek: null == dayOfWeek
            ? _value.dayOfWeek
            : dayOfWeek // ignore: cast_nullable_to_non_nullable
                  as int,
        openTime: freezed == openTime
            ? _value.openTime
            : openTime // ignore: cast_nullable_to_non_nullable
                  as String?,
        closeTime: freezed == closeTime
            ? _value.closeTime
            : closeTime // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc

class _$OpenTimeImpl extends _OpenTime {
  const _$OpenTimeImpl({required this.dayOfWeek, this.openTime, this.closeTime})
    : super._();

  @override
  final int dayOfWeek;
  @override
  final String? openTime;
  @override
  final String? closeTime;

  @override
  String toString() {
    return 'OpenTime(dayOfWeek: $dayOfWeek, openTime: $openTime, closeTime: $closeTime)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$OpenTimeImpl &&
            (identical(other.dayOfWeek, dayOfWeek) ||
                other.dayOfWeek == dayOfWeek) &&
            (identical(other.openTime, openTime) ||
                other.openTime == openTime) &&
            (identical(other.closeTime, closeTime) ||
                other.closeTime == closeTime));
  }

  @override
  int get hashCode => Object.hash(runtimeType, dayOfWeek, openTime, closeTime);

  /// Create a copy of OpenTime
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$OpenTimeImplCopyWith<_$OpenTimeImpl> get copyWith =>
      __$$OpenTimeImplCopyWithImpl<_$OpenTimeImpl>(this, _$identity);
}

abstract class _OpenTime extends OpenTime {
  const factory _OpenTime({
    required final int dayOfWeek,
    final String? openTime,
    final String? closeTime,
  }) = _$OpenTimeImpl;
  const _OpenTime._() : super._();

  @override
  int get dayOfWeek;
  @override
  String? get openTime;
  @override
  String? get closeTime;

  /// Create a copy of OpenTime
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$OpenTimeImplCopyWith<_$OpenTimeImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
