import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../domain/models/imported_photo.dart';

final photoImportServiceProvider = Provider<PhotoImportService>((ref) {
  return PhotoImportService();
});

class PhotoImportService {
  PhotoImportService({ImagePicker? picker, Uuid? uuid})
    : _picker = picker ?? ImagePicker(),
      _uuid = uuid ?? const Uuid();

  final ImagePicker _picker;
  final Uuid _uuid;

  Future<Directory> projectRootDirectory() async {
    final Directory documentsDirectory =
        await getApplicationDocumentsDirectory();
    return Directory(p.join(documentsDirectory.path, 'projects'));
  }

  /// Galeriyi açar ve seçilen fotoğrafı kalıcı klasöre aktarır.
  Future<ImportedPhoto?> pickFromGallery() async {
    final XFile? selectedFile = await _picker.pickImage(
      source: ImageSource.gallery,
      requestFullMetadata: false,
    );

    // Kullanıcı seçim ekranını kapattı.
    if (selectedFile == null) {
      return null;
    }

    return _persistPhoto(selectedFile);
  }

  /// Sistem kamera uygulamasını açar ve çekilen fotoğrafı aynı güvenli import
  /// hattından geçirir.
  Future<ImportedPhoto?> pickFromCamera() async {
    final XFile? capturedFile = await _picker.pickImage(
      source: ImageSource.camera,
      requestFullMetadata: false,
    );
    if (capturedFile == null) {
      return null;
    }
    return _persistPhoto(capturedFile);
  }

  /// Android, fotoğraf seçimi sırasında uygulamayı kapatmışsa
  /// kaybolan seçimi kurtarmaya çalışır.
  Future<ImportedPhoto?> recoverLostPhoto() async {
    final LostDataResponse response = await _picker.retrieveLostData();

    if (response.isEmpty) {
      return null;
    }

    if (response.exception != null) {
      throw PhotoImportException(
        'Fotoğraf seçimi kurtarılamadı: ${response.exception}',
      );
    }

    final List<XFile>? files = response.files;

    if (files == null || files.isEmpty) {
      return null;
    }

    return _persistPhoto(files.first);
  }

  Future<ImportedPhoto> _persistPhoto(XFile selectedFile) async {
    final String projectId = _uuid.v4();
    final Directory root = await projectRootDirectory();
    final Directory projectDirectory = Directory(p.join(root.path, projectId));

    await projectDirectory.create(recursive: true);

    try {
      String extension = p.extension(selectedFile.path).toLowerCase();

      // Bazı Android dosya sağlayıcıları uzantısız bir geçici dosya
      // döndürebilir.
      if (extension.isEmpty || extension.length > 6) {
        extension = '.jpg';
      }

      final String originalPath = p.join(
        projectDirectory.path,
        'original$extension',
      );

      final String previewPath = p.join(projectDirectory.path, 'preview.jpg');

      final String thumbnailPath = p.join(
        projectDirectory.path,
        'thumbnail.jpg',
      );

      final File sourceFile = File(selectedFile.path);

      if (!await sourceFile.exists()) {
        throw const PhotoImportException(
          'Seçilen fotoğraf dosyasına erişilemedi.',
        );
      }

      final File originalFile = await sourceFile.copy(originalPath);

      if (!await originalFile.exists()) {
        throw const PhotoImportException(
          'Fotoğraf uygulama klasörüne kopyalanamadı.',
        );
      }

      // Büyük fotoğraf işlemlerini ana arayüz isolate'ından ayır.
      final Map<String, Object> imageInfo =
          await compute<Map<String, String>, Map<String, Object>>(
            _createImageVariants,
            <String, String>{
              'originalPath': originalPath,
              'previewPath': previewPath,
              'thumbnailPath': thumbnailPath,
            },
          );

      return ImportedPhoto(
        projectId: projectId,
        originalPath: originalPath,
        previewPath: previewPath,
        thumbnailPath: thumbnailPath,
        originalFileName: selectedFile.name,
        width: imageInfo['width']! as int,
        height: imageInfo['height']! as int,
        importedAt: DateTime.now(),
      );
    } catch (error) {
      // İşlem yarıda kalırsa bozuk ve sahipsiz proje klasörü bırakma.
      if (await projectDirectory.exists()) {
        await projectDirectory.delete(recursive: true);
      }

      if (error is PhotoImportException) {
        rethrow;
      }

      throw PhotoImportException(
        'Fotoğraf hazırlanırken bir hata oluştu: $error',
      );
    }
  }
}

/// Bu fonksiyon compute tarafından ayrı bir isolate içinde çalıştırılır.
///
/// Özel sınıf yerine yalnızca Map kullanılması, isolate'lar arasında
/// veri aktarımını daha güvenli ve sade tutar.
Future<Map<String, Object>> _createImageVariants(
  Map<String, String> arguments,
) async {
  final String originalPath = arguments['originalPath']!;
  final String previewPath = arguments['previewPath']!;
  final String thumbnailPath = arguments['thumbnailPath']!;

  final File originalFile = File(originalPath);
  final List<int> originalBytes = await originalFile.readAsBytes();

  final img.Image? decodedImage = img.decodeImage(
    Uint8List.fromList(originalBytes),
  );

  if (decodedImage == null) {
    throw StateError('Seçilen görsel biçimi çözümlenemedi.');
  }

  // EXIF yön bilgisini görüntünün piksellerine uygula.
  final img.Image orientedImage = img.bakeOrientation(decodedImage);

  final int previewWidth = orientedImage.width > 1440
      ? 1440
      : orientedImage.width;

  final int thumbnailWidth = orientedImage.width > 360
      ? 360
      : orientedImage.width;

  final img.Image previewImage = img.copyResize(
    orientedImage,
    width: previewWidth,
    interpolation: img.Interpolation.linear,
  );

  final img.Image thumbnailImage = img.copyResize(
    orientedImage,
    width: thumbnailWidth,
    interpolation: img.Interpolation.linear,
  );

  final List<int> previewBytes = img.encodeJpg(previewImage, quality: 88);

  final List<int> thumbnailBytes = img.encodeJpg(thumbnailImage, quality: 80);

  await File(previewPath).writeAsBytes(previewBytes, flush: true);

  await File(thumbnailPath).writeAsBytes(thumbnailBytes, flush: true);

  return <String, Object>{
    'width': orientedImage.width,
    'height': orientedImage.height,
  };
}

class PhotoImportException implements Exception {
  const PhotoImportException(this.message);

  final String message;

  @override
  String toString() => message;
}
