// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'response_lov.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$ResponseLov {
  ResponseHeader get header => throw _privateConstructorUsedError;
  List<LovBase>? get data => throw _privateConstructorUsedError;

  /// Create a copy of ResponseLov
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ResponseLovCopyWith<ResponseLov> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ResponseLovCopyWith<$Res> {
  factory $ResponseLovCopyWith(
    ResponseLov value,
    $Res Function(ResponseLov) then,
  ) = _$ResponseLovCopyWithImpl<$Res, ResponseLov>;
  @useResult
  $Res call({ResponseHeader header, List<LovBase>? data});

  $ResponseHeaderCopyWith<$Res> get header;
}

/// @nodoc
class _$ResponseLovCopyWithImpl<$Res, $Val extends ResponseLov>
    implements $ResponseLovCopyWith<$Res> {
  _$ResponseLovCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ResponseLov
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
                      as List<LovBase>?,
          )
          as $Val,
    );
  }

  /// Create a copy of ResponseLov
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
abstract class _$$ResponseLovImplCopyWith<$Res>
    implements $ResponseLovCopyWith<$Res> {
  factory _$$ResponseLovImplCopyWith(
    _$ResponseLovImpl value,
    $Res Function(_$ResponseLovImpl) then,
  ) = __$$ResponseLovImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({ResponseHeader header, List<LovBase>? data});

  @override
  $ResponseHeaderCopyWith<$Res> get header;
}

/// @nodoc
class __$$ResponseLovImplCopyWithImpl<$Res>
    extends _$ResponseLovCopyWithImpl<$Res, _$ResponseLovImpl>
    implements _$$ResponseLovImplCopyWith<$Res> {
  __$$ResponseLovImplCopyWithImpl(
    _$ResponseLovImpl _value,
    $Res Function(_$ResponseLovImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ResponseLov
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? header = null, Object? data = freezed}) {
    return _then(
      _$ResponseLovImpl(
        header: null == header
            ? _value.header
            : header // ignore: cast_nullable_to_non_nullable
                  as ResponseHeader,
        data: freezed == data
            ? _value._data
            : data // ignore: cast_nullable_to_non_nullable
                  as List<LovBase>?,
      ),
    );
  }
}

/// @nodoc

class _$ResponseLovImpl extends _ResponseLov {
  const _$ResponseLovImpl({required this.header, final List<LovBase>? data})
    : _data = data,
      super._();

  @override
  final ResponseHeader header;
  final List<LovBase>? _data;
  @override
  List<LovBase>? get data {
    final value = _data;
    if (value == null) return null;
    if (_data is EqualUnmodifiableListView) return _data;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  String toString() {
    return 'ResponseLov(header: $header, data: $data)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ResponseLovImpl &&
            (identical(other.header, header) || other.header == header) &&
            const DeepCollectionEquality().equals(other._data, _data));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    header,
    const DeepCollectionEquality().hash(_data),
  );

  /// Create a copy of ResponseLov
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ResponseLovImplCopyWith<_$ResponseLovImpl> get copyWith =>
      __$$ResponseLovImplCopyWithImpl<_$ResponseLovImpl>(this, _$identity);
}

abstract class _ResponseLov extends ResponseLov {
  const factory _ResponseLov({
    required final ResponseHeader header,
    final List<LovBase>? data,
  }) = _$ResponseLovImpl;
  const _ResponseLov._() : super._();

  @override
  ResponseHeader get header;
  @override
  List<LovBase>? get data;

  /// Create a copy of ResponseLov
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ResponseLovImplCopyWith<_$ResponseLovImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
