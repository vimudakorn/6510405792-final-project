// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'attribute_selection_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$AttributeSelectionState {
  Map<int, Set<int>> get selected => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(Map<int, Set<int>> selected) initial,
    required TResult Function(Map<int, Set<int>> selected) updating,
    required TResult Function(Map<int, Set<int>> selected) ready,
    required TResult Function(String message, Map<int, Set<int>> selected)
    error,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(Map<int, Set<int>> selected)? initial,
    TResult? Function(Map<int, Set<int>> selected)? updating,
    TResult? Function(Map<int, Set<int>> selected)? ready,
    TResult? Function(String message, Map<int, Set<int>> selected)? error,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(Map<int, Set<int>> selected)? initial,
    TResult Function(Map<int, Set<int>> selected)? updating,
    TResult Function(Map<int, Set<int>> selected)? ready,
    TResult Function(String message, Map<int, Set<int>> selected)? error,
    required TResult orElse(),
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_Updating value) updating,
    required TResult Function(_Ready value) ready,
    required TResult Function(_Error value) error,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_Updating value)? updating,
    TResult? Function(_Ready value)? ready,
    TResult? Function(_Error value)? error,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_Updating value)? updating,
    TResult Function(_Ready value)? ready,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) => throw _privateConstructorUsedError;

  /// Create a copy of AttributeSelectionState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $AttributeSelectionStateCopyWith<AttributeSelectionState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AttributeSelectionStateCopyWith<$Res> {
  factory $AttributeSelectionStateCopyWith(
    AttributeSelectionState value,
    $Res Function(AttributeSelectionState) then,
  ) = _$AttributeSelectionStateCopyWithImpl<$Res, AttributeSelectionState>;
  @useResult
  $Res call({Map<int, Set<int>> selected});
}

/// @nodoc
class _$AttributeSelectionStateCopyWithImpl<
  $Res,
  $Val extends AttributeSelectionState
>
    implements $AttributeSelectionStateCopyWith<$Res> {
  _$AttributeSelectionStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of AttributeSelectionState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? selected = null}) {
    return _then(
      _value.copyWith(
            selected: null == selected
                ? _value.selected
                : selected // ignore: cast_nullable_to_non_nullable
                      as Map<int, Set<int>>,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$InitialImplCopyWith<$Res>
    implements $AttributeSelectionStateCopyWith<$Res> {
  factory _$$InitialImplCopyWith(
    _$InitialImpl value,
    $Res Function(_$InitialImpl) then,
  ) = __$$InitialImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({Map<int, Set<int>> selected});
}

/// @nodoc
class __$$InitialImplCopyWithImpl<$Res>
    extends _$AttributeSelectionStateCopyWithImpl<$Res, _$InitialImpl>
    implements _$$InitialImplCopyWith<$Res> {
  __$$InitialImplCopyWithImpl(
    _$InitialImpl _value,
    $Res Function(_$InitialImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of AttributeSelectionState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? selected = null}) {
    return _then(
      _$InitialImpl(
        selected: null == selected
            ? _value._selected
            : selected // ignore: cast_nullable_to_non_nullable
                  as Map<int, Set<int>>,
      ),
    );
  }
}

/// @nodoc

class _$InitialImpl implements _Initial {
  const _$InitialImpl({final Map<int, Set<int>> selected = const {}})
    : _selected = selected;

  final Map<int, Set<int>> _selected;
  @override
  @JsonKey()
  Map<int, Set<int>> get selected {
    if (_selected is EqualUnmodifiableMapView) return _selected;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_selected);
  }

  @override
  String toString() {
    return 'AttributeSelectionState.initial(selected: $selected)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$InitialImpl &&
            const DeepCollectionEquality().equals(other._selected, _selected));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, const DeepCollectionEquality().hash(_selected));

  /// Create a copy of AttributeSelectionState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$InitialImplCopyWith<_$InitialImpl> get copyWith =>
      __$$InitialImplCopyWithImpl<_$InitialImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(Map<int, Set<int>> selected) initial,
    required TResult Function(Map<int, Set<int>> selected) updating,
    required TResult Function(Map<int, Set<int>> selected) ready,
    required TResult Function(String message, Map<int, Set<int>> selected)
    error,
  }) {
    return initial(selected);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(Map<int, Set<int>> selected)? initial,
    TResult? Function(Map<int, Set<int>> selected)? updating,
    TResult? Function(Map<int, Set<int>> selected)? ready,
    TResult? Function(String message, Map<int, Set<int>> selected)? error,
  }) {
    return initial?.call(selected);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(Map<int, Set<int>> selected)? initial,
    TResult Function(Map<int, Set<int>> selected)? updating,
    TResult Function(Map<int, Set<int>> selected)? ready,
    TResult Function(String message, Map<int, Set<int>> selected)? error,
    required TResult orElse(),
  }) {
    if (initial != null) {
      return initial(selected);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_Updating value) updating,
    required TResult Function(_Ready value) ready,
    required TResult Function(_Error value) error,
  }) {
    return initial(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_Updating value)? updating,
    TResult? Function(_Ready value)? ready,
    TResult? Function(_Error value)? error,
  }) {
    return initial?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_Updating value)? updating,
    TResult Function(_Ready value)? ready,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) {
    if (initial != null) {
      return initial(this);
    }
    return orElse();
  }
}

