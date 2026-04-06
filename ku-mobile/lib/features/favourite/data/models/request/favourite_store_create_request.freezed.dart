// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'favourite_store_create_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$FavouriteStoreCreateRequest {
  int get storeId => throw _privateConstructorUsedError;

  /// Create a copy of FavouriteStoreCreateRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $FavouriteStoreCreateRequestCopyWith<FavouriteStoreCreateRequest>
  get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $FavouriteStoreCreateRequestCopyWith<$Res> {
  factory $FavouriteStoreCreateRequestCopyWith(
    FavouriteStoreCreateRequest value,
    $Res Function(FavouriteStoreCreateRequest) then,
  ) =
      _$FavouriteStoreCreateRequestCopyWithImpl<
        $Res,
        FavouriteStoreCreateRequest
      >;
  @useResult
  $Res call({int storeId});
}

/// @nodoc
class _$FavouriteStoreCreateRequestCopyWithImpl<
  $Res,
  $Val extends FavouriteStoreCreateRequest
>
    implements $FavouriteStoreCreateRequestCopyWith<$Res> {
  _$FavouriteStoreCreateRequestCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of FavouriteStoreCreateRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? storeId = null}) {
    return _then(
      _value.copyWith(
            storeId: null == storeId
                ? _value.storeId
                : storeId // ignore: cast_nullable_to_non_nullable
                      as int,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$FavouriteStoreCreateRequestImplCopyWith<$Res>
    implements $FavouriteStoreCreateRequestCopyWith<$Res> {
  factory _$$FavouriteStoreCreateRequestImplCopyWith(
    _$FavouriteStoreCreateRequestImpl value,
    $Res Function(_$FavouriteStoreCreateRequestImpl) then,
  ) = __$$FavouriteStoreCreateRequestImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({int storeId});
}

/// @nodoc
class __$$FavouriteStoreCreateRequestImplCopyWithImpl<$Res>
    extends
        _$FavouriteStoreCreateRequestCopyWithImpl<
          $Res,
          _$FavouriteStoreCreateRequestImpl
        >
    implements _$$FavouriteStoreCreateRequestImplCopyWith<$Res> {
  __$$FavouriteStoreCreateRequestImplCopyWithImpl(
    _$FavouriteStoreCreateRequestImpl _value,
    $Res Function(_$FavouriteStoreCreateRequestImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of FavouriteStoreCreateRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? storeId = null}) {
    return _then(
      _$FavouriteStoreCreateRequestImpl(
        storeId: null == storeId
            ? _value.storeId
            : storeId // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }
}

/// @nodoc

class _$FavouriteStoreCreateRequestImpl extends _FavouriteStoreCreateRequest {
  const _$FavouriteStoreCreateRequestImpl({required this.storeId}) : super._();

  @override
  final int storeId;

  @override
  String toString() {
    return 'FavouriteStoreCreateRequest(storeId: $storeId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$FavouriteStoreCreateRequestImpl &&
            (identical(other.storeId, storeId) || other.storeId == storeId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, storeId);

  /// Create a copy of FavouriteStoreCreateRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$FavouriteStoreCreateRequestImplCopyWith<_$FavouriteStoreCreateRequestImpl>
  get copyWith =>
      __$$FavouriteStoreCreateRequestImplCopyWithImpl<
        _$FavouriteStoreCreateRequestImpl
      >(this, _$identity);
}

abstract class _FavouriteStoreCreateRequest
    extends FavouriteStoreCreateRequest {
  const factory _FavouriteStoreCreateRequest({required final int storeId}) =
      _$FavouriteStoreCreateRequestImpl;
  const _FavouriteStoreCreateRequest._() : super._();

  @override
  int get storeId;

  /// Create a copy of FavouriteStoreCreateRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$FavouriteStoreCreateRequestImplCopyWith<_$FavouriteStoreCreateRequestImpl>
  get copyWith => throw _privateConstructorUsedError;
}
