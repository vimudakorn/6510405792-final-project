// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'response_paging.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$ResponsePaging<T> {
  ResponseHeader get header => throw _privateConstructorUsedError;
  List<T>? get data => throw _privateConstructorUsedError;
  PaginationBase? get pagination => throw _privateConstructorUsedError;

  /// Create a copy of ResponsePaging
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ResponsePagingCopyWith<T, ResponsePaging<T>> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ResponsePagingCopyWith<T, $Res> {
  factory $ResponsePagingCopyWith(
    ResponsePaging<T> value,
    $Res Function(ResponsePaging<T>) then,
  ) = _$ResponsePagingCopyWithImpl<T, $Res, ResponsePaging<T>>;
  @useResult
  $Res call({ResponseHeader header, List<T>? data, PaginationBase? pagination});

  $ResponseHeaderCopyWith<$Res> get header;
  $PaginationBaseCopyWith<$Res>? get pagination;
}

/// @nodoc
class _$ResponsePagingCopyWithImpl<T, $Res, $Val extends ResponsePaging<T>>
    implements $ResponsePagingCopyWith<T, $Res> {
  _$ResponsePagingCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ResponsePaging
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? header = null,
    Object? data = freezed,
    Object? pagination = freezed,
  }) {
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
            pagination: freezed == pagination
                ? _value.pagination
                : pagination // ignore: cast_nullable_to_non_nullable
                      as PaginationBase?,
          )
          as $Val,
    );
  }

  /// Create a copy of ResponsePaging
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ResponseHeaderCopyWith<$Res> get header {
    return $ResponseHeaderCopyWith<$Res>(_value.header, (value) {
      return _then(_value.copyWith(header: value) as $Val);
    });
  }

  /// Create a copy of ResponsePaging
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $PaginationBaseCopyWith<$Res>? get pagination {
    if (_value.pagination == null) {
      return null;
    }

    return $PaginationBaseCopyWith<$Res>(_value.pagination!, (value) {
      return _then(_value.copyWith(pagination: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$ResponsePagingImplCopyWith<T, $Res>
    implements $ResponsePagingCopyWith<T, $Res> {
  factory _$$ResponsePagingImplCopyWith(
    _$ResponsePagingImpl<T> value,
    $Res Function(_$ResponsePagingImpl<T>) then,
  ) = __$$ResponsePagingImplCopyWithImpl<T, $Res>;
  @override
  @useResult
  $Res call({ResponseHeader header, List<T>? data, PaginationBase? pagination});

  @override
  $ResponseHeaderCopyWith<$Res> get header;
  @override
  $PaginationBaseCopyWith<$Res>? get pagination;
}

/// @nodoc
class __$$ResponsePagingImplCopyWithImpl<T, $Res>
    extends _$ResponsePagingCopyWithImpl<T, $Res, _$ResponsePagingImpl<T>>
    implements _$$ResponsePagingImplCopyWith<T, $Res> {
  __$$ResponsePagingImplCopyWithImpl(
    _$ResponsePagingImpl<T> _value,
    $Res Function(_$ResponsePagingImpl<T>) _then,
  ) : super(_value, _then);

  /// Create a copy of ResponsePaging
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? header = null,
    Object? data = freezed,
    Object? pagination = freezed,
  }) {
    return _then(
      _$ResponsePagingImpl<T>(
        header: null == header
            ? _value.header
            : header // ignore: cast_nullable_to_non_nullable
                  as ResponseHeader,
        data: freezed == data
            ? _value._data
            : data // ignore: cast_nullable_to_non_nullable
                  as List<T>?,
        pagination: freezed == pagination
            ? _value.pagination
            : pagination // ignore: cast_nullable_to_non_nullable
                  as PaginationBase?,
      ),
    );
  }
}

/// @nodoc

class _$ResponsePagingImpl<T> extends _ResponsePaging<T> {
  const _$ResponsePagingImpl({
    required this.header,
    final List<T>? data,
    this.pagination,
  }) : _data = data,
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
  final PaginationBase? pagination;

  @override
  String toString() {
    return 'ResponsePaging<$T>(header: $header, data: $data, pagination: $pagination)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ResponsePagingImpl<T> &&
            (identical(other.header, header) || other.header == header) &&
            const DeepCollectionEquality().equals(other._data, _data) &&
            (identical(other.pagination, pagination) ||
                other.pagination == pagination));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    header,
    const DeepCollectionEquality().hash(_data),
    pagination,
  );

  /// Create a copy of ResponsePaging
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ResponsePagingImplCopyWith<T, _$ResponsePagingImpl<T>> get copyWith =>
      __$$ResponsePagingImplCopyWithImpl<T, _$ResponsePagingImpl<T>>(
        this,
        _$identity,
      );
}

abstract class _ResponsePaging<T> extends ResponsePaging<T> {
  const factory _ResponsePaging({
    required final ResponseHeader header,
    final List<T>? data,
    final PaginationBase? pagination,
  }) = _$ResponsePagingImpl<T>;
  const _ResponsePaging._() : super._();

  @override
  ResponseHeader get header;
  @override
  List<T>? get data;
  @override
  PaginationBase? get pagination;

  /// Create a copy of ResponsePaging
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ResponsePagingImplCopyWith<T, _$ResponsePagingImpl<T>> get copyWith =>
      throw _privateConstructorUsedError;
}