abstract class _Initial implements AttributeSelectionState {
  const factory _Initial({final Map<int, Set<int>> selected}) = _$InitialImpl;

  @override
  Map<int, Set<int>> get selected;

  /// Create a copy of AttributeSelectionState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$InitialImplCopyWith<_$InitialImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$UpdatingImplCopyWith<$Res>
    implements $AttributeSelectionStateCopyWith<$Res> {
  factory _$$UpdatingImplCopyWith(
    _$UpdatingImpl value,
    $Res Function(_$UpdatingImpl) then,
  ) = __$$UpdatingImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({Map<int, Set<int>> selected});
}

/// @nodoc
class __$$UpdatingImplCopyWithImpl<$Res>
    extends _$AttributeSelectionStateCopyWithImpl<$Res, _$UpdatingImpl>
    implements _$$UpdatingImplCopyWith<$Res> {
  __$$UpdatingImplCopyWithImpl(
    _$UpdatingImpl _value,
    $Res Function(_$UpdatingImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of AttributeSelectionState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? selected = null}) {
    return _then(
      _$UpdatingImpl(
        selected: null == selected
            ? _value._selected
            : selected // ignore: cast_nullable_to_non_nullable
                  as Map<int, Set<int>>,
      ),
    );
  }
}

/// @nodoc

class _$UpdatingImpl implements _Updating {
  const _$UpdatingImpl({required final Map<int, Set<int>> selected})
    : _selected = selected;

  final Map<int, Set<int>> _selected;
  @override
  Map<int, Set<int>> get selected {
    if (_selected is EqualUnmodifiableMapView) return _selected;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_selected);
  }

  @override
  String toString() {
    return 'AttributeSelectionState.updating(selected: $selected)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UpdatingImpl &&
            const DeepCollectionEquality().equals(other._selected, _selected));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, const DeepCollectionEquality().hash(_selected));

  /// Create a copy of AttributeSelectionState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$UpdatingImplCopyWith<_$UpdatingImpl> get copyWith =>
      __$$UpdatingImplCopyWithImpl<_$UpdatingImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(Map<int, Set<int>> selected) initial,
    required TResult Function(Map<int, Set<int>> selected) updating,
    required TResult Function(Map<int, Set<int>> selected) ready,
    required TResult Function(String message, Map<int, Set<int>> selected)
    error,
  }) {
    return updating(selected);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(Map<int, Set<int>> selected)? initial,
    TResult? Function(Map<int, Set<int>> selected)? updating,
    TResult? Function(Map<int, Set<int>> selected)? ready,
    TResult? Function(String message, Map<int, Set<int>> selected)? error,
  }) {
    return updating?.call(selected);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(Map<int, Set<int>> selected)? initial,
    TResult Function(Map<int, Set<int>> selected)? updating,
    TResult Function(Map<int, Set<int>> selected)? ready,
    TResult Function(String message, Map<int, Set<int>> selected)? error,
    required TResult orElse(),
  }) {
    if (updating != null) {
      return updating(selected);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_Updating value) updating,
    required TResult Function(_Ready value) ready,
    required TResult Function(_Error value) error,
  }) {
    return updating(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_Updating value)? updating,
    TResult? Function(_Ready value)? ready,
    TResult? Function(_Error value)? error,
  }) {
    return updating?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_Updating value)? updating,
    TResult Function(_Ready value)? ready,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) {
    if (updating != null) {
      return updating(this);
    }
    return orElse();
  }
}

