// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'menu.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$Menu {
  int get menuId => throw _privateConstructorUsedError;
  int? get storeId => throw _privateConstructorUsedError;
  String? get menuImagePath => throw _privateConstructorUsedError;
  String get menuTopic => throw _privateConstructorUsedError;
  FoodCategory? get menuFoodCategory => throw _privateConstructorUsedError;
  bool get isSale => throw _privateConstructorUsedError;
  String get menuName => throw _privateConstructorUsedError;
  String? get menuDescription => throw _privateConstructorUsedError;
  double get menuPrice => throw _privateConstructorUsedError;
  double get menuDiscount => throw _privateConstructorUsedError;
  double get menuSalePrice => throw _privateConstructorUsedError;
  int? get menuStock => throw _privateConstructorUsedError;
  DateTime? get menuStartDiscount => throw _privateConstructorUsedError;
  DateTime? get menuEndDiscount => throw _privateConstructorUsedError;
  int get menuTotalOrderedQuantity => throw _privateConstructorUsedError;
  List<Attribute>? get menuAttributes => throw _privateConstructorUsedError;

  /// Create a copy of Menu
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $MenuCopyWith<Menu> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $MenuCopyWith<$Res> {
  factory $MenuCopyWith(Menu value, $Res Function(Menu) then) =
      _$MenuCopyWithImpl<$Res, Menu>;
  @useResult
  $Res call({
    int menuId,
    int? storeId,
    String? menuImagePath,
    String menuTopic,
    FoodCategory? menuFoodCategory,
    bool isSale,
    String menuName,
    String? menuDescription,
    double menuPrice,
    double menuDiscount,
    double menuSalePrice,
    int? menuStock,
    DateTime? menuStartDiscount,
    DateTime? menuEndDiscount,
    int menuTotalOrderedQuantity,
    List<Attribute>? menuAttributes,
  });

  $FoodCategoryCopyWith<$Res>? get menuFoodCategory;
}

