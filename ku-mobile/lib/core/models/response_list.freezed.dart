// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'response_list.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$ResponseList<T> {
  ResponseHeader get header => throw _privateConstructorUsedError;
  List<T>? get data => throw _privateConstructorUsedError;

  /// Create a copy of ResponseList
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ResponseListCopyWith<T, ResponseList<T>> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ResponseListCopyWith<T, $Res> {
  factory $ResponseListCopyWith(
    ResponseList<T> value,
    $Res Function(ResponseList<T>) then,
  ) = _$ResponseListCopyWithImpl<T, $Res, ResponseList<T>>;
  @useResult
  $Res call({ResponseHeader header, List<T>? data});

  $ResponseHeaderCopyWith<$Res> get header;
}

/// @nodoc
class _$ResponseListCopyWithImpl<T, $Res, $Val extends ResponseList<T>>
    implements $ResponseListCopyWith<T, $Res> {
  _$ResponseListCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ResponseList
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
                      as List<T>?,
          )
          as $Val,
    );
  }

  /// Create a copy of ResponseList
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
abstract class _$$ResponseListImplCopyWith<T, $Res>
    implements $ResponseListCopyWith<T, $Res> {
  factory _$$ResponseListImplCopyWith(
    _$ResponseListImpl<T> value,
    $Res Function(_$ResponseListImpl<T>) then,
  ) = __$$ResponseListImplCopyWithImpl<T, $Res>;
  @override
  @useResult
  $Res call({ResponseHeader header, List<T>? data});

  @override
  $ResponseHeaderCopyWith<$Res> get header;
}

/// @nodoc
class __$$ResponseListImplCopyWithImpl<T, $Res>
    extends _$ResponseListCopyWithImpl<T, $Res, _$ResponseListImpl<T>>
    implements _$$ResponseListImplCopyWith<T, $Res> {
  __$$ResponseListImplCopyWithImpl(
    _$ResponseListImpl<T> _value,
    $Res Function(_$ResponseListImpl<T>) _then,
  ) : super(_value, _then);

  /// Create a copy of ResponseList
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? header = null, Object? data = freezed}) {
    return _then(
      _$ResponseListImpl<T>(
        header: null == header
            ? _value.header
            : header // ignore: cast_nullable_to_non_nullable
                  as ResponseHeader,
        data: freezed == data
            ? _value._data
            : data // ignore: cast_nullable_to_non_nullable
                  as List<T>?,
      ),
    );
  }
}

/// @nodoc

class _$ResponseListImpl<T> extends _ResponseList<T> {
  const _$ResponseListImpl({required this.header, final List<T>? data})
    : _data = data,
      super._();

  @override
  final ResponseHeader header;
  final List<T>? _data;
  @override
  List<T>? get data {
    final value = _data;
    if (value == null) return null;
    if (_data is EqualUnmodifiableListView) return _data;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  String toString() {
    return 'ResponseList<$T>(header: $header, data: $data)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ResponseListImpl<T> &&
            (identical(other.header, header) || other.header == header) &&
            const DeepCollectionEquality().equals(other._data, _data));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    header,
    const DeepCollectionEquality().hash(_data),
  );

  /// Create a copy of ResponseList
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ResponseListImplCopyWith<T, _$ResponseListImpl<T>> get copyWith =>
      __$$ResponseListImplCopyWithImpl<T, _$ResponseListImpl<T>>(
        this,
        _$identity,
      );
}

abstract class _ResponseList<T> extends ResponseList<T> {
  const factory _ResponseList({
    required final ResponseHeader header,
    final List<T>? data,
  }) = _$ResponseListImpl<T>;
  const _ResponseList._() : super._();

  @override
  ResponseHeader get header;
  @override
  List<T>? get data;

  /// Create a copy of ResponseList
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ResponseListImplCopyWith<T, _$ResponseListImpl<T>> get copyWith =>
      throw _privateConstructorUsedError;
}
