// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'menu_detail_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$MenuDetailResponse {
  int get menuId => throw _privateConstructorUsedError;
  int? get storeId => throw _privateConstructorUsedError;
  String get imagePath => throw _privateConstructorUsedError;
  String get topic => throw _privateConstructorUsedError;
  FoodCategoryResponse get foodCategory => throw _privateConstructorUsedError;
  bool get isSale => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String? get description => throw _privateConstructorUsedError;
  double get price => throw _privateConstructorUsedError;
  double get discount => throw _privateConstructorUsedError;
  double get salePrice => throw _privateConstructorUsedError;
  int? get stock => throw _privateConstructorUsedError;
  DateTime? get startDiscount => throw _privateConstructorUsedError;
  DateTime? get endDiscount => throw _privateConstructorUsedError;
  int get totalOrderedQuantity => throw _privateConstructorUsedError;
  List<AttributeResponse> get attributes => throw _privateConstructorUsedError;

  /// Create a copy of MenuDetailResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $MenuDetailResponseCopyWith<MenuDetailResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $MenuDetailResponseCopyWith<$Res> {
  factory $MenuDetailResponseCopyWith(
    MenuDetailResponse value,
    $Res Function(MenuDetailResponse) then,
  ) = _$MenuDetailResponseCopyWithImpl<$Res, MenuDetailResponse>;
  @useResult
  $Res call({
    int menuId,
    int? storeId,
    String imagePath,
    String topic,
    FoodCategoryResponse foodCategory,
    bool isSale,
    String name,
    String? description,
    double price,
    double discount,
    double salePrice,
    int? stock,
    DateTime? startDiscount,
    DateTime? endDiscount,
    int totalOrderedQuantity,
    List<AttributeResponse> attributes,
  });

  $FoodCategoryResponseCopyWith<$Res> get foodCategory;
}

