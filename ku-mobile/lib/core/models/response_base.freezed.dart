// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'response_base.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$ResponseBase {
  ResponseHeader get header => throw _privateConstructorUsedError;

  /// Create a copy of ResponseBase
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ResponseBaseCopyWith<ResponseBase> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ResponseBaseCopyWith<$Res> {
  factory $ResponseBaseCopyWith(
    ResponseBase value,
    $Res Function(ResponseBase) then,
  ) = _$ResponseBaseCopyWithImpl<$Res, ResponseBase>;
  @useResult
  $Res call({ResponseHeader header});

  $ResponseHeaderCopyWith<$Res> get header;
}

/// @nodoc
class _$ResponseBaseCopyWithImpl<$Res, $Val extends ResponseBase>
    implements $ResponseBaseCopyWith<$Res> {
  _$ResponseBaseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ResponseBase
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? header = null}) {
    return _then(
      _value.copyWith(
            header: null == header
                ? _value.header
                : header // ignore: cast_nullable_to_non_nullable
                      as ResponseHeader,
          )
          as $Val,
    );
  }

  /// Create a copy of ResponseBase
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ResponseHeaderCopyWith<$Res> get header {
    return $ResponseHeaderCopyWith<$Res>(_value.header, (value) {
      return _then(_value.copyWith(header: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$ResponseBaseImplCopyWith<$Res>
    implements $ResponseBaseCopyWith<$Res> {
  factory _$$ResponseBaseImplCopyWith(
    _$ResponseBaseImpl value,
    $Res Function(_$ResponseBaseImpl) then,
  ) = __$$ResponseBaseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({ResponseHeader header});

  @override
  $ResponseHeaderCopyWith<$Res> get header;
}

/// @nodoc
class __$$ResponseBaseImplCopyWithImpl<$Res>
    extends _$ResponseBaseCopyWithImpl<$Res, _$ResponseBaseImpl>
    implements _$$ResponseBaseImplCopyWith<$Res> {
  __$$ResponseBaseImplCopyWithImpl(
    _$ResponseBaseImpl _value,
    $Res Function(_$ResponseBaseImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ResponseBase
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? header = null}) {
    return _then(
      _$ResponseBaseImpl(
        header: null == header
            ? _value.header
            : header // ignore: cast_nullable_to_non_nullable
                  as ResponseHeader,
      ),
    );
  }
}

/// @nodoc

class _$ResponseBaseImpl extends _ResponseBase {
  const _$ResponseBaseImpl({required this.header}) : super._();

  @override
  final ResponseHeader header;

  @override
  String toString() {
    return 'ResponseBase(header: $header)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ResponseBaseImpl &&
            (identical(other.header, header) || other.header == header));
  }

  @override
  int get hashCode => Object.hash(runtimeType, header);

  /// Create a copy of ResponseBase
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ResponseBaseImplCopyWith<_$ResponseBaseImpl> get copyWith =>
      __$$ResponseBaseImplCopyWithImpl<_$ResponseBaseImpl>(this, _$identity);
}

abstract class _ResponseBase extends ResponseBase {
  const factory _ResponseBase({required final ResponseHeader header}) =
      _$ResponseBaseImpl;
  const _ResponseBase._() : super._();

  @override
  ResponseHeader get header;

  /// Create a copy of ResponseBase
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ResponseBaseImplCopyWith<_$ResponseBaseImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
