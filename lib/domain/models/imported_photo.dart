class ImportedPhoto {
  const ImportedPhoto({
    required this.projectId,
    required this.originalPath,
    required this.previewPath,
    required this.thumbnailPath,
    required this.originalFileName,
    required this.width,
    required this.height,
    required this.importedAt,
  });

  /// Düzenleme projesinin benzersiz kimliği.
  final String projectId;

  /// Değiştirilmeden saklanan kaynak fotoğraf.
  final String originalPath;

  /// Editör ekranında kullanılacak küçültülmüş fotoğraf.
  final String previewPath;

  /// Taslak ve geçmiş kartlarında kullanılacak küçük görsel.
  final String thumbnailPath;

  /// Kullanıcının seçtiği dosyanın orijinal adı.
  final String originalFileName;

  /// Yön düzeltmesi uygulandıktan sonraki orijinal genişlik.
  final int width;

  /// Yön düzeltmesi uygulandıktan sonraki orijinal yükseklik.
  final int height;

  /// Fotoğrafın uygulamaya aktarılma tarihi.
  final DateTime importedAt;
}
