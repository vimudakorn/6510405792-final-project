// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'overall_notification_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$OverallNotificationResponse {
  List<NotificationCountResponse> get counts =>
      throw _privateConstructorUsedError;
  int get total => throw _privateConstructorUsedError;

  /// Create a copy of OverallNotificationResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $OverallNotificationResponseCopyWith<OverallNotificationResponse>
  get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $OverallNotificationResponseCopyWith<$Res> {
  factory $OverallNotificationResponseCopyWith(
    OverallNotificationResponse value,
    $Res Function(OverallNotificationResponse) then,
  ) =
      _$OverallNotificationResponseCopyWithImpl<
        $Res,
        OverallNotificationResponse
      >;
  @useResult
  $Res call({List<NotificationCountResponse> counts, int total});
}

/// @nodoc
class _$OverallNotificationResponseCopyWithImpl<
  $Res,
  $Val extends OverallNotificationResponse
>
    implements $OverallNotificationResponseCopyWith<$Res> {
  _$OverallNotificationResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of OverallNotificationResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? counts = null, Object? total = null}) {
    return _then(
      _value.copyWith(
            counts: null == counts
                ? _value.counts
                : counts // ignore: cast_nullable_to_non_nullable
                      as List<NotificationCountResponse>,
            total: null == total
                ? _value.total
                : total // ignore: cast_nullable_to_non_nullable
                      as int,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$OverallNotificationResponseImplCopyWith<$Res>
    implements $OverallNotificationResponseCopyWith<$Res> {
  factory _$$OverallNotificationResponseImplCopyWith(
    _$OverallNotificationResponseImpl value,
    $Res Function(_$OverallNotificationResponseImpl) then,
  ) = __$$OverallNotificationResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({List<NotificationCountResponse> counts, int total});
}

/// @nodoc
class __$$OverallNotificationResponseImplCopyWithImpl<$Res>
    extends
        _$OverallNotificationResponseCopyWithImpl<
          $Res,
          _$OverallNotificationResponseImpl
        >
    implements _$$OverallNotificationResponseImplCopyWith<$Res> {
  __$$OverallNotificationResponseImplCopyWithImpl(
    _$OverallNotificationResponseImpl _value,
    $Res Function(_$OverallNotificationResponseImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of OverallNotificationResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? counts = null, Object? total = null}) {
    return _then(
      _$OverallNotificationResponseImpl(
        counts: null == counts
            ? _value._counts
            : counts // ignore: cast_nullable_to_non_nullable
                  as List<NotificationCountResponse>,
        total: null == total
            ? _value.total
            : total // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }
}

/// @nodoc

class _$OverallNotificationResponseImpl extends _OverallNotificationResponse {
  const _$OverallNotificationResponseImpl({
    required final List<NotificationCountResponse> counts,
    required this.total,
  }) : _counts = counts,
       super._();

  final List<NotificationCountResponse> _counts;
  @override
  List<NotificationCountResponse> get counts {
    if (_counts is EqualUnmodifiableListView) return _counts;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_counts);
  }

  @override
  final int total;

  @override
  String toString() {
    return 'OverallNotificationResponse(counts: $counts, total: $total)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$OverallNotificationResponseImpl &&
            const DeepCollectionEquality().equals(other._counts, _counts) &&
            (identical(other.total, total) || other.total == total));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    const DeepCollectionEquality().hash(_counts),
    total,
  );

  /// Create a copy of OverallNotificationResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$OverallNotificationResponseImplCopyWith<_$OverallNotificationResponseImpl>
  get copyWith =>
      __$$OverallNotificationResponseImplCopyWithImpl<
        _$OverallNotificationResponseImpl
      >(this, _$identity);
}

abstract class _OverallNotificationResponse
    extends OverallNotificationResponse {
  const factory _OverallNotificationResponse({
    required final List<NotificationCountResponse> counts,
    required final int total,
  }) = _$OverallNotificationResponseImpl;
  const _OverallNotificationResponse._() : super._();

  @override
  List<NotificationCountResponse> get counts;
  @override
  int get total;

  /// Create a copy of OverallNotificationResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$OverallNotificationResponseImplCopyWith<_$OverallNotificationResponseImpl>
  get copyWith => throw _privateConstructorUsedError;
}
