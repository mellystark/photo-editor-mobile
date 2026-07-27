import '../../../domain/models/edit_recipe.dart';

class EditHistoryState {
  const EditHistoryState({
    required this.undoStack,
    required this.current,
    required this.redoStack,
  });

  factory EditHistoryState.initial(EditRecipe recipe) {
    return EditHistoryState(
      undoStack: const <EditRecipe>[],
      current: recipe,
      redoStack: const <EditRecipe>[],
    );
  }

  static const int maximumEntries = 50;

  final List<EditRecipe> undoStack;
  final EditRecipe current;
  final List<EditRecipe> redoStack;

  bool get canUndo => undoStack.isNotEmpty;
  bool get canRedo => redoStack.isNotEmpty;

  EditHistoryState commit(EditRecipe next) {
    if (next.toJsonString() == current.toJsonString()) return this;
    final List<EditRecipe> nextUndo = <EditRecipe>[...undoStack, current];
    if (nextUndo.length > maximumEntries) {
      nextUndo.removeRange(0, nextUndo.length - maximumEntries);
    }
    return EditHistoryState(
      undoStack: List<EditRecipe>.unmodifiable(nextUndo),
      current: next,
      redoStack: const <EditRecipe>[],
    );
  }

  EditHistoryState replaceCurrent(EditRecipe next) {
    return EditHistoryState(
      undoStack: undoStack,
      current: next,
      redoStack: redoStack,
    );
  }

  EditHistoryState undo() {
    if (!canUndo) return this;
    return EditHistoryState(
      undoStack: List<EditRecipe>.unmodifiable(
        undoStack.sublist(0, undoStack.length - 1),
      ),
      current: undoStack.last,
      redoStack: List<EditRecipe>.unmodifiable(<EditRecipe>[
        current,
        ...redoStack,
      ]),
    );
  }

  EditHistoryState redo() {
    if (!canRedo) return this;
    return EditHistoryState(
      undoStack: List<EditRecipe>.unmodifiable(<EditRecipe>[
        ...undoStack,
        current,
      ]),
      current: redoStack.first,
      redoStack: List<EditRecipe>.unmodifiable(redoStack.sublist(1)),
    );
  }
}
