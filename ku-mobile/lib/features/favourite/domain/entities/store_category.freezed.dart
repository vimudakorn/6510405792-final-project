// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'store_category.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$StoreCategory {
  int get storeCategoryId => throw _privateConstructorUsedError;
  String get storeCategoryName => throw _privateConstructorUsedError;
  String? get storeCategoryDescription => throw _privateConstructorUsedError;

  /// Create a copy of StoreCategory
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $StoreCategoryCopyWith<StoreCategory> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $StoreCategoryCopyWith<$Res> {
  factory $StoreCategoryCopyWith(
    StoreCategory value,
    $Res Function(StoreCategory) then,
  ) = _$StoreCategoryCopyWithImpl<$Res, StoreCategory>;
  @useResult
  $Res call({
    int storeCategoryId,
    String storeCategoryName,
    String? storeCategoryDescription,
  });
}

/// @nodoc
class _$StoreCategoryCopyWithImpl<$Res, $Val extends StoreCategory>
    implements $StoreCategoryCopyWith<$Res> {
  _$StoreCategoryCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of StoreCategory
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? storeCategoryId = null,
    Object? storeCategoryName = null,
    Object? storeCategoryDescription = freezed,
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
            storeCategoryDescription: freezed == storeCategoryDescription
                ? _value.storeCategoryDescription
                : storeCategoryDescription // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$StoreCategoryImplCopyWith<$Res>
    implements $StoreCategoryCopyWith<$Res> {
  factory _$$StoreCategoryImplCopyWith(
    _$StoreCategoryImpl value,
    $Res Function(_$StoreCategoryImpl) then,
  ) = __$$StoreCategoryImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int storeCategoryId,
    String storeCategoryName,
    String? storeCategoryDescription,
  });
}

/// @nodoc
class __$$StoreCategoryImplCopyWithImpl<$Res>
    extends _$StoreCategoryCopyWithImpl<$Res, _$StoreCategoryImpl>
    implements _$$StoreCategoryImplCopyWith<$Res> {
  __$$StoreCategoryImplCopyWithImpl(
    _$StoreCategoryImpl _value,
    $Res Function(_$StoreCategoryImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of StoreCategory
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? storeCategoryId = null,
    Object? storeCategoryName = null,
    Object? storeCategoryDescription = freezed,
  }) {
    return _then(
      _$StoreCategoryImpl(
        storeCategoryId: null == storeCategoryId
            ? _value.storeCategoryId
            : storeCategoryId // ignore: cast_nullable_to_non_nullable
                  as int,
        storeCategoryName: null == storeCategoryName
            ? _value.storeCategoryName
            : storeCategoryName // ignore: cast_nullable_to_non_nullable
                  as String,
        storeCategoryDescription: freezed == storeCategoryDescription
            ? _value.storeCategoryDescription
            : storeCategoryDescription // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc

class _$StoreCategoryImpl extends _StoreCategory {
  const _$StoreCategoryImpl({
    required this.storeCategoryId,
    required this.storeCategoryName,
    this.storeCategoryDescription,
  }) : super._();

  @override
  final int storeCategoryId;
  @override
  final String storeCategoryName;
  @override
  final String? storeCategoryDescription;

  @override
  String toString() {
    return 'StoreCategory(storeCategoryId: $storeCategoryId, storeCategoryName: $storeCategoryName, storeCategoryDescription: $storeCategoryDescription)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$StoreCategoryImpl &&
            (identical(other.storeCategoryId, storeCategoryId) ||
                other.storeCategoryId == storeCategoryId) &&
            (identical(other.storeCategoryName, storeCategoryName) ||
                other.storeCategoryName == storeCategoryName) &&
            (identical(
                  other.storeCategoryDescription,
                  storeCategoryDescription,
                ) ||
                other.storeCategoryDescription == storeCategoryDescription));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    storeCategoryId,
    storeCategoryName,
    storeCategoryDescription,
  );

  /// Create a copy of StoreCategory
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$StoreCategoryImplCopyWith<_$StoreCategoryImpl> get copyWith =>
      __$$StoreCategoryImplCopyWithImpl<_$StoreCategoryImpl>(this, _$identity);
}

abstract class _StoreCategory extends StoreCategory {
  const factory _StoreCategory({
    required final int storeCategoryId,
    required final String storeCategoryName,
    final String? storeCategoryDescription,
  }) = _$StoreCategoryImpl;
  const _StoreCategory._() : super._();

  @override
  int get storeCategoryId;
  @override
  String get storeCategoryName;
  @override
  String? get storeCategoryDescription;

  /// Create a copy of StoreCategory
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$StoreCategoryImplCopyWith<_$StoreCategoryImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