/// @nodoc
class _$MenuCopyWithImpl<$Res, $Val extends Menu>
    implements $MenuCopyWith<$Res> {
  _$MenuCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Menu
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? menuId = null,
    Object? storeId = freezed,
    Object? menuImagePath = freezed,
    Object? menuTopic = null,
    Object? menuFoodCategory = freezed,
    Object? isSale = null,
    Object? menuName = null,
    Object? menuDescription = freezed,
    Object? menuPrice = null,
    Object? menuDiscount = null,
    Object? menuSalePrice = null,
    Object? menuStock = freezed,
    Object? menuStartDiscount = freezed,
    Object? menuEndDiscount = freezed,
    Object? menuTotalOrderedQuantity = null,
    Object? menuAttributes = freezed,
  }) {
    return _then(
      _value.copyWith(
            menuId: null == menuId
                ? _value.menuId
                : menuId // ignore: cast_nullable_to_non_nullable
                      as int,
            storeId: freezed == storeId
                ? _value.storeId
                : storeId // ignore: cast_nullable_to_non_nullable
                      as int?,
            menuImagePath: freezed == menuImagePath
                ? _value.menuImagePath
                : menuImagePath // ignore: cast_nullable_to_non_nullable
                      as String?,
            menuTopic: null == menuTopic
                ? _value.menuTopic
                : menuTopic // ignore: cast_nullable_to_non_nullable
                      as String,
            menuFoodCategory: freezed == menuFoodCategory
                ? _value.menuFoodCategory
                : menuFoodCategory // ignore: cast_nullable_to_non_nullable
                      as FoodCategory?,
            isSale: null == isSale
                ? _value.isSale
                : isSale // ignore: cast_nullable_to_non_nullable
                      as bool,
            menuName: null == menuName
                ? _value.menuName
                : menuName // ignore: cast_nullable_to_non_nullable
                      as String,
            menuDescription: freezed == menuDescription
                ? _value.menuDescription
                : menuDescription // ignore: cast_nullable_to_non_nullable
                      as String?,
            menuPrice: null == menuPrice
                ? _value.menuPrice
                : menuPrice // ignore: cast_nullable_to_non_nullable
                      as double,
            menuDiscount: null == menuDiscount
                ? _value.menuDiscount
                : menuDiscount // ignore: cast_nullable_to_non_nullable
                      as double,
            menuSalePrice: null == menuSalePrice
                ? _value.menuSalePrice
                : menuSalePrice // ignore: cast_nullable_to_non_nullable
                      as double,
            menuStock: freezed == menuStock
                ? _value.menuStock
                : menuStock // ignore: cast_nullable_to_non_nullable
                      as int?,
            menuStartDiscount: freezed == menuStartDiscount
                ? _value.menuStartDiscount
                : menuStartDiscount // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            menuEndDiscount: freezed == menuEndDiscount
                ? _value.menuEndDiscount
                : menuEndDiscount // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            menuTotalOrderedQuantity: null == menuTotalOrderedQuantity
                ? _value.menuTotalOrderedQuantity
                : menuTotalOrderedQuantity // ignore: cast_nullable_to_non_nullable
                      as int,
            menuAttributes: freezed == menuAttributes
                ? _value.menuAttributes
                : menuAttributes // ignore: cast_nullable_to_non_nullable
                      as List<Attribute>?,
          )
          as $Val,
    );
  }

  /// Create a copy of Menu
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $FoodCategoryCopyWith<$Res>? get menuFoodCategory {
    if (_value.menuFoodCategory == null) {
      return null;
    }

    return $FoodCategoryCopyWith<$Res>(_value.menuFoodCategory!, (value) {
      return _then(_value.copyWith(menuFoodCategory: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$MenuImplCopyWith<$Res> implements $MenuCopyWith<$Res> {
  factory _$$MenuImplCopyWith(
    _$MenuImpl value,
    $Res Function(_$MenuImpl) then,
  ) = __$$MenuImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int menuId,
    int? storeId,
    String? menuImagePath,
    String menuTopic,
    FoodCategory? menuFoodCategory,
    bool isSale,
    String menuName,
    String? menuDescription,
    double menuPrice,
    double menuDiscount,
    double menuSalePrice,
    int? menuStock,
    DateTime? menuStartDiscount,
    DateTime? menuEndDiscount,
    int menuTotalOrderedQuantity,
    List<Attribute>? menuAttributes,
  });

  @override
  $FoodCategoryCopyWith<$Res>? get menuFoodCategory;
}

/// @nodoc
class __$$MenuImplCopyWithImpl<$Res>
    extends _$MenuCopyWithImpl<$Res, _$MenuImpl>
    implements _$$MenuImplCopyWith<$Res> {
  __$$MenuImplCopyWithImpl(_$MenuImpl _value, $Res Function(_$MenuImpl) _then)
    : super(_value, _then);

  /// Create a copy of Menu
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? menuId = null,
    Object? storeId = freezed,
    Object? menuImagePath = freezed,
    Object? menuTopic = null,
    Object? menuFoodCategory = freezed,
    Object? isSale = null,
    Object? menuName = null,
    Object? menuDescription = freezed,
    Object? menuPrice = null,
    Object? menuDiscount = null,
    Object? menuSalePrice = null,
    Object? menuStock = freezed,
    Object? menuStartDiscount = freezed,
    Object? menuEndDiscount = freezed,
    Object? menuTotalOrderedQuantity = null,
    Object? menuAttributes = freezed,
  }) {
    return _then(
      _$MenuImpl(
        menuId: null == menuId
            ? _value.menuId
            : menuId // ignore: cast_nullable_to_non_nullable
                  as int,
        storeId: freezed == storeId
            ? _value.storeId
            : storeId // ignore: cast_nullable_to_non_nullable
                  as int?,
        menuImagePath: freezed == menuImagePath
            ? _value.menuImagePath
            : menuImagePath // ignore: cast_nullable_to_non_nullable
                  as String?,
        menuTopic: null == menuTopic
            ? _value.menuTopic
            : menuTopic // ignore: cast_nullable_to_non_nullable
                  as String,
        menuFoodCategory: freezed == menuFoodCategory
            ? _value.menuFoodCategory
            : menuFoodCategory // ignore: cast_nullable_to_non_nullable
                  as FoodCategory?,
        isSale: null == isSale
            ? _value.isSale
            : isSale // ignore: cast_nullable_to_non_nullable
                  as bool,
        menuName: null == menuName
            ? _value.menuName
            : menuName // ignore: cast_nullable_to_non_nullable
                  as String,
        menuDescription: freezed == menuDescription
            ? _value.menuDescription
            : menuDescription // ignore: cast_nullable_to_non_nullable
                  as String?,
        menuPrice: null == menuPrice
            ? _value.menuPrice
            : menuPrice // ignore: cast_nullable_to_non_nullable
                  as double,
        menuDiscount: null == menuDiscount
            ? _value.menuDiscount
            : menuDiscount // ignore: cast_nullable_to_non_nullable
                  as double,
        menuSalePrice: null == menuSalePrice
            ? _value.menuSalePrice
            : menuSalePrice // ignore: cast_nullable_to_non_nullable
                  as double,
        menuStock: freezed == menuStock
            ? _value.menuStock
            : menuStock // ignore: cast_nullable_to_non_nullable
                  as int?,
        menuStartDiscount: freezed == menuStartDiscount
            ? _value.menuStartDiscount
            : menuStartDiscount // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        menuEndDiscount: freezed == menuEndDiscount
            ? _value.menuEndDiscount
            : menuEndDiscount // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        menuTotalOrderedQuantity: null == menuTotalOrderedQuantity
            ? _value.menuTotalOrderedQuantity
            : menuTotalOrderedQuantity // ignore: cast_nullable_to_non_nullable
                  as int,
        menuAttributes: freezed == menuAttributes
            ? _value._menuAttributes
            : menuAttributes // ignore: cast_nullable_to_non_nullable
                  as List<Attribute>?,
      ),
    );
  }
}

/// @nodoc

class _$MenuImpl extends _Menu {
  const _$MenuImpl({
    required this.menuId,
    this.storeId,
    this.menuImagePath,
    required this.menuTopic,
    this.menuFoodCategory,
    required this.isSale,
    required this.menuName,
    this.menuDescription,
    required this.menuPrice,
    required this.menuDiscount,
    required this.menuSalePrice,
    this.menuStock,
    this.menuStartDiscount,
    this.menuEndDiscount,
    required this.menuTotalOrderedQuantity,
    final List<Attribute>? menuAttributes,
  }) : _menuAttributes = menuAttributes,
       super._();

  @override
  final int menuId;
  @override
  final int? storeId;
  @override
  final String? menuImagePath;
  @override
  final String menuTopic;
  @override
  final FoodCategory? menuFoodCategory;
  @override
  final bool isSale;
  @override
  final String menuName;
  @override
  final String? menuDescription;
  @override
  final double menuPrice;
  @override
  final double menuDiscount;
  @override
  final double menuSalePrice;
  @override
  final int? menuStock;
  @override
  final DateTime? menuStartDiscount;
  @override
  final DateTime? menuEndDiscount;
  @override
  final int menuTotalOrderedQuantity;
  final List<Attribute>? _menuAttributes;
  @override
  List<Attribute>? get menuAttributes {
    final value = _menuAttributes;
    if (value == null) return null;
    if (_menuAttributes is EqualUnmodifiableListView) return _menuAttributes;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  String toString() {
    return 'Menu(menuId: $menuId, storeId: $storeId, menuImagePath: $menuImagePath, menuTopic: $menuTopic, menuFoodCategory: $menuFoodCategory, isSale: $isSale, menuName: $menuName, menuDescription: $menuDescription, menuPrice: $menuPrice, menuDiscount: $menuDiscount, menuSalePrice: $menuSalePrice, menuStock: $menuStock, menuStartDiscount: $menuStartDiscount, menuEndDiscount: $menuEndDiscount, menuTotalOrderedQuantity: $menuTotalOrderedQuantity, menuAttributes: $menuAttributes)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MenuImpl &&
            (identical(other.menuId, menuId) || other.menuId == menuId) &&
            (identical(other.storeId, storeId) || other.storeId == storeId) &&
            (identical(other.menuImagePath, menuImagePath) ||
                other.menuImagePath == menuImagePath) &&
            (identical(other.menuTopic, menuTopic) ||
                other.menuTopic == menuTopic) &&
            (identical(other.menuFoodCategory, menuFoodCategory) ||
                other.menuFoodCategory == menuFoodCategory) &&
            (identical(other.isSale, isSale) || other.isSale == isSale) &&
            (identical(other.menuName, menuName) ||
                other.menuName == menuName) &&
            (identical(other.menuDescription, menuDescription) ||
                other.menuDescription == menuDescription) &&
            (identical(other.menuPrice, menuPrice) ||
                other.menuPrice == menuPrice) &&
            (identical(other.menuDiscount, menuDiscount) ||
                other.menuDiscount == menuDiscount) &&
            (identical(other.menuSalePrice, menuSalePrice) ||
                other.menuSalePrice == menuSalePrice) &&
            (identical(other.menuStock, menuStock) ||
                other.menuStock == menuStock) &&
            (identical(other.menuStartDiscount, menuStartDiscount) ||
                other.menuStartDiscount == menuStartDiscount) &&
            (identical(other.menuEndDiscount, menuEndDiscount) ||
                other.menuEndDiscount == menuEndDiscount) &&
            (identical(
                  other.menuTotalOrderedQuantity,
                  menuTotalOrderedQuantity,
                ) ||
                other.menuTotalOrderedQuantity == menuTotalOrderedQuantity) &&
            const DeepCollectionEquality().equals(
              other._menuAttributes,
              _menuAttributes,
            ));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    menuId,
    storeId,
    menuImagePath,
    menuTopic,
    menuFoodCategory,
    isSale,
    menuName,
    menuDescription,
    menuPrice,
    menuDiscount,
    menuSalePrice,
    menuStock,
    menuStartDiscount,
    menuEndDiscount,
    menuTotalOrderedQuantity,
    const DeepCollectionEquality().hash(_menuAttributes),
  );

  /// Create a copy of Menu
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MenuImplCopyWith<_$MenuImpl> get copyWith =>
      __$$MenuImplCopyWithImpl<_$MenuImpl>(this, _$identity);
}

abstract class _Menu extends Menu {
  const factory _Menu({
    required final int menuId,
    final int? storeId,
    final String? menuImagePath,
    required final String menuTopic,
    final FoodCategory? menuFoodCategory,
    required final bool isSale,
    required final String menuName,
    final String? menuDescription,
    required final double menuPrice,
    required final double menuDiscount,
    required final double menuSalePrice,
    final int? menuStock,
    final DateTime? menuStartDiscount,
    final DateTime? menuEndDiscount,
    required final int menuTotalOrderedQuantity,
    final List<Attribute>? menuAttributes,
  }) = _$MenuImpl;
  const _Menu._() : super._();

  @override
  int get menuId;
  @override
  int? get storeId;
  @override
  String? get menuImagePath;
  @override
  String get menuTopic;
  @override
  FoodCategory? get menuFoodCategory;
  @override
  bool get isSale;
  @override
  String get menuName;
  @override
  String? get menuDescription;
  @override
  double get menuPrice;
  @override
  double get menuDiscount;
  @override
  double get menuSalePrice;
  @override
  int? get menuStock;
  @override
  DateTime? get menuStartDiscount;
  @override
  DateTime? get menuEndDiscount;
  @override
  int get menuTotalOrderedQuantity;
  @override
  List<Attribute>? get menuAttributes;

  /// Create a copy of Menu
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MenuImplCopyWith<_$MenuImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
