// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'store_categories_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$StoreCategoriesResponse {
  int get storeCategoryId => throw _privateConstructorUsedError;
  String get storeCategoryName => throw _privateConstructorUsedError;
  String? get storeCategoryDesc => throw _privateConstructorUsedError;

  /// Create a copy of StoreCategoriesResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $StoreCategoriesResponseCopyWith<StoreCategoriesResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $StoreCategoriesResponseCopyWith<$Res> {
  factory $StoreCategoriesResponseCopyWith(
    StoreCategoriesResponse value,
    $Res Function(StoreCategoriesResponse) then,
  ) = _$StoreCategoriesResponseCopyWithImpl<$Res, StoreCategoriesResponse>;
  @useResult
  $Res call({
    int storeCategoryId,
    String storeCategoryName,
    String? storeCategoryDesc,
  });
}

/// @nodoc
class _$StoreCategoriesResponseCopyWithImpl<
  $Res,
  $Val extends StoreCategoriesResponse
>
    implements $StoreCategoriesResponseCopyWith<$Res> {
  _$StoreCategoriesResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of StoreCategoriesResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? storeCategoryId = null,
    Object? storeCategoryName = null,
    Object? storeCategoryDesc = freezed,
  }) {
    return _then(
      _value.copyWith(
            storeCategoryId: null == storeCategoryId
                ? _value.storeCategoryId
                : storeCategoryId // ignore: cast_nullable_to_non_nullable
                      as int,
            storeCategoryName: null == storeCategoryName
                ? _value.storeCategoryName
                : storeCategoryName // ignore: cast_nullable_to_non_nullable
                      as String,
            storeCategoryDesc: freezed == storeCategoryDesc
                ? _value.storeCategoryDesc
                : storeCategoryDesc // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$StoreCategoriesResponseImplCopyWith<$Res>
    implements $StoreCategoriesResponseCopyWith<$Res> {
  factory _$$StoreCategoriesResponseImplCopyWith(
    _$StoreCategoriesResponseImpl value,
    $Res Function(_$StoreCategoriesResponseImpl) then,
  ) = __$$StoreCategoriesResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int storeCategoryId,
    String storeCategoryName,
    String? storeCategoryDesc,
  });
}

/// @nodoc
class __$$StoreCategoriesResponseImplCopyWithImpl<$Res>
    extends
        _$StoreCategoriesResponseCopyWithImpl<
          $Res,
          _$StoreCategoriesResponseImpl
        >
    implements _$$StoreCategoriesResponseImplCopyWith<$Res> {
  __$$StoreCategoriesResponseImplCopyWithImpl(
    _$StoreCategoriesResponseImpl _value,
    $Res Function(_$StoreCategoriesResponseImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of StoreCategoriesResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? storeCategoryId = null,
    Object? storeCategoryName = null,
    Object? storeCategoryDesc = freezed,
  }) {
    return _then(
      _$StoreCategoriesResponseImpl(
        storeCategoryId: null == storeCategoryId
            ? _value.storeCategoryId
            : storeCategoryId // ignore: cast_nullable_to_non_nullable
                  as int,
        storeCategoryName: null == storeCategoryName
            ? _value.storeCategoryName
            : storeCategoryName // ignore: cast_nullable_to_non_nullable
                  as String,
        storeCategoryDesc: freezed == storeCategoryDesc
            ? _value.storeCategoryDesc
            : storeCategoryDesc // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc

class _$StoreCategoriesResponseImpl extends _StoreCategoriesResponse {
  const _$StoreCategoriesResponseImpl({
    required this.storeCategoryId,
    required this.storeCategoryName,
    this.storeCategoryDesc,
  }) : super._();

  @override
  final int storeCategoryId;
  @override
  final String storeCategoryName;
  @override
  final String? storeCategoryDesc;

  @override
  String toString() {
    return 'StoreCategoriesResponse(storeCategoryId: $storeCategoryId, storeCategoryName: $storeCategoryName, storeCategoryDesc: $storeCategoryDesc)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$StoreCategoriesResponseImpl &&
            (identical(other.storeCategoryId, storeCategoryId) ||
                other.storeCategoryId == storeCategoryId) &&
            (identical(other.storeCategoryName, storeCategoryName) ||
                other.storeCategoryName == storeCategoryName) &&
            (identical(other.storeCategoryDesc, storeCategoryDesc) ||
                other.storeCategoryDesc == storeCategoryDesc));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    storeCategoryId,
    storeCategoryName,
    storeCategoryDesc,
  );

  /// Create a copy of StoreCategoriesResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$StoreCategoriesResponseImplCopyWith<_$StoreCategoriesResponseImpl>
  get copyWith =>
      __$$StoreCategoriesResponseImplCopyWithImpl<
        _$StoreCategoriesResponseImpl
      >(this, _$identity);
}

abstract class _StoreCategoriesResponse extends StoreCategoriesResponse {
  const factory _StoreCategoriesResponse({
    required final int storeCategoryId,
    required final String storeCategoryName,
    final String? storeCategoryDesc,
  }) = _$StoreCategoriesResponseImpl;
  const _StoreCategoriesResponse._() : super._();

  @override
  int get storeCategoryId;
  @override
  String get storeCategoryName;
  @override
  String? get storeCategoryDesc;

  /// Create a copy of StoreCategoriesResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$StoreCategoriesResponseImplCopyWith<_$StoreCategoriesResponseImpl>
  get copyWith => throw _privateConstructorUsedError;
}
