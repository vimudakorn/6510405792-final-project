// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'order_status_update_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$OrderStatusUpdateRequest {
  int get orderId => throw _privateConstructorUsedError;
  OrderStatus get status => throw _privateConstructorUsedError;

  /// Sent as `behavior_event_code` when cancelling with a predefined reason.
  String? get behaviorEventCode => throw _privateConstructorUsedError;

  /// Free-text reason; used with [cancelType] when "อื่นๆ" (no behavior code).
  String? get comment => throw _privateConstructorUsedError;

  /// Sent as JSON `type`: `store` | `rider` when cancelling without behavior code.
  String? get cancelType => throw _privateConstructorUsedError;

  /// Create a copy of OrderStatusUpdateRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $OrderStatusUpdateRequestCopyWith<OrderStatusUpdateRequest> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $OrderStatusUpdateRequestCopyWith<$Res> {
  factory $OrderStatusUpdateRequestCopyWith(
    OrderStatusUpdateRequest value,
    $Res Function(OrderStatusUpdateRequest) then,
  ) = _$OrderStatusUpdateRequestCopyWithImpl<$Res, OrderStatusUpdateRequest>;
  @useResult
  $Res call({
    int orderId,
    OrderStatus status,
    String? behaviorEventCode,
    String? comment,
    String? cancelType,
  });
}

/// @nodoc
class _$OrderStatusUpdateRequestCopyWithImpl<
  $Res,
  $Val extends OrderStatusUpdateRequest
>
    implements $OrderStatusUpdateRequestCopyWith<$Res> {
  _$OrderStatusUpdateRequestCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of OrderStatusUpdateRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? orderId = null,
    Object? status = null,
    Object? behaviorEventCode = freezed,
    Object? comment = freezed,
    Object? cancelType = freezed,
  }) {
    return _then(
      _value.copyWith(
            orderId: null == orderId
                ? _value.orderId
                : orderId // ignore: cast_nullable_to_non_nullable
                      as int,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as OrderStatus,
            behaviorEventCode: freezed == behaviorEventCode
                ? _value.behaviorEventCode
                : behaviorEventCode // ignore: cast_nullable_to_non_nullable
                      as String?,
            comment: freezed == comment
                ? _value.comment
                : comment // ignore: cast_nullable_to_non_nullable
                      as String?,
            cancelType: freezed == cancelType
                ? _value.cancelType
                : cancelType // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$OrderStatusUpdateRequestImplCopyWith<$Res>
    implements $OrderStatusUpdateRequestCopyWith<$Res> {
  factory _$$OrderStatusUpdateRequestImplCopyWith(
    _$OrderStatusUpdateRequestImpl value,
    $Res Function(_$OrderStatusUpdateRequestImpl) then,
  ) = __$$OrderStatusUpdateRequestImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int orderId,
    OrderStatus status,
    String? behaviorEventCode,
    String? comment,
    String? cancelType,
  });
}

/// @nodoc
class __$$OrderStatusUpdateRequestImplCopyWithImpl<$Res>
    extends
        _$OrderStatusUpdateRequestCopyWithImpl<
          $Res,
          _$OrderStatusUpdateRequestImpl
        >
    implements _$$OrderStatusUpdateRequestImplCopyWith<$Res> {
  __$$OrderStatusUpdateRequestImplCopyWithImpl(
    _$OrderStatusUpdateRequestImpl _value,
    $Res Function(_$OrderStatusUpdateRequestImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of OrderStatusUpdateRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? orderId = null,
    Object? status = null,
    Object? behaviorEventCode = freezed,
    Object? comment = freezed,
    Object? cancelType = freezed,
  }) {
    return _then(
      _$OrderStatusUpdateRequestImpl(
        orderId: null == orderId
            ? _value.orderId
            : orderId // ignore: cast_nullable_to_non_nullable
                  as int,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as OrderStatus,
        behaviorEventCode: freezed == behaviorEventCode
            ? _value.behaviorEventCode
            : behaviorEventCode // ignore: cast_nullable_to_non_nullable
                  as String?,
        comment: freezed == comment
            ? _value.comment
            : comment // ignore: cast_nullable_to_non_nullable
                  as String?,
        cancelType: freezed == cancelType
            ? _value.cancelType
            : cancelType // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc

class _$OrderStatusUpdateRequestImpl extends _OrderStatusUpdateRequest {
  const _$OrderStatusUpdateRequestImpl({
    required this.orderId,
    required this.status,
    this.behaviorEventCode,
    this.comment,
    this.cancelType,
  }) : super._();

  @override
  final int orderId;
  @override
  final OrderStatus status;

  /// Sent as `behavior_event_code` when cancelling with a predefined reason.
  @override
  final String? behaviorEventCode;

  /// Free-text reason; used with [cancelType] when "อื่นๆ" (no behavior code).
  @override
  final String? comment;

  /// Sent as JSON `type`: `store` | `rider` when cancelling without behavior code.
  @override
  final String? cancelType;

  @override
  String toString() {
    return 'OrderStatusUpdateRequest(orderId: $orderId, status: $status, behaviorEventCode: $behaviorEventCode, comment: $comment, cancelType: $cancelType)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$OrderStatusUpdateRequestImpl &&
            (identical(other.orderId, orderId) || other.orderId == orderId) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.behaviorEventCode, behaviorEventCode) ||
                other.behaviorEventCode == behaviorEventCode) &&
            (identical(other.comment, comment) || other.comment == comment) &&
            (identical(other.cancelType, cancelType) ||
                other.cancelType == cancelType));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    orderId,
    status,
    behaviorEventCode,
    comment,
    cancelType,
  );

  /// Create a copy of OrderStatusUpdateRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$OrderStatusUpdateRequestImplCopyWith<_$OrderStatusUpdateRequestImpl>
  get copyWith =>
      __$$OrderStatusUpdateRequestImplCopyWithImpl<
        _$OrderStatusUpdateRequestImpl
      >(this, _$identity);
}

abstract class _OrderStatusUpdateRequest extends OrderStatusUpdateRequest {
  const factory _OrderStatusUpdateRequest({
    required final int orderId,
    required final OrderStatus status,
    final String? behaviorEventCode,
    final String? comment,
    final String? cancelType,
  }) = _$OrderStatusUpdateRequestImpl;
  const _OrderStatusUpdateRequest._() : super._();

  @override
  int get orderId;
  @override
  OrderStatus get status;

  /// Sent as `behavior_event_code` when cancelling with a predefined reason.
  @override
  String? get behaviorEventCode;

  /// Free-text reason; used with [cancelType] when "อื่นๆ" (no behavior code).
  @override
  String? get comment;

  /// Sent as JSON `type`: `store` | `rider` when cancelling without behavior code.
  @override
  String? get cancelType;

  /// Create a copy of OrderStatusUpdateRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$OrderStatusUpdateRequestImplCopyWith<_$OrderStatusUpdateRequestImpl>
  get copyWith => throw _privateConstructorUsedError;
}
