// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'response_header.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$ResponseHeader {
  int get statusCode => throw _privateConstructorUsedError;
  String? get message => throw _privateConstructorUsedError;
  DateTime get timestamp => throw _privateConstructorUsedError;

  /// Create a copy of ResponseHeader
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ResponseHeaderCopyWith<ResponseHeader> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ResponseHeaderCopyWith<$Res> {
  factory $ResponseHeaderCopyWith(
    ResponseHeader value,
    $Res Function(ResponseHeader) then,
  ) = _$ResponseHeaderCopyWithImpl<$Res, ResponseHeader>;
  @useResult
  $Res call({int statusCode, String? message, DateTime timestamp});
}

/// @nodoc
class _$ResponseHeaderCopyWithImpl<$Res, $Val extends ResponseHeader>
    implements $ResponseHeaderCopyWith<$Res> {
  _$ResponseHeaderCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ResponseHeader
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? statusCode = null,
    Object? message = freezed,
    Object? timestamp = null,
  }) {
    return _then(
      _value.copyWith(
            statusCode: null == statusCode
                ? _value.statusCode
                : statusCode // ignore: cast_nullable_to_non_nullable
                      as int,
            message: freezed == message
                ? _value.message
                : message // ignore: cast_nullable_to_non_nullable
                      as String?,
            timestamp: null == timestamp
                ? _value.timestamp
                : timestamp // ignore: cast_nullable_to_non_nullable
                      as DateTime,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ResponseHeaderImplCopyWith<$Res>
    implements $ResponseHeaderCopyWith<$Res> {
  factory _$$ResponseHeaderImplCopyWith(
    _$ResponseHeaderImpl value,
    $Res Function(_$ResponseHeaderImpl) then,
  ) = __$$ResponseHeaderImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({int statusCode, String? message, DateTime timestamp});
}

/// @nodoc
class __$$ResponseHeaderImplCopyWithImpl<$Res>
    extends _$ResponseHeaderCopyWithImpl<$Res, _$ResponseHeaderImpl>
    implements _$$ResponseHeaderImplCopyWith<$Res> {
  __$$ResponseHeaderImplCopyWithImpl(
    _$ResponseHeaderImpl _value,
    $Res Function(_$ResponseHeaderImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ResponseHeader
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? statusCode = null,
    Object? message = freezed,
    Object? timestamp = null,
  }) {
    return _then(
      _$ResponseHeaderImpl(
        statusCode: null == statusCode
            ? _value.statusCode
            : statusCode // ignore: cast_nullable_to_non_nullable
                  as int,
        message: freezed == message
            ? _value.message
            : message // ignore: cast_nullable_to_non_nullable
                  as String?,
        timestamp: null == timestamp
            ? _value.timestamp
            : timestamp // ignore: cast_nullable_to_non_nullable
                  as DateTime,
      ),
    );
  }
}

/// @nodoc

class _$ResponseHeaderImpl extends _ResponseHeader {
  const _$ResponseHeaderImpl({
    required this.statusCode,
    this.message,
    required this.timestamp,
  }) : super._();

  @override
  final int statusCode;
  @override
  final String? message;
  @override
  final DateTime timestamp;

  @override
  String toString() {
    return 'ResponseHeader(statusCode: $statusCode, message: $message, timestamp: $timestamp)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ResponseHeaderImpl &&
            (identical(other.statusCode, statusCode) ||
                other.statusCode == statusCode) &&
            (identical(other.message, message) || other.message == message) &&
            (identical(other.timestamp, timestamp) ||
                other.timestamp == timestamp));
  }

  @override
  int get hashCode => Object.hash(runtimeType, statusCode, message, timestamp);

  /// Create a copy of ResponseHeader
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ResponseHeaderImplCopyWith<_$ResponseHeaderImpl> get copyWith =>
      __$$ResponseHeaderImplCopyWithImpl<_$ResponseHeaderImpl>(
        this,
        _$identity,
      );
}

abstract class _ResponseHeader extends ResponseHeader {
  const factory _ResponseHeader({
    required final int statusCode,
    final String? message,
    required final DateTime timestamp,
  }) = _$ResponseHeaderImpl;
  const _ResponseHeader._() : super._();

  @override
  int get statusCode;
  @override
  String? get message;
  @override
  DateTime get timestamp;

  /// Create a copy of ResponseHeader
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ResponseHeaderImplCopyWith<_$ResponseHeaderImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
