// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pagination_base.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$PaginationBase {
  int get page => throw _privateConstructorUsedError;
  int get pageSize => throw _privateConstructorUsedError;
  int get totalRow => throw _privateConstructorUsedError;
  int? get totalAll => throw _privateConstructorUsedError;
  int get totalPage => throw _privateConstructorUsedError;
  String? get sortField => throw _privateConstructorUsedError;
  String? get sortType => throw _privateConstructorUsedError;

  /// Create a copy of PaginationBase
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $PaginationBaseCopyWith<PaginationBase> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PaginationBaseCopyWith<$Res> {
  factory $PaginationBaseCopyWith(
    PaginationBase value,
    $Res Function(PaginationBase) then,
  ) = _$PaginationBaseCopyWithImpl<$Res, PaginationBase>;
  @useResult
  $Res call({
    int page,
    int pageSize,
    int totalRow,
    int? totalAll,
    int totalPage,
    String? sortField,
    String? sortType,
  });
}

/// @nodoc
class _$PaginationBaseCopyWithImpl<$Res, $Val extends PaginationBase>
    implements $PaginationBaseCopyWith<$Res> {
  _$PaginationBaseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of PaginationBase
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? page = null,
    Object? pageSize = null,
    Object? totalRow = null,
    Object? totalAll = freezed,
    Object? totalPage = null,
    Object? sortField = freezed,
    Object? sortType = freezed,
  }) {
    return _then(
      _value.copyWith(
            page: null == page
                ? _value.page
                : page // ignore: cast_nullable_to_non_nullable
                      as int,
            pageSize: null == pageSize
                ? _value.pageSize
                : pageSize // ignore: cast_nullable_to_non_nullable
                      as int,
            totalRow: null == totalRow
                ? _value.totalRow
                : totalRow // ignore: cast_nullable_to_non_nullable
                      as int,
            totalAll: freezed == totalAll
                ? _value.totalAll
                : totalAll // ignore: cast_nullable_to_non_nullable
                      as int?,
            totalPage: null == totalPage
                ? _value.totalPage
                : totalPage // ignore: cast_nullable_to_non_nullable
                      as int,
            sortField: freezed == sortField
                ? _value.sortField
                : sortField // ignore: cast_nullable_to_non_nullable
                      as String?,
            sortType: freezed == sortType
                ? _value.sortType
                : sortType // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$PaginationBaseImplCopyWith<$Res>
    implements $PaginationBaseCopyWith<$Res> {
  factory _$$PaginationBaseImplCopyWith(
    _$PaginationBaseImpl value,
    $Res Function(_$PaginationBaseImpl) then,
  ) = __$$PaginationBaseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int page,
    int pageSize,
    int totalRow,
    int? totalAll,
    int totalPage,
    String? sortField,
    String? sortType,
  });
}

/// @nodoc
class __$$PaginationBaseImplCopyWithImpl<$Res>
    extends _$PaginationBaseCopyWithImpl<$Res, _$PaginationBaseImpl>
    implements _$$PaginationBaseImplCopyWith<$Res> {
  __$$PaginationBaseImplCopyWithImpl(
    _$PaginationBaseImpl _value,
    $Res Function(_$PaginationBaseImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of PaginationBase
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? page = null,
    Object? pageSize = null,
    Object? totalRow = null,
    Object? totalAll = freezed,
    Object? totalPage = null,
    Object? sortField = freezed,
    Object? sortType = freezed,
  }) {
    return _then(
      _$PaginationBaseImpl(
        page: null == page
            ? _value.page
            : page // ignore: cast_nullable_to_non_nullable
                  as int,
        pageSize: null == pageSize
            ? _value.pageSize
            : pageSize // ignore: cast_nullable_to_non_nullable
                  as int,
        totalRow: null == totalRow
            ? _value.totalRow
            : totalRow // ignore: cast_nullable_to_non_nullable
                  as int,
        totalAll: freezed == totalAll
            ? _value.totalAll
            : totalAll // ignore: cast_nullable_to_non_nullable
                  as int?,
        totalPage: null == totalPage
            ? _value.totalPage
            : totalPage // ignore: cast_nullable_to_non_nullable
                  as int,
        sortField: freezed == sortField
            ? _value.sortField
            : sortField // ignore: cast_nullable_to_non_nullable
                  as String?,
        sortType: freezed == sortType
            ? _value.sortType
            : sortType // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc

class _$PaginationBaseImpl extends _PaginationBase {
  const _$PaginationBaseImpl({
    required this.page,
    required this.pageSize,
    required this.totalRow,
    this.totalAll,
    required this.totalPage,
    this.sortField,
    this.sortType,
  }) : super._();

  @override
  final int page;
  @override
  final int pageSize;
  @override
  final int totalRow;
  @override
  final int? totalAll;
  @override
  final int totalPage;
  @override
  final String? sortField;
  @override
  final String? sortType;

  @override
  String toString() {
    return 'PaginationBase(page: $page, pageSize: $pageSize, totalRow: $totalRow, totalAll: $totalAll, totalPage: $totalPage, sortField: $sortField, sortType: $sortType)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PaginationBaseImpl &&
            (identical(other.page, page) || other.page == page) &&
            (identical(other.pageSize, pageSize) ||
                other.pageSize == pageSize) &&
            (identical(other.totalRow, totalRow) ||
                other.totalRow == totalRow) &&
            (identical(other.totalAll, totalAll) ||
                other.totalAll == totalAll) &&
            (identical(other.totalPage, totalPage) ||
                other.totalPage == totalPage) &&
            (identical(other.sortField, sortField) ||
                other.sortField == sortField) &&
            (identical(other.sortType, sortType) ||
                other.sortType == sortType));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    page,
    pageSize,
    totalRow,
    totalAll,
    totalPage,
    sortField,
    sortType,
  );

  /// Create a copy of PaginationBase
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PaginationBaseImplCopyWith<_$PaginationBaseImpl> get copyWith =>
      __$$PaginationBaseImplCopyWithImpl<_$PaginationBaseImpl>(
        this,
        _$identity,
      );
}

abstract class _PaginationBase extends PaginationBase {
  const factory _PaginationBase({
    required final int page,
    required final int pageSize,
    required final int totalRow,
    final int? totalAll,
    required final int totalPage,
    final String? sortField,
    final String? sortType,
  }) = _$PaginationBaseImpl;
  const _PaginationBase._() : super._();

  @override
  int get page;
  @override
  int get pageSize;
  @override
  int get totalRow;
  @override
  int? get totalAll;
  @override
  int get totalPage;
  @override
  String? get sortField;
  @override
  String? get sortType;

  /// Create a copy of PaginationBase
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PaginationBaseImplCopyWith<_$PaginationBaseImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
