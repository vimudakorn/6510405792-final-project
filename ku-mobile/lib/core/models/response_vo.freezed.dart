// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'response_vo.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$ResponseVo<T> {
  ResponseHeader get header => throw _privateConstructorUsedError;
  T? get data => throw _privateConstructorUsedError;

  /// Create a copy of ResponseVo
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ResponseVoCopyWith<T, ResponseVo<T>> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ResponseVoCopyWith<T, $Res> {
  factory $ResponseVoCopyWith(
    ResponseVo<T> value,
    $Res Function(ResponseVo<T>) then,
  ) = _$ResponseVoCopyWithImpl<T, $Res, ResponseVo<T>>;
  @useResult
  $Res call({ResponseHeader header, T? data});

  $ResponseHeaderCopyWith<$Res> get header;
}

/// @nodoc
class _$ResponseVoCopyWithImpl<T, $Res, $Val extends ResponseVo<T>>
    implements $ResponseVoCopyWith<T, $Res> {
  _$ResponseVoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ResponseVo
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? header = null, Object? data = freezed}) {
    return _then(
      _value.copyWith(
            header: null == header
                ? _value.header
                : header // ignore: cast_nullable_to_non_nullable
                      as ResponseHeader,
            data: freezed == data
                ? _value.data
                : data // ignore: cast_nullable_to_non_nullable
                      as T?,
          )
          as $Val,
    );
  }

  /// Create a copy of ResponseVo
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
abstract class _$$ResponseVoImplCopyWith<T, $Res>
    implements $ResponseVoCopyWith<T, $Res> {
  factory _$$ResponseVoImplCopyWith(
    _$ResponseVoImpl<T> value,
    $Res Function(_$ResponseVoImpl<T>) then,
  ) = __$$ResponseVoImplCopyWithImpl<T, $Res>;
  @override
  @useResult
  $Res call({ResponseHeader header, T? data});

  @override
  $ResponseHeaderCopyWith<$Res> get header;
}

/// @nodoc
class __$$ResponseVoImplCopyWithImpl<T, $Res>
    extends _$ResponseVoCopyWithImpl<T, $Res, _$ResponseVoImpl<T>>
    implements _$$ResponseVoImplCopyWith<T, $Res> {
  __$$ResponseVoImplCopyWithImpl(
    _$ResponseVoImpl<T> _value,
    $Res Function(_$ResponseVoImpl<T>) _then,
  ) : super(_value, _then);

  /// Create a copy of ResponseVo
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? header = null, Object? data = freezed}) {
    return _then(
      _$ResponseVoImpl<T>(
        header: null == header
            ? _value.header
            : header // ignore: cast_nullable_to_non_nullable
                  as ResponseHeader,
        data: freezed == data
            ? _value.data
            : data // ignore: cast_nullable_to_non_nullable
                  as T?,
      ),
    );
  }
}

/// @nodoc

class _$ResponseVoImpl<T> extends _ResponseVo<T> {
  const _$ResponseVoImpl({required this.header, this.data}) : super._();

  @override
  final ResponseHeader header;
  @override
  final T? data;

  @override
  String toString() {
    return 'ResponseVo<$T>(header: $header, data: $data)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ResponseVoImpl<T> &&
            (identical(other.header, header) || other.header == header) &&
            const DeepCollectionEquality().equals(other.data, data));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    header,
    const DeepCollectionEquality().hash(data),
  );

  /// Create a copy of ResponseVo
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ResponseVoImplCopyWith<T, _$ResponseVoImpl<T>> get copyWith =>
      __$$ResponseVoImplCopyWithImpl<T, _$ResponseVoImpl<T>>(this, _$identity);
}

abstract class _ResponseVo<T> extends ResponseVo<T> {
  const factory _ResponseVo({
    required final ResponseHeader header,
    final T? data,
  }) = _$ResponseVoImpl<T>;
  const _ResponseVo._() : super._();

  @override
  ResponseHeader get header;
  @override
  T? get data;

  /// Create a copy of ResponseVo
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ResponseVoImplCopyWith<T, _$ResponseVoImpl<T>> get copyWith =>
      throw _privateConstructorUsedError;
}