abstract class _Updating implements AttributeSelectionState {
  const factory _Updating({required final Map<int, Set<int>> selected}) =
      _$UpdatingImpl;

  @override
  Map<int, Set<int>> get selected;

  /// Create a copy of AttributeSelectionState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$UpdatingImplCopyWith<_$UpdatingImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$ReadyImplCopyWith<$Res>
    implements $AttributeSelectionStateCopyWith<$Res> {
  factory _$$ReadyImplCopyWith(
    _$ReadyImpl value,
    $Res Function(_$ReadyImpl) then,
  ) = __$$ReadyImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({Map<int, Set<int>> selected});
}

/// @nodoc
class __$$ReadyImplCopyWithImpl<$Res>
    extends _$AttributeSelectionStateCopyWithImpl<$Res, _$ReadyImpl>
    implements _$$ReadyImplCopyWith<$Res> {
  __$$ReadyImplCopyWithImpl(
    _$ReadyImpl _value,
    $Res Function(_$ReadyImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of AttributeSelectionState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? selected = null}) {
    return _then(
      _$ReadyImpl(
        selected: null == selected
            ? _value._selected
            : selected // ignore: cast_nullable_to_non_nullable
                  as Map<int, Set<int>>,
      ),
    );
  }
}

/// @nodoc

class _$ReadyImpl implements _Ready {
  const _$ReadyImpl({required final Map<int, Set<int>> selected})
    : _selected = selected;

  final Map<int, Set<int>> _selected;
  @override
  Map<int, Set<int>> get selected {
    if (_selected is EqualUnmodifiableMapView) return _selected;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_selected);
  }

  @override
  String toString() {
    return 'AttributeSelectionState.ready(selected: $selected)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ReadyImpl &&
            const DeepCollectionEquality().equals(other._selected, _selected));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, const DeepCollectionEquality().hash(_selected));

  /// Create a copy of AttributeSelectionState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ReadyImplCopyWith<_$ReadyImpl> get copyWith =>
      __$$ReadyImplCopyWithImpl<_$ReadyImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(Map<int, Set<int>> selected) initial,
    required TResult Function(Map<int, Set<int>> selected) updating,
    required TResult Function(Map<int, Set<int>> selected) ready,
    required TResult Function(String message, Map<int, Set<int>> selected)
    error,
  }) {
    return ready(selected);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(Map<int, Set<int>> selected)? initial,
    TResult? Function(Map<int, Set<int>> selected)? updating,
    TResult? Function(Map<int, Set<int>> selected)? ready,
    TResult? Function(String message, Map<int, Set<int>> selected)? error,
  }) {
    return ready?.call(selected);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(Map<int, Set<int>> selected)? initial,
    TResult Function(Map<int, Set<int>> selected)? updating,
    TResult Function(Map<int, Set<int>> selected)? ready,
    TResult Function(String message, Map<int, Set<int>> selected)? error,
    required TResult orElse(),
  }) {
    if (ready != null) {
      return ready(selected);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_Updating value) updating,
    required TResult Function(_Ready value) ready,
    required TResult Function(_Error value) error,
  }) {
    return ready(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_Updating value)? updating,
    TResult? Function(_Ready value)? ready,
    TResult? Function(_Error value)? error,
  }) {
    return ready?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_Updating value)? updating,
    TResult Function(_Ready value)? ready,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) {
    if (ready != null) {
      return ready(this);
    }
    return orElse();
  }
}

