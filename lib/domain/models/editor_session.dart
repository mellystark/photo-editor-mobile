import 'imported_photo.dart';

/// Editörün açılması için gereken bütün başlangıç bilgileri.
class EditorSession {
  const EditorSession({required this.photo, required this.initialRecipeJson});

  final ImportedPhoto photo;
  final String initialRecipeJson;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is EditorSession &&
            other.photo.projectId == photo.projectId &&
            other.initialRecipeJson == initialRecipeJson;
  }

  @override
  int get hashCode {
    return Object.hash(photo.projectId, initialRecipeJson);
  }
}