/// @nodoc
class _$MenuDetailResponseCopyWithImpl<$Res, $Val extends MenuDetailResponse>
    implements $MenuDetailResponseCopyWith<$Res> {
  _$MenuDetailResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of MenuDetailResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? menuId = null,
    Object? storeId = freezed,
    Object? imagePath = null,
    Object? topic = null,
    Object? foodCategory = null,
    Object? isSale = null,
    Object? name = null,
    Object? description = freezed,
    Object? price = null,
    Object? discount = null,
    Object? salePrice = null,
    Object? stock = freezed,
    Object? startDiscount = freezed,
    Object? endDiscount = freezed,
    Object? totalOrderedQuantity = null,
    Object? attributes = null,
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
            imagePath: null == imagePath
                ? _value.imagePath
                : imagePath // ignore: cast_nullable_to_non_nullable
                      as String,
            topic: null == topic
                ? _value.topic
                : topic // ignore: cast_nullable_to_non_nullable
                      as String,
            foodCategory: null == foodCategory
                ? _value.foodCategory
                : foodCategory // ignore: cast_nullable_to_non_nullable
                      as FoodCategoryResponse,
            isSale: null == isSale
                ? _value.isSale
                : isSale // ignore: cast_nullable_to_non_nullable
                      as bool,
            name: null == name
                ? _value.name
                : name // ignore: cast_nullable_to_non_nullable
                      as String,
            description: freezed == description
                ? _value.description
                : description // ignore: cast_nullable_to_non_nullable
                      as String?,
            price: null == price
                ? _value.price
                : price // ignore: cast_nullable_to_non_nullable
                      as double,
            discount: null == discount
                ? _value.discount
                : discount // ignore: cast_nullable_to_non_nullable
                      as double,
            salePrice: null == salePrice
                ? _value.salePrice
                : salePrice // ignore: cast_nullable_to_non_nullable
                      as double,
            stock: freezed == stock
                ? _value.stock
                : stock // ignore: cast_nullable_to_non_nullable
                      as int?,
            startDiscount: freezed == startDiscount
                ? _value.startDiscount
                : startDiscount // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            endDiscount: freezed == endDiscount
                ? _value.endDiscount
                : endDiscount // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            totalOrderedQuantity: null == totalOrderedQuantity
                ? _value.totalOrderedQuantity
                : totalOrderedQuantity // ignore: cast_nullable_to_non_nullable
                      as int,
            attributes: null == attributes
                ? _value.attributes
                : attributes // ignore: cast_nullable_to_non_nullable
                      as List<AttributeResponse>,
          )
          as $Val,
    );
  }

  /// Create a copy of MenuDetailResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $FoodCategoryResponseCopyWith<$Res> get foodCategory {
    return $FoodCategoryResponseCopyWith<$Res>(_value.foodCategory, (value) {
      return _then(_value.copyWith(foodCategory: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$MenuDetailResponseImplCopyWith<$Res>
    implements $MenuDetailResponseCopyWith<$Res> {
  factory _$$MenuDetailResponseImplCopyWith(
    _$MenuDetailResponseImpl value,
    $Res Function(_$MenuDetailResponseImpl) then,
  ) = __$$MenuDetailResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int menuId,
    int? storeId,
    String imagePath,
    String topic,
    FoodCategoryResponse foodCategory,
    bool isSale,
    String name,
    String? description,
    double price,
    double discount,
    double salePrice,
    int? stock,
    DateTime? startDiscount,
    DateTime? endDiscount,
    int totalOrderedQuantity,
    List<AttributeResponse> attributes,
  });

  @override
  $FoodCategoryResponseCopyWith<$Res> get foodCategory;
}

/// @nodoc
class __$$MenuDetailResponseImplCopyWithImpl<$Res>
    extends _$MenuDetailResponseCopyWithImpl<$Res, _$MenuDetailResponseImpl>
    implements _$$MenuDetailResponseImplCopyWith<$Res> {
  __$$MenuDetailResponseImplCopyWithImpl(
    _$MenuDetailResponseImpl _value,
    $Res Function(_$MenuDetailResponseImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of MenuDetailResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? menuId = null,
    Object? storeId = freezed,
    Object? imagePath = null,
    Object? topic = null,
    Object? foodCategory = null,
    Object? isSale = null,
    Object? name = null,
    Object? description = freezed,
    Object? price = null,
    Object? discount = null,
    Object? salePrice = null,
    Object? stock = freezed,
    Object? startDiscount = freezed,
    Object? endDiscount = freezed,
    Object? totalOrderedQuantity = null,
    Object? attributes = null,
  }) {
    return _then(
      _$MenuDetailResponseImpl(
        menuId: null == menuId
            ? _value.menuId
            : menuId // ignore: cast_nullable_to_non_nullable
                  as int,
        storeId: freezed == storeId
            ? _value.storeId
            : storeId // ignore: cast_nullable_to_non_nullable
                  as int?,
        imagePath: null == imagePath
            ? _value.imagePath
            : imagePath // ignore: cast_nullable_to_non_nullable
                  as String,
        topic: null == topic
            ? _value.topic
            : topic // ignore: cast_nullable_to_non_nullable
                  as String,
        foodCategory: null == foodCategory
            ? _value.foodCategory
            : foodCategory // ignore: cast_nullable_to_non_nullable
                  as FoodCategoryResponse,
        isSale: null == isSale
            ? _value.isSale
            : isSale // ignore: cast_nullable_to_non_nullable
                  as bool,
        name: null == name
            ? _value.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        description: freezed == description
            ? _value.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String?,
        price: null == price
            ? _value.price
            : price // ignore: cast_nullable_to_non_nullable
                  as double,
        discount: null == discount
            ? _value.discount
            : discount // ignore: cast_nullable_to_non_nullable
                  as double,
        salePrice: null == salePrice
            ? _value.salePrice
            : salePrice // ignore: cast_nullable_to_non_nullable
                  as double,
        stock: freezed == stock
            ? _value.stock
            : stock // ignore: cast_nullable_to_non_nullable
                  as int?,
        startDiscount: freezed == startDiscount
            ? _value.startDiscount
            : startDiscount // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        endDiscount: freezed == endDiscount
            ? _value.endDiscount
            : endDiscount // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        totalOrderedQuantity: null == totalOrderedQuantity
            ? _value.totalOrderedQuantity
            : totalOrderedQuantity // ignore: cast_nullable_to_non_nullable
                  as int,
        attributes: null == attributes
            ? _value._attributes
            : attributes // ignore: cast_nullable_to_non_nullable
                  as List<AttributeResponse>,
      ),
    );
  }
}

/// @nodoc

class _$MenuDetailResponseImpl extends _MenuDetailResponse {
  const _$MenuDetailResponseImpl({
    required this.menuId,
    this.storeId,
    required this.imagePath,
    required this.topic,
    required this.foodCategory,
    required this.isSale,
    required this.name,
    this.description,
    required this.price,
    required this.discount,
    required this.salePrice,
    this.stock,
    this.startDiscount,
    this.endDiscount,
    required this.totalOrderedQuantity,
    required final List<AttributeResponse> attributes,
  }) : _attributes = attributes,
       super._();

  @override
  final int menuId;
  @override
  final int? storeId;
  @override
  final String imagePath;
  @override
  final String topic;
  @override
  final FoodCategoryResponse foodCategory;
  @override
  final bool isSale;
  @override
  final String name;
  @override
  final String? description;
  @override
  final double price;
  @override
  final double discount;
  @override
  final double salePrice;
  @override
  final int? stock;
  @override
  final DateTime? startDiscount;
  @override
  final DateTime? endDiscount;
  @override
  final int totalOrderedQuantity;
  final List<AttributeResponse> _attributes;
  @override
  List<AttributeResponse> get attributes {
    if (_attributes is EqualUnmodifiableListView) return _attributes;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_attributes);
  }

  @override
  String toString() {
    return 'MenuDetailResponse(menuId: $menuId, storeId: $storeId, imagePath: $imagePath, topic: $topic, foodCategory: $foodCategory, isSale: $isSale, name: $name, description: $description, price: $price, discount: $discount, salePrice: $salePrice, stock: $stock, startDiscount: $startDiscount, endDiscount: $endDiscount, totalOrderedQuantity: $totalOrderedQuantity, attributes: $attributes)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MenuDetailResponseImpl &&
            (identical(other.menuId, menuId) || other.menuId == menuId) &&
            (identical(other.storeId, storeId) || other.storeId == storeId) &&
            (identical(other.imagePath, imagePath) ||
                other.imagePath == imagePath) &&
            (identical(other.topic, topic) || other.topic == topic) &&
            (identical(other.foodCategory, foodCategory) ||
                other.foodCategory == foodCategory) &&
            (identical(other.isSale, isSale) || other.isSale == isSale) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.price, price) || other.price == price) &&
            (identical(other.discount, discount) ||
                other.discount == discount) &&
            (identical(other.salePrice, salePrice) ||
                other.salePrice == salePrice) &&
            (identical(other.stock, stock) || other.stock == stock) &&
            (identical(other.startDiscount, startDiscount) ||
                other.startDiscount == startDiscount) &&
            (identical(other.endDiscount, endDiscount) ||
                other.endDiscount == endDiscount) &&
            (identical(other.totalOrderedQuantity, totalOrderedQuantity) ||
                other.totalOrderedQuantity == totalOrderedQuantity) &&
            const DeepCollectionEquality().equals(
              other._attributes,
              _attributes,
            ));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    menuId,
    storeId,
    imagePath,
    topic,
    foodCategory,
    isSale,
    name,
    description,
    price,
    discount,
    salePrice,
    stock,
    startDiscount,
    endDiscount,
    totalOrderedQuantity,
    const DeepCollectionEquality().hash(_attributes),
  );

  /// Create a copy of MenuDetailResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MenuDetailResponseImplCopyWith<_$MenuDetailResponseImpl> get copyWith =>
      __$$MenuDetailResponseImplCopyWithImpl<_$MenuDetailResponseImpl>(
        this,
        _$identity,
      );
}

