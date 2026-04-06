import 'package:freezed_annotation/freezed_annotation.dart';

part 'attribute_selection_state.freezed.dart';

@freezed
class AttributeSelectionState with _$AttributeSelectionState {
  /// Nothing selected yet
  const factory AttributeSelectionState.initial({
    @Default({}) Map<int, Set<int>> selected,
  }) = _Initial;

  /// Processing (for animate / debounce)
  const factory AttributeSelectionState.updating({
    required Map<int, Set<int>> selected,
  }) = _Updating;

  /// Selection complete (normal state)
  const factory AttributeSelectionState.ready({
    required Map<int, Set<int>> selected,
  }) = _Ready;

  /// UI-side error (e.g. required fields not complete)
  const factory AttributeSelectionState.error({
    required String message,
    required Map<int, Set<int>> selected,
  }) = _Error;
}

extension AttributeSelectionStateX on AttributeSelectionState {
  bool get isUpdating =>
      maybeWhen(updating: (_) => true, orElse: () => false);

  bool get hasError =>
      maybeWhen(error: (_, __) => true, orElse: () => false);

  String? get errorMessage =>
      maybeWhen(error: (message, _) => message, orElse: () => null);

  Map<int, Set<int>> get selected =>
      when(
        initial: (s) => s,
        updating: (s) => s,
        ready: (s) => s,
        error: (_, s) => s,
      );

  bool isSelected(int attributeId, int valueId) {
    return selected[attributeId]?.contains(valueId) ?? false;
  }

  int selectedCount(int attributeId) {
    return selected[attributeId]?.length ?? 0;
  }
}
