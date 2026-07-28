import '../../../domain/models/edit_recipe.dart';
import '../../../domain/models/editor_session.dart';
import 'edit_history_state.dart';
import '../domain/procedural_effect_style.dart';

const Object _unsetEditorStateValue = Object();

class EditorState {
  const EditorState({
    required this.session,
    required this.recipe,
    required this.history,
    required this.isSaving,
    required this.hasUnsavedChanges,
    required this.isPositioningLight,
    required this.isPositioningDate,
    required this.isPositioningCrop,
    required this.positioningEffect,
    required this.saveError,
    required this.lastSavedAt,
  });

  final EditorSession session;
  final EditRecipe recipe;
  final EditHistoryState history;

  bool get canUndo => history.canUndo;
  bool get canRedo => history.canRedo;

  final bool isSaving;
  final bool hasUnsavedChanges;

  final bool isPositioningLight;
  final bool isPositioningDate;
  final bool isPositioningCrop;
  final ProceduralEffectKind? positioningEffect;

  final String? saveError;
  final DateTime? lastSavedAt;

  EditorState copyWith({
    EditorSession? session,
    EditRecipe? recipe,
    EditHistoryState? history,
    bool? isSaving,
    bool? hasUnsavedChanges,
    bool? isPositioningLight,
    bool? isPositioningDate,
    bool? isPositioningCrop,
    ProceduralEffectKind? positioningEffect,
    bool clearPositioningEffect = false,
    Object? saveError = _unsetEditorStateValue,
    DateTime? lastSavedAt,
  }) {
    return EditorState(
      session: session ?? this.session,
      recipe: recipe ?? this.recipe,
      history: history ?? this.history,
      isSaving: isSaving ?? this.isSaving,
      hasUnsavedChanges: hasUnsavedChanges ?? this.hasUnsavedChanges,
      isPositioningLight: isPositioningLight ?? this.isPositioningLight,
      isPositioningDate: isPositioningDate ?? this.isPositioningDate,
      isPositioningCrop: isPositioningCrop ?? this.isPositioningCrop,
      positioningEffect: clearPositioningEffect
          ? null
          : positioningEffect ?? this.positioningEffect,
      saveError: identical(saveError, _unsetEditorStateValue)
          ? this.saveError
          : saveError as String?,
      lastSavedAt: lastSavedAt ?? this.lastSavedAt,
    );
  }
}