abstract class _Ready implements AttributeSelectionState {
  const factory _Ready({required final Map<int, Set<int>> selected}) =
      _$ReadyImpl;

  @override
  Map<int, Set<int>> get selected;

  /// Create a copy of AttributeSelectionState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ReadyImplCopyWith<_$ReadyImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$ErrorImplCopyWith<$Res>
    implements $AttributeSelectionStateCopyWith<$Res> {
  factory _$$ErrorImplCopyWith(
    _$ErrorImpl value,
    $Res Function(_$ErrorImpl) then,
  ) = __$$ErrorImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String message, Map<int, Set<int>> selected});
}

/// @nodoc
class __$$ErrorImplCopyWithImpl<$Res>
    extends _$AttributeSelectionStateCopyWithImpl<$Res, _$ErrorImpl>
    implements _$$ErrorImplCopyWith<$Res> {
  __$$ErrorImplCopyWithImpl(
    _$ErrorImpl _value,
    $Res Function(_$ErrorImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of AttributeSelectionState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? message = null, Object? selected = null}) {
    return _then(
      _$ErrorImpl(
        message: null == message
            ? _value.message
            : message // ignore: cast_nullable_to_non_nullable
                  as String,
        selected: null == selected
            ? _value._selected
            : selected // ignore: cast_nullable_to_non_nullable
                  as Map<int, Set<int>>,
      ),
    );
  }
}

/// @nodoc

class _$ErrorImpl implements _Error {
  const _$ErrorImpl({
    required this.message,
    required final Map<int, Set<int>> selected,
  }) : _selected = selected;

  @override
  final String message;
  final Map<int, Set<int>> _selected;
  @override
  Map<int, Set<int>> get selected {
    if (_selected is EqualUnmodifiableMapView) return _selected;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_selected);
  }

  @override
  String toString() {
    return 'AttributeSelectionState.error(message: $message, selected: $selected)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ErrorImpl &&
            (identical(other.message, message) || other.message == message) &&
            const DeepCollectionEquality().equals(other._selected, _selected));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    message,
    const DeepCollectionEquality().hash(_selected),
  );

  /// Create a copy of AttributeSelectionState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ErrorImplCopyWith<_$ErrorImpl> get copyWith =>
      __$$ErrorImplCopyWithImpl<_$ErrorImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(Map<int, Set<int>> selected) initial,
    required TResult Function(Map<int, Set<int>> selected) updating,
    required TResult Function(Map<int, Set<int>> selected) ready,
    required TResult Function(String message, Map<int, Set<int>> selected)
    error,
  }) {
    return error(message, selected);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(Map<int, Set<int>> selected)? initial,
    TResult? Function(Map<int, Set<int>> selected)? updating,
    TResult? Function(Map<int, Set<int>> selected)? ready,
    TResult? Function(String message, Map<int, Set<int>> selected)? error,
  }) {
    return error?.call(message, selected);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(Map<int, Set<int>> selected)? initial,
    TResult Function(Map<int, Set<int>> selected)? updating,
    TResult Function(Map<int, Set<int>> selected)? ready,
    TResult Function(String message, Map<int, Set<int>> selected)? error,
    required TResult orElse(),
  }) {
    if (error != null) {
      return error(message, selected);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_Updating value) updating,
    required TResult Function(_Ready value) ready,
    required TResult Function(_Error value) error,
  }) {
    return error(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_Updating value)? updating,
    TResult? Function(_Ready value)? ready,
    TResult? Function(_Error value)? error,
  }) {
    return error?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_Updating value)? updating,
    TResult Function(_Ready value)? ready,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) {
    if (error != null) {
      return error(this);
    }
    return orElse();
  }
}

abstract class _Error implements AttributeSelectionState {
  const factory _Error({
    required final String message,
    required final Map<int, Set<int>> selected,
  }) = _$ErrorImpl;

  String get message;
  @override
  Map<int, Set<int>> get selected;

  /// Create a copy of AttributeSelectionState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ErrorImplCopyWith<_$ErrorImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
