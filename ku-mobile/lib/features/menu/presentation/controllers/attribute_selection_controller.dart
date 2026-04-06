import 'package:mobile_app/features/menu/presentation/state/attribute_selection_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'attribute_selection_controller.g.dart';

@riverpod
class AttributeSelectionController extends _$AttributeSelectionController {
  @override
  AttributeSelectionState build() {
    return const AttributeSelectionState.initial();
  }

  void toggle({
    required int attributeId,
    required int valueId,
    required bool isMultiple,
    required int totalCount,
  }) {
    final current = {...state.selected};
    final values = {...(current[attributeId] ?? <int>{})};

    state = AttributeSelectionState.updating(selected: current);

    if (isMultiple) {
      if (values.contains(valueId)) {
        values.remove(valueId);
      } else {
        if (values.length >= totalCount) return;
        values.add(valueId);
      }
    } else {
      values
        ..clear()
        ..add(valueId);
    }

    current[attributeId] = values;

    state = AttributeSelectionState.ready(selected: current);
  }

  bool validateRequired(List attributes) {
    for (final attr in attributes) {
      if (attr.isRequired &&
          (state.selected[attr.attributeId]?.isEmpty ?? true)) {
        state = AttributeSelectionState.error(
          message: 'กรุณาเลือก ${attr.topic}',
          selected: state.selected,
        );
        return false;
      }
    }
    return true;
  }

  void clear() {
    state = const AttributeSelectionState.initial();
  }

  /// Set initial selection (e.g. when editing an existing cart item).
  void setInitialSelection(Map<int, Set<int>> selected) {
    state = AttributeSelectionState.ready(selected: Map.from(selected));
  }
}
