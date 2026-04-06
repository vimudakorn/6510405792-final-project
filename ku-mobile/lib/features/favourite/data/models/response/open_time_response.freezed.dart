// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'open_time_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$OpenTimeResponse {
  int get dayOfWeek => throw _privateConstructorUsedError;
  DateTime? get openTime => throw _privateConstructorUsedError;
  DateTime? get closeTime => throw _privateConstructorUsedError;

  /// Create a copy of OpenTimeResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $OpenTimeResponseCopyWith<OpenTimeResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $OpenTimeResponseCopyWith<$Res> {
  factory $OpenTimeResponseCopyWith(
    OpenTimeResponse value,
    $Res Function(OpenTimeResponse) then,
  ) = _$OpenTimeResponseCopyWithImpl<$Res, OpenTimeResponse>;
  @useResult
  $Res call({int dayOfWeek, DateTime? openTime, DateTime? closeTime});
}

/// @nodoc
class _$OpenTimeResponseCopyWithImpl<$Res, $Val extends OpenTimeResponse>
    implements $OpenTimeResponseCopyWith<$Res> {
  _$OpenTimeResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of OpenTimeResponse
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
                      as DateTime?,
            closeTime: freezed == closeTime
                ? _value.closeTime
                : closeTime // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$OpenTimeResponseImplCopyWith<$Res>
    implements $OpenTimeResponseCopyWith<$Res> {
  factory _$$OpenTimeResponseImplCopyWith(
    _$OpenTimeResponseImpl value,
    $Res Function(_$OpenTimeResponseImpl) then,
  ) = __$$OpenTimeResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({int dayOfWeek, DateTime? openTime, DateTime? closeTime});
}

/// @nodoc
class __$$OpenTimeResponseImplCopyWithImpl<$Res>
    extends _$OpenTimeResponseCopyWithImpl<$Res, _$OpenTimeResponseImpl>
    implements _$$OpenTimeResponseImplCopyWith<$Res> {
  __$$OpenTimeResponseImplCopyWithImpl(
    _$OpenTimeResponseImpl _value,
    $Res Function(_$OpenTimeResponseImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of OpenTimeResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? dayOfWeek = null,
    Object? openTime = freezed,
    Object? closeTime = freezed,
  }) {
    return _then(
      _$OpenTimeResponseImpl(
        dayOfWeek: null == dayOfWeek
            ? _value.dayOfWeek
            : dayOfWeek // ignore: cast_nullable_to_non_nullable
                  as int,
        openTime: freezed == openTime
            ? _value.openTime
            : openTime // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        closeTime: freezed == closeTime
            ? _value.closeTime
            : closeTime // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
      ),
    );
  }
}

/// @nodoc

class _$OpenTimeResponseImpl extends _OpenTimeResponse {
  const _$OpenTimeResponseImpl({
    required this.dayOfWeek,
    this.openTime,
    this.closeTime,
  }) : super._();

  @override
  final int dayOfWeek;
  @override
  final DateTime? openTime;
  @override
  final DateTime? closeTime;

  @override
  String toString() {
    return 'OpenTimeResponse(dayOfWeek: $dayOfWeek, openTime: $openTime, closeTime: $closeTime)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$OpenTimeResponseImpl &&
            (identical(other.dayOfWeek, dayOfWeek) ||
                other.dayOfWeek == dayOfWeek) &&
            (identical(other.openTime, openTime) ||
                other.openTime == openTime) &&
            (identical(other.closeTime, closeTime) ||
                other.closeTime == closeTime));
  }

  @override
  int get hashCode => Object.hash(runtimeType, dayOfWeek, openTime, closeTime);

  /// Create a copy of OpenTimeResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$OpenTimeResponseImplCopyWith<_$OpenTimeResponseImpl> get copyWith =>
      __$$OpenTimeResponseImplCopyWithImpl<_$OpenTimeResponseImpl>(
        this,
        _$identity,
      );
}

abstract class _OpenTimeResponse extends OpenTimeResponse {
  const factory _OpenTimeResponse({
    required final int dayOfWeek,
    final DateTime? openTime,
    final DateTime? closeTime,
  }) = _$OpenTimeResponseImpl;
  const _OpenTimeResponse._() : super._();

  @override
  int get dayOfWeek;
  @override
  DateTime? get openTime;
  @override
  DateTime? get closeTime;

  /// Create a copy of OpenTimeResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$OpenTimeResponseImplCopyWith<_$OpenTimeResponseImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
