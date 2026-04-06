// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'attribute_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$AttributeResponse {
  int get attributeId => throw _privateConstructorUsedError;
  String get topic => throw _privateConstructorUsedError;
  bool get isRequired => throw _privateConstructorUsedError;
  bool get isMultiple => throw _privateConstructorUsedError;
  int get selectedCount => throw _privateConstructorUsedError;
  int get totalCount => throw _privateConstructorUsedError;
  List<AttributeValueResponse> get attributeValues =>
      throw _privateConstructorUsedError;

  /// Create a copy of AttributeResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $AttributeResponseCopyWith<AttributeResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AttributeResponseCopyWith<$Res> {
  factory $AttributeResponseCopyWith(
    AttributeResponse value,
    $Res Function(AttributeResponse) then,
  ) = _$AttributeResponseCopyWithImpl<$Res, AttributeResponse>;
  @useResult
  $Res call({
    int attributeId,
    String topic,
    bool isRequired,
    bool isMultiple,
    int selectedCount,
    int totalCount,
    List<AttributeValueResponse> attributeValues,
  });
}

/// @nodoc
class _$AttributeResponseCopyWithImpl<$Res, $Val extends AttributeResponse>
    implements $AttributeResponseCopyWith<$Res> {
  _$AttributeResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of AttributeResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? attributeId = null,
    Object? topic = null,
    Object? isRequired = null,
    Object? isMultiple = null,
    Object? selectedCount = null,
    Object? totalCount = null,
    Object? attributeValues = null,
  }) {
    return _then(
      _value.copyWith(
            attributeId: null == attributeId
                ? _value.attributeId
                : attributeId // ignore: cast_nullable_to_non_nullable
                      as int,
            topic: null == topic
                ? _value.topic
                : topic // ignore: cast_nullable_to_non_nullable
                      as String,
            isRequired: null == isRequired
                ? _value.isRequired
                : isRequired // ignore: cast_nullable_to_non_nullable
                      as bool,
            isMultiple: null == isMultiple
                ? _value.isMultiple
                : isMultiple // ignore: cast_nullable_to_non_nullable
                      as bool,
            selectedCount: null == selectedCount
                ? _value.selectedCount
                : selectedCount // ignore: cast_nullable_to_non_nullable
                      as int,
            totalCount: null == totalCount
                ? _value.totalCount
                : totalCount // ignore: cast_nullable_to_non_nullable
                      as int,
            attributeValues: null == attributeValues
                ? _value.attributeValues
                : attributeValues // ignore: cast_nullable_to_non_nullable
                      as List<AttributeValueResponse>,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$AttributeResponseImplCopyWith<$Res>
    implements $AttributeResponseCopyWith<$Res> {
  factory _$$AttributeResponseImplCopyWith(
    _$AttributeResponseImpl value,
    $Res Function(_$AttributeResponseImpl) then,
  ) = __$$AttributeResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int attributeId,
    String topic,
    bool isRequired,
    bool isMultiple,
    int selectedCount,
    int totalCount,
    List<AttributeValueResponse> attributeValues,
  });
}

/// @nodoc
class __$$AttributeResponseImplCopyWithImpl<$Res>
    extends _$AttributeResponseCopyWithImpl<$Res, _$AttributeResponseImpl>
    implements _$$AttributeResponseImplCopyWith<$Res> {
  __$$AttributeResponseImplCopyWithImpl(
    _$AttributeResponseImpl _value,
    $Res Function(_$AttributeResponseImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of AttributeResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? attributeId = null,
    Object? topic = null,
    Object? isRequired = null,
    Object? isMultiple = null,
    Object? selectedCount = null,
    Object? totalCount = null,
    Object? attributeValues = null,
  }) {
    return _then(
      _$AttributeResponseImpl(
        attributeId: null == attributeId
            ? _value.attributeId
            : attributeId // ignore: cast_nullable_to_non_nullable
                  as int,
        topic: null == topic
            ? _value.topic
            : topic // ignore: cast_nullable_to_non_nullable
                  as String,
        isRequired: null == isRequired
            ? _value.isRequired
            : isRequired // ignore: cast_nullable_to_non_nullable
                  as bool,
        isMultiple: null == isMultiple
            ? _value.isMultiple
            : isMultiple // ignore: cast_nullable_to_non_nullable
                  as bool,
        selectedCount: null == selectedCount
            ? _value.selectedCount
            : selectedCount // ignore: cast_nullable_to_non_nullable
                  as int,
        totalCount: null == totalCount
            ? _value.totalCount
            : totalCount // ignore: cast_nullable_to_non_nullable
                  as int,
        attributeValues: null == attributeValues
            ? _value._attributeValues
            : attributeValues // ignore: cast_nullable_to_non_nullable
                  as List<AttributeValueResponse>,
      ),
    );
  }
}

/// @nodoc

class _$AttributeResponseImpl extends _AttributeResponse {
  const _$AttributeResponseImpl({
    required this.attributeId,
    required this.topic,
    required this.isRequired,
    required this.isMultiple,
    required this.selectedCount,
    required this.totalCount,
    required final List<AttributeValueResponse> attributeValues,
  }) : _attributeValues = attributeValues,
       super._();

  @override
  final int attributeId;
  @override
  final String topic;
  @override
  final bool isRequired;
  @override
  final bool isMultiple;
  @override
  final int selectedCount;
  @override
  final int totalCount;
  final List<AttributeValueResponse> _attributeValues;
  @override
  List<AttributeValueResponse> get attributeValues {
    if (_attributeValues is EqualUnmodifiableListView) return _attributeValues;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_attributeValues);
  }

  @override
  String toString() {
    return 'AttributeResponse(attributeId: $attributeId, topic: $topic, isRequired: $isRequired, isMultiple: $isMultiple, selectedCount: $selectedCount, totalCount: $totalCount, attributeValues: $attributeValues)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AttributeResponseImpl &&
            (identical(other.attributeId, attributeId) ||
                other.attributeId == attributeId) &&
            (identical(other.topic, topic) || other.topic == topic) &&
            (identical(other.isRequired, isRequired) ||
                other.isRequired == isRequired) &&
            (identical(other.isMultiple, isMultiple) ||
                other.isMultiple == isMultiple) &&
            (identical(other.selectedCount, selectedCount) ||
                other.selectedCount == selectedCount) &&
            (identical(other.totalCount, totalCount) ||
                other.totalCount == totalCount) &&
            const DeepCollectionEquality().equals(
              other._attributeValues,
              _attributeValues,
            ));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    attributeId,
    topic,
    isRequired,
    isMultiple,
    selectedCount,
    totalCount,
    const DeepCollectionEquality().hash(_attributeValues),
  );

  /// Create a copy of AttributeResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AttributeResponseImplCopyWith<_$AttributeResponseImpl> get copyWith =>
      __$$AttributeResponseImplCopyWithImpl<_$AttributeResponseImpl>(
        this,
        _$identity,
      );
}

abstract class _AttributeResponse extends AttributeResponse {
  const factory _AttributeResponse({
    required final int attributeId,
    required final String topic,
    required final bool isRequired,
    required final bool isMultiple,
    required final int selectedCount,
    required final int totalCount,
    required final List<AttributeValueResponse> attributeValues,
  }) = _$AttributeResponseImpl;
  const _AttributeResponse._() : super._();

  @override
  int get attributeId;
  @override
  String get topic;
  @override
  bool get isRequired;
  @override
  bool get isMultiple;
  @override
  int get selectedCount;
  @override
  int get totalCount;
  @override
  List<AttributeValueResponse> get attributeValues;

  /// Create a copy of AttributeResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AttributeResponseImplCopyWith<_$AttributeResponseImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
