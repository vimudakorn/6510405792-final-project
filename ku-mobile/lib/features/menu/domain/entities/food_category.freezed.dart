// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'food_category.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$FoodCategory {
  int get foodCategoryId => throw _privateConstructorUsedError;
  String get foodCategoryName => throw _privateConstructorUsedError;
  String? get foodCategoryDescription => throw _privateConstructorUsedError;

  /// Create a copy of FoodCategory
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $FoodCategoryCopyWith<FoodCategory> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $FoodCategoryCopyWith<$Res> {
  factory $FoodCategoryCopyWith(
    FoodCategory value,
    $Res Function(FoodCategory) then,
  ) = _$FoodCategoryCopyWithImpl<$Res, FoodCategory>;
  @useResult
  $Res call({
    int foodCategoryId,
    String foodCategoryName,
    String? foodCategoryDescription,
  });
}

/// @nodoc
class _$FoodCategoryCopyWithImpl<$Res, $Val extends FoodCategory>
    implements $FoodCategoryCopyWith<$Res> {
  _$FoodCategoryCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of FoodCategory
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? foodCategoryId = null,
    Object? foodCategoryName = null,
    Object? foodCategoryDescription = freezed,
  }) {
    return _then(
      _value.copyWith(
            foodCategoryId: null == foodCategoryId
                ? _value.foodCategoryId
                : foodCategoryId // ignore: cast_nullable_to_non_nullable
                      as int,
            foodCategoryName: null == foodCategoryName
                ? _value.foodCategoryName
                : foodCategoryName // ignore: cast_nullable_to_non_nullable
                      as String,
            foodCategoryDescription: freezed == foodCategoryDescription
                ? _value.foodCategoryDescription
                : foodCategoryDescription // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$FoodCategoryImplCopyWith<$Res>
    implements $FoodCategoryCopyWith<$Res> {
  factory _$$FoodCategoryImplCopyWith(
    _$FoodCategoryImpl value,
    $Res Function(_$FoodCategoryImpl) then,
  ) = __$$FoodCategoryImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int foodCategoryId,
    String foodCategoryName,
    String? foodCategoryDescription,
  });
}

/// @nodoc
class __$$FoodCategoryImplCopyWithImpl<$Res>
    extends _$FoodCategoryCopyWithImpl<$Res, _$FoodCategoryImpl>
    implements _$$FoodCategoryImplCopyWith<$Res> {
  __$$FoodCategoryImplCopyWithImpl(
    _$FoodCategoryImpl _value,
    $Res Function(_$FoodCategoryImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of FoodCategory
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? foodCategoryId = null,
    Object? foodCategoryName = null,
    Object? foodCategoryDescription = freezed,
  }) {
    return _then(
      _$FoodCategoryImpl(
        foodCategoryId: null == foodCategoryId
            ? _value.foodCategoryId
            : foodCategoryId // ignore: cast_nullable_to_non_nullable
                  as int,
        foodCategoryName: null == foodCategoryName
            ? _value.foodCategoryName
            : foodCategoryName // ignore: cast_nullable_to_non_nullable
                  as String,
        foodCategoryDescription: freezed == foodCategoryDescription
            ? _value.foodCategoryDescription
            : foodCategoryDescription // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc

class _$FoodCategoryImpl extends _FoodCategory {
  const _$FoodCategoryImpl({
    required this.foodCategoryId,
    required this.foodCategoryName,
    this.foodCategoryDescription,
  }) : super._();

  @override
  final int foodCategoryId;
  @override
  final String foodCategoryName;
  @override
  final String? foodCategoryDescription;

  @override
  String toString() {
    return 'FoodCategory(foodCategoryId: $foodCategoryId, foodCategoryName: $foodCategoryName, foodCategoryDescription: $foodCategoryDescription)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$FoodCategoryImpl &&
            (identical(other.foodCategoryId, foodCategoryId) ||
                other.foodCategoryId == foodCategoryId) &&
            (identical(other.foodCategoryName, foodCategoryName) ||
                other.foodCategoryName == foodCategoryName) &&
            (identical(
                  other.foodCategoryDescription,
                  foodCategoryDescription,
                ) ||
                other.foodCategoryDescription == foodCategoryDescription));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    foodCategoryId,
    foodCategoryName,
    foodCategoryDescription,
  );

  /// Create a copy of FoodCategory
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$FoodCategoryImplCopyWith<_$FoodCategoryImpl> get copyWith =>
      __$$FoodCategoryImplCopyWithImpl<_$FoodCategoryImpl>(this, _$identity);
}

abstract class _FoodCategory extends FoodCategory {
  const factory _FoodCategory({
    required final int foodCategoryId,
    required final String foodCategoryName,
    final String? foodCategoryDescription,
  }) = _$FoodCategoryImpl;
  const _FoodCategory._() : super._();

  @override
  int get foodCategoryId;
  @override
  String get foodCategoryName;
  @override
  String? get foodCategoryDescription;

  /// Create a copy of FoodCategory
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$FoodCategoryImplCopyWith<_$FoodCategoryImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