abstract class _MenuDetailResponse extends MenuDetailResponse {
  const factory _MenuDetailResponse({
    required final int menuId,
    final int? storeId,
    required final String imagePath,
    required final String topic,
    required final FoodCategoryResponse foodCategory,
    required final bool isSale,
    required final String name,
    final String? description,
    required final double price,
    required final double discount,
    required final double salePrice,
    final int? stock,
    final DateTime? startDiscount,
    final DateTime? endDiscount,
    required final int totalOrderedQuantity,
    required final List<AttributeResponse> attributes,
  }) = _$MenuDetailResponseImpl;
  const _MenuDetailResponse._() : super._();

  @override
  int get menuId;
  @override
  int? get storeId;
  @override
  String get imagePath;
  @override
  String get topic;
  @override
  FoodCategoryResponse get foodCategory;
  @override
  bool get isSale;
  @override
  String get name;
  @override
  String? get description;
  @override
  double get price;
  @override
  double get discount;
  @override
  double get salePrice;
  @override
  int? get stock;
  @override
  DateTime? get startDiscount;
  @override
  DateTime? get endDiscount;
  @override
  int get totalOrderedQuantity;
  @override
  List<AttributeResponse> get attributes;

  /// Create a copy of MenuDetailResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MenuDetailResponseImplCopyWith<_$MenuDetailResponseImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
