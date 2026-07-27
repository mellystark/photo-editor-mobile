import '../../../domain/models/edit_recipe.dart';
import '../../../domain/models/editor_session.dart';

const Object _unsetEditorStateValue = Object();

class EditorState {
  const EditorState({
    required this.session,
    required this.recipe,
    required this.isSaving,
    required this.hasUnsavedChanges,
    required this.isPositioningLight,
    required this.saveError,
    required this.lastSavedAt,
  });

  final EditorSession session;
  final EditRecipe recipe;

  final bool isSaving;
  final bool hasUnsavedChanges;

  /// Kullanıcı ışığı fotoğraf üzerinde sürükleyerek konumlandırıyor mu?
  final bool isPositioningLight;

  final String? saveError;
  final DateTime? lastSavedAt;

  EditorState copyWith({
    EditorSession? session,
    EditRecipe? recipe,
    bool? isSaving,
    bool? hasUnsavedChanges,
    bool? isPositioningLight,
    Object? saveError = _unsetEditorStateValue,
    DateTime? lastSavedAt,
  }) {
    return EditorState(
      session: session ?? this.session,
      recipe: recipe ?? this.recipe,
      isSaving: isSaving ?? this.isSaving,
      hasUnsavedChanges: hasUnsavedChanges ?? this.hasUnsavedChanges,
      isPositioningLight: isPositioningLight ?? this.isPositioningLight,
      saveError: identical(saveError, _unsetEditorStateValue)
          ? this.saveError
          : saveError as String?,
      lastSavedAt: lastSavedAt ?? this.lastSavedAt,
    );
  }
}
