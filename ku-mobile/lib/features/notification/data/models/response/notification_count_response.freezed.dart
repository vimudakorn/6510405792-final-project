// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notification_count_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$NotificationCountResponse {
  String get role => throw _privateConstructorUsedError;
  int get count => throw _privateConstructorUsedError;

  /// Create a copy of NotificationCountResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $NotificationCountResponseCopyWith<NotificationCountResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $NotificationCountResponseCopyWith<$Res> {
  factory $NotificationCountResponseCopyWith(
    NotificationCountResponse value,
    $Res Function(NotificationCountResponse) then,
  ) = _$NotificationCountResponseCopyWithImpl<$Res, NotificationCountResponse>;
  @useResult
  $Res call({String role, int count});
}

/// @nodoc
class _$NotificationCountResponseCopyWithImpl<
  $Res,
  $Val extends NotificationCountResponse
>
    implements $NotificationCountResponseCopyWith<$Res> {
  _$NotificationCountResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of NotificationCountResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? role = null, Object? count = null}) {
    return _then(
      _value.copyWith(
            role: null == role
                ? _value.role
                : role // ignore: cast_nullable_to_non_nullable
                      as String,
            count: null == count
                ? _value.count
                : count // ignore: cast_nullable_to_non_nullable
                      as int,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$NotificationCountResponseImplCopyWith<$Res>
    implements $NotificationCountResponseCopyWith<$Res> {
  factory _$$NotificationCountResponseImplCopyWith(
    _$NotificationCountResponseImpl value,
    $Res Function(_$NotificationCountResponseImpl) then,
  ) = __$$NotificationCountResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String role, int count});
}

/// @nodoc
class __$$NotificationCountResponseImplCopyWithImpl<$Res>
    extends
        _$NotificationCountResponseCopyWithImpl<
          $Res,
          _$NotificationCountResponseImpl
        >
    implements _$$NotificationCountResponseImplCopyWith<$Res> {
  __$$NotificationCountResponseImplCopyWithImpl(
    _$NotificationCountResponseImpl _value,
    $Res Function(_$NotificationCountResponseImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of NotificationCountResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? role = null, Object? count = null}) {
    return _then(
      _$NotificationCountResponseImpl(
        role: null == role
            ? _value.role
            : role // ignore: cast_nullable_to_non_nullable
                  as String,
        count: null == count
            ? _value.count
            : count // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }
}

/// @nodoc

class _$NotificationCountResponseImpl extends _NotificationCountResponse {
  const _$NotificationCountResponseImpl({
    required this.role,
    required this.count,
  }) : super._();

  @override
  final String role;
  @override
  final int count;

  @override
  String toString() {
    return 'NotificationCountResponse(role: $role, count: $count)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NotificationCountResponseImpl &&
            (identical(other.role, role) || other.role == role) &&
            (identical(other.count, count) || other.count == count));
  }

  @override
  int get hashCode => Object.hash(runtimeType, role, count);

  /// Create a copy of NotificationCountResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$NotificationCountResponseImplCopyWith<_$NotificationCountResponseImpl>
  get copyWith =>
      __$$NotificationCountResponseImplCopyWithImpl<
        _$NotificationCountResponseImpl
      >(this, _$identity);
}

abstract class _NotificationCountResponse extends NotificationCountResponse {
  const factory _NotificationCountResponse({
    required final String role,
    required final int count,
  }) = _$NotificationCountResponseImpl;
  const _NotificationCountResponse._() : super._();

  @override
  String get role;
  @override
  int get count;

  /// Create a copy of NotificationCountResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$NotificationCountResponseImplCopyWith<_$NotificationCountResponseImpl>
  get copyWith => throw _privateConstructorUsedError;
}
