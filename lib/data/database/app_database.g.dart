// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ProjectsTable extends Projects with TableInfo<$ProjectsTable, Project> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProjectsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originalImagePathMeta = const VerificationMeta(
    'originalImagePath',
  );
  @override
  late final GeneratedColumn<String> originalImagePath =
      GeneratedColumn<String>(
        'original_image_path',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _previewImagePathMeta = const VerificationMeta(
    'previewImagePath',
  );
  @override
  late final GeneratedColumn<String> previewImagePath = GeneratedColumn<String>(
    'preview_image_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _thumbnailImagePathMeta =
      const VerificationMeta('thumbnailImagePath');
  @override
  late final GeneratedColumn<String> thumbnailImagePath =
      GeneratedColumn<String>(
        'thumbnail_image_path',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _originalFileNameMeta = const VerificationMeta(
    'originalFileName',
  );
  @override
  late final GeneratedColumn<String> originalFileName = GeneratedColumn<String>(
    'original_file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imageWidthMeta = const VerificationMeta(
    'imageWidth',
  );
  @override
  late final GeneratedColumn<int> imageWidth = GeneratedColumn<int>(
    'image_width',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imageHeightMeta = const VerificationMeta(
    'imageHeight',
  );
  @override
  late final GeneratedColumn<int> imageHeight = GeneratedColumn<int>(
    'image_height',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recipeJsonMeta = const VerificationMeta(
    'recipeJson',
  );
  @override
  late final GeneratedColumn<String> recipeJson = GeneratedColumn<String>(
    'recipe_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastOpenedAtMeta = const VerificationMeta(
    'lastOpenedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastOpenedAt = GeneratedColumn<DateTime>(
    'last_opened_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastExportPathMeta = const VerificationMeta(
    'lastExportPath',
  );
  @override
  late final GeneratedColumn<String> lastExportPath = GeneratedColumn<String>(
    'last_export_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastExportedAtMeta = const VerificationMeta(
    'lastExportedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastExportedAt =
      GeneratedColumn<DateTime>(
        'last_exported_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastExportFormatMeta = const VerificationMeta(
    'lastExportFormat',
  );
  @override
  late final GeneratedColumn<String> lastExportFormat = GeneratedColumn<String>(
    'last_export_format',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastExportWidthMeta = const VerificationMeta(
    'lastExportWidth',
  );
  @override
  late final GeneratedColumn<int> lastExportWidth = GeneratedColumn<int>(
    'last_export_width',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastExportHeightMeta = const VerificationMeta(
    'lastExportHeight',
  );
  @override
  late final GeneratedColumn<int> lastExportHeight = GeneratedColumn<int>(
    'last_export_height',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    originalImagePath,
    previewImagePath,
    thumbnailImagePath,
    originalFileName,
    imageWidth,
    imageHeight,
    recipeJson,
    createdAt,
    updatedAt,
    lastOpenedAt,
    lastExportPath,
    lastExportedAt,
    lastExportFormat,
    lastExportWidth,
    lastExportHeight,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'projects';
  @override
  VerificationContext validateIntegrity(
    Insertable<Project> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('original_image_path')) {
      context.handle(
        _originalImagePathMeta,
        originalImagePath.isAcceptableOrUnknown(
          data['original_image_path']!,
          _originalImagePathMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originalImagePathMeta);
    }
    if (data.containsKey('preview_image_path')) {
      context.handle(
        _previewImagePathMeta,
        previewImagePath.isAcceptableOrUnknown(
          data['preview_image_path']!,
          _previewImagePathMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_previewImagePathMeta);
    }
    if (data.containsKey('thumbnail_image_path')) {
      context.handle(
        _thumbnailImagePathMeta,
        thumbnailImagePath.isAcceptableOrUnknown(
          data['thumbnail_image_path']!,
          _thumbnailImagePathMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_thumbnailImagePathMeta);
    }
    if (data.containsKey('original_file_name')) {
      context.handle(
        _originalFileNameMeta,
        originalFileName.isAcceptableOrUnknown(
          data['original_file_name']!,
          _originalFileNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originalFileNameMeta);
    }
    if (data.containsKey('image_width')) {
      context.handle(
        _imageWidthMeta,
        imageWidth.isAcceptableOrUnknown(data['image_width']!, _imageWidthMeta),
      );
    } else if (isInserting) {
      context.missing(_imageWidthMeta);
    }
    if (data.containsKey('image_height')) {
      context.handle(
        _imageHeightMeta,
        imageHeight.isAcceptableOrUnknown(
          data['image_height']!,
          _imageHeightMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_imageHeightMeta);
    }
    if (data.containsKey('recipe_json')) {
      context.handle(
        _recipeJsonMeta,
        recipeJson.isAcceptableOrUnknown(data['recipe_json']!, _recipeJsonMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('last_opened_at')) {
      context.handle(
        _lastOpenedAtMeta,
        lastOpenedAt.isAcceptableOrUnknown(
          data['last_opened_at']!,
          _lastOpenedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastOpenedAtMeta);
    }
    if (data.containsKey('last_export_path')) {
      context.handle(
        _lastExportPathMeta,
        lastExportPath.isAcceptableOrUnknown(
          data['last_export_path']!,
          _lastExportPathMeta,
        ),
      );
    }
    if (data.containsKey('last_exported_at')) {
      context.handle(
        _lastExportedAtMeta,
        lastExportedAt.isAcceptableOrUnknown(
          data['last_exported_at']!,
          _lastExportedAtMeta,
        ),
      );
    }
    if (data.containsKey('last_export_format')) {
      context.handle(
        _lastExportFormatMeta,
        lastExportFormat.isAcceptableOrUnknown(
          data['last_export_format']!,
          _lastExportFormatMeta,
        ),
      );
    }
    if (data.containsKey('last_export_width')) {
      context.handle(
        _lastExportWidthMeta,
        lastExportWidth.isAcceptableOrUnknown(
          data['last_export_width']!,
          _lastExportWidthMeta,
        ),
      );
    }
    if (data.containsKey('last_export_height')) {
      context.handle(
        _lastExportHeightMeta,
        lastExportHeight.isAcceptableOrUnknown(
          data['last_export_height']!,
          _lastExportHeightMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Project map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Project(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      originalImagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_image_path'],
      )!,
      previewImagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preview_image_path'],
      )!,
      thumbnailImagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thumbnail_image_path'],
      )!,
      originalFileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_file_name'],
      )!,
      imageWidth: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}image_width'],
      )!,
      imageHeight: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}image_height'],
      )!,
      recipeJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recipe_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      lastOpenedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_opened_at'],
      )!,
      lastExportPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_export_path'],
      ),
      lastExportedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_exported_at'],
      ),
      lastExportFormat: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_export_format'],
      ),
      lastExportWidth: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_export_width'],
      ),
      lastExportHeight: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_export_height'],
      ),
    );
  }

  @override
  $ProjectsTable createAlias(String alias) {
    return $ProjectsTable(attachedDatabase, alias);
  }
}

class Project extends DataClass implements Insertable<Project> {
  /// Fotoğraf içe aktarılırken üretilen UUID.
  final String id;

  /// Taslak listesinde gösterilecek proje adı.
  final String title;

  /// Değiştirilmeden saklanan kaynak fotoğraf.
  final String originalImagePath;

  /// Editör ekranında kullanılacak küçültülmüş fotoğraf.
  final String previewImagePath;

  /// Taslak listesinde kullanılacak küçük görsel.
  final String thumbnailImagePath;

  /// Kullanıcının seçtiği dosyanın ilk adı.
  final String originalFileName;

  /// Orijinal görüntünün yön düzeltmesi sonrası genişliği.
  final int imageWidth;

  /// Orijinal görüntünün yön düzeltmesi sonrası yüksekliği.
  final int imageHeight;

  /// Parlaklık, kontrast, preset gibi düzenleme ayarları.
  ///
  /// EditRecipe modelini oluşturduğumuzda bu alanda JSON
  /// olarak saklayacağız.
  final String recipeJson;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime lastOpenedAt;
  final String? lastExportPath;
  final DateTime? lastExportedAt;
  final String? lastExportFormat;
  final int? lastExportWidth;
  final int? lastExportHeight;
  const Project({
    required this.id,
    required this.title,
    required this.originalImagePath,
    required this.previewImagePath,
    required this.thumbnailImagePath,
    required this.originalFileName,
    required this.imageWidth,
    required this.imageHeight,
    required this.recipeJson,
    required this.createdAt,
    required this.updatedAt,
    required this.lastOpenedAt,
    this.lastExportPath,
    this.lastExportedAt,
    this.lastExportFormat,
    this.lastExportWidth,
    this.lastExportHeight,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['original_image_path'] = Variable<String>(originalImagePath);
    map['preview_image_path'] = Variable<String>(previewImagePath);
    map['thumbnail_image_path'] = Variable<String>(thumbnailImagePath);
    map['original_file_name'] = Variable<String>(originalFileName);
    map['image_width'] = Variable<int>(imageWidth);
    map['image_height'] = Variable<int>(imageHeight);
    map['recipe_json'] = Variable<String>(recipeJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['last_opened_at'] = Variable<DateTime>(lastOpenedAt);
    if (!nullToAbsent || lastExportPath != null) {
      map['last_export_path'] = Variable<String>(lastExportPath);
    }
    if (!nullToAbsent || lastExportedAt != null) {
      map['last_exported_at'] = Variable<DateTime>(lastExportedAt);
    }
    if (!nullToAbsent || lastExportFormat != null) {
      map['last_export_format'] = Variable<String>(lastExportFormat);
    }
    if (!nullToAbsent || lastExportWidth != null) {
      map['last_export_width'] = Variable<int>(lastExportWidth);
    }
    if (!nullToAbsent || lastExportHeight != null) {
      map['last_export_height'] = Variable<int>(lastExportHeight);
    }
    return map;
  }

  ProjectsCompanion toCompanion(bool nullToAbsent) {
    return ProjectsCompanion(
      id: Value(id),
      title: Value(title),
      originalImagePath: Value(originalImagePath),
      previewImagePath: Value(previewImagePath),
      thumbnailImagePath: Value(thumbnailImagePath),
      originalFileName: Value(originalFileName),
      imageWidth: Value(imageWidth),
      imageHeight: Value(imageHeight),
      recipeJson: Value(recipeJson),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      lastOpenedAt: Value(lastOpenedAt),
      lastExportPath: lastExportPath == null && nullToAbsent
          ? const Value.absent()
          : Value(lastExportPath),
      lastExportedAt: lastExportedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastExportedAt),
      lastExportFormat: lastExportFormat == null && nullToAbsent
          ? const Value.absent()
          : Value(lastExportFormat),
      lastExportWidth: lastExportWidth == null && nullToAbsent
          ? const Value.absent()
          : Value(lastExportWidth),
      lastExportHeight: lastExportHeight == null && nullToAbsent
          ? const Value.absent()
          : Value(lastExportHeight),
    );
  }

  factory Project.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Project(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      originalImagePath: serializer.fromJson<String>(json['originalImagePath']),
      previewImagePath: serializer.fromJson<String>(json['previewImagePath']),
      thumbnailImagePath: serializer.fromJson<String>(
        json['thumbnailImagePath'],
      ),
      originalFileName: serializer.fromJson<String>(json['originalFileName']),
      imageWidth: serializer.fromJson<int>(json['imageWidth']),
      imageHeight: serializer.fromJson<int>(json['imageHeight']),
      recipeJson: serializer.fromJson<String>(json['recipeJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      lastOpenedAt: serializer.fromJson<DateTime>(json['lastOpenedAt']),
      lastExportPath: serializer.fromJson<String?>(json['lastExportPath']),
      lastExportedAt: serializer.fromJson<DateTime?>(json['lastExportedAt']),
      lastExportFormat: serializer.fromJson<String?>(json['lastExportFormat']),
      lastExportWidth: serializer.fromJson<int?>(json['lastExportWidth']),
      lastExportHeight: serializer.fromJson<int?>(json['lastExportHeight']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'originalImagePath': serializer.toJson<String>(originalImagePath),
      'previewImagePath': serializer.toJson<String>(previewImagePath),
      'thumbnailImagePath': serializer.toJson<String>(thumbnailImagePath),
      'originalFileName': serializer.toJson<String>(originalFileName),
      'imageWidth': serializer.toJson<int>(imageWidth),
      'imageHeight': serializer.toJson<int>(imageHeight),
      'recipeJson': serializer.toJson<String>(recipeJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'lastOpenedAt': serializer.toJson<DateTime>(lastOpenedAt),
      'lastExportPath': serializer.toJson<String?>(lastExportPath),
      'lastExportedAt': serializer.toJson<DateTime?>(lastExportedAt),
      'lastExportFormat': serializer.toJson<String?>(lastExportFormat),
      'lastExportWidth': serializer.toJson<int?>(lastExportWidth),
      'lastExportHeight': serializer.toJson<int?>(lastExportHeight),
    };
  }

  Project copyWith({
    String? id,
    String? title,
    String? originalImagePath,
    String? previewImagePath,
    String? thumbnailImagePath,
    String? originalFileName,
    int? imageWidth,
    int? imageHeight,
    String? recipeJson,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastOpenedAt,
    Value<String?> lastExportPath = const Value.absent(),
    Value<DateTime?> lastExportedAt = const Value.absent(),
    Value<String?> lastExportFormat = const Value.absent(),
    Value<int?> lastExportWidth = const Value.absent(),
    Value<int?> lastExportHeight = const Value.absent(),
  }) => Project(
    id: id ?? this.id,
    title: title ?? this.title,
    originalImagePath: originalImagePath ?? this.originalImagePath,
    previewImagePath: previewImagePath ?? this.previewImagePath,
    thumbnailImagePath: thumbnailImagePath ?? this.thumbnailImagePath,
    originalFileName: originalFileName ?? this.originalFileName,
    imageWidth: imageWidth ?? this.imageWidth,
    imageHeight: imageHeight ?? this.imageHeight,
    recipeJson: recipeJson ?? this.recipeJson,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    lastOpenedAt: lastOpenedAt ?? this.lastOpenedAt,
    lastExportPath: lastExportPath.present
        ? lastExportPath.value
        : this.lastExportPath,
    lastExportedAt: lastExportedAt.present
        ? lastExportedAt.value
        : this.lastExportedAt,
    lastExportFormat: lastExportFormat.present
        ? lastExportFormat.value
        : this.lastExportFormat,
    lastExportWidth: lastExportWidth.present
        ? lastExportWidth.value
        : this.lastExportWidth,
    lastExportHeight: lastExportHeight.present
        ? lastExportHeight.value
        : this.lastExportHeight,
  );
  Project copyWithCompanion(ProjectsCompanion data) {
    return Project(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      originalImagePath: data.originalImagePath.present
          ? data.originalImagePath.value
          : this.originalImagePath,
      previewImagePath: data.previewImagePath.present
          ? data.previewImagePath.value
          : this.previewImagePath,
      thumbnailImagePath: data.thumbnailImagePath.present
          ? data.thumbnailImagePath.value
          : this.thumbnailImagePath,
      originalFileName: data.originalFileName.present
          ? data.originalFileName.value
          : this.originalFileName,
      imageWidth: data.imageWidth.present
          ? data.imageWidth.value
          : this.imageWidth,
      imageHeight: data.imageHeight.present
          ? data.imageHeight.value
          : this.imageHeight,
      recipeJson: data.recipeJson.present
          ? data.recipeJson.value
          : this.recipeJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      lastOpenedAt: data.lastOpenedAt.present
          ? data.lastOpenedAt.value
          : this.lastOpenedAt,
      lastExportPath: data.lastExportPath.present
          ? data.lastExportPath.value
          : this.lastExportPath,
      lastExportedAt: data.lastExportedAt.present
          ? data.lastExportedAt.value
          : this.lastExportedAt,
      lastExportFormat: data.lastExportFormat.present
          ? data.lastExportFormat.value
          : this.lastExportFormat,
      lastExportWidth: data.lastExportWidth.present
          ? data.lastExportWidth.value
          : this.lastExportWidth,
      lastExportHeight: data.lastExportHeight.present
          ? data.lastExportHeight.value
          : this.lastExportHeight,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Project(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('originalImagePath: $originalImagePath, ')
          ..write('previewImagePath: $previewImagePath, ')
          ..write('thumbnailImagePath: $thumbnailImagePath, ')
          ..write('originalFileName: $originalFileName, ')
          ..write('imageWidth: $imageWidth, ')
          ..write('imageHeight: $imageHeight, ')
          ..write('recipeJson: $recipeJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('lastOpenedAt: $lastOpenedAt, ')
          ..write('lastExportPath: $lastExportPath, ')
          ..write('lastExportedAt: $lastExportedAt, ')
          ..write('lastExportFormat: $lastExportFormat, ')
          ..write('lastExportWidth: $lastExportWidth, ')
          ..write('lastExportHeight: $lastExportHeight')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    originalImagePath,
    previewImagePath,
    thumbnailImagePath,
    originalFileName,
    imageWidth,
    imageHeight,
    recipeJson,
    createdAt,
    updatedAt,
    lastOpenedAt,
    lastExportPath,
    lastExportedAt,
    lastExportFormat,
    lastExportWidth,
    lastExportHeight,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Project &&
          other.id == this.id &&
          other.title == this.title &&
          other.originalImagePath == this.originalImagePath &&
          other.previewImagePath == this.previewImagePath &&
          other.thumbnailImagePath == this.thumbnailImagePath &&
          other.originalFileName == this.originalFileName &&
          other.imageWidth == this.imageWidth &&
          other.imageHeight == this.imageHeight &&
          other.recipeJson == this.recipeJson &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.lastOpenedAt == this.lastOpenedAt &&
          other.lastExportPath == this.lastExportPath &&
          other.lastExportedAt == this.lastExportedAt &&
          other.lastExportFormat == this.lastExportFormat &&
          other.lastExportWidth == this.lastExportWidth &&
          other.lastExportHeight == this.lastExportHeight);
}

class ProjectsCompanion extends UpdateCompanion<Project> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> originalImagePath;
  final Value<String> previewImagePath;
  final Value<String> thumbnailImagePath;
  final Value<String> originalFileName;
  final Value<int> imageWidth;
  final Value<int> imageHeight;
  final Value<String> recipeJson;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime> lastOpenedAt;
  final Value<String?> lastExportPath;
  final Value<DateTime?> lastExportedAt;
  final Value<String?> lastExportFormat;
  final Value<int?> lastExportWidth;
  final Value<int?> lastExportHeight;
  final Value<int> rowid;
  const ProjectsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.originalImagePath = const Value.absent(),
    this.previewImagePath = const Value.absent(),
    this.thumbnailImagePath = const Value.absent(),
    this.originalFileName = const Value.absent(),
    this.imageWidth = const Value.absent(),
    this.imageHeight = const Value.absent(),
    this.recipeJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.lastOpenedAt = const Value.absent(),
    this.lastExportPath = const Value.absent(),
    this.lastExportedAt = const Value.absent(),
    this.lastExportFormat = const Value.absent(),
    this.lastExportWidth = const Value.absent(),
    this.lastExportHeight = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProjectsCompanion.insert({
    required String id,
    required String title,
    required String originalImagePath,
    required String previewImagePath,
    required String thumbnailImagePath,
    required String originalFileName,
    required int imageWidth,
    required int imageHeight,
    this.recipeJson = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    required DateTime lastOpenedAt,
    this.lastExportPath = const Value.absent(),
    this.lastExportedAt = const Value.absent(),
    this.lastExportFormat = const Value.absent(),
    this.lastExportWidth = const Value.absent(),
    this.lastExportHeight = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       originalImagePath = Value(originalImagePath),
       previewImagePath = Value(previewImagePath),
       thumbnailImagePath = Value(thumbnailImagePath),
       originalFileName = Value(originalFileName),
       imageWidth = Value(imageWidth),
       imageHeight = Value(imageHeight),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       lastOpenedAt = Value(lastOpenedAt);
  static Insertable<Project> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? originalImagePath,
    Expression<String>? previewImagePath,
    Expression<String>? thumbnailImagePath,
    Expression<String>? originalFileName,
    Expression<int>? imageWidth,
    Expression<int>? imageHeight,
    Expression<String>? recipeJson,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? lastOpenedAt,
    Expression<String>? lastExportPath,
    Expression<DateTime>? lastExportedAt,
    Expression<String>? lastExportFormat,
    Expression<int>? lastExportWidth,
    Expression<int>? lastExportHeight,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (originalImagePath != null) 'original_image_path': originalImagePath,
      if (previewImagePath != null) 'preview_image_path': previewImagePath,
      if (thumbnailImagePath != null)
        'thumbnail_image_path': thumbnailImagePath,
      if (originalFileName != null) 'original_file_name': originalFileName,
      if (imageWidth != null) 'image_width': imageWidth,
      if (imageHeight != null) 'image_height': imageHeight,
      if (recipeJson != null) 'recipe_json': recipeJson,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (lastOpenedAt != null) 'last_opened_at': lastOpenedAt,
      if (lastExportPath != null) 'last_export_path': lastExportPath,
      if (lastExportedAt != null) 'last_exported_at': lastExportedAt,
      if (lastExportFormat != null) 'last_export_format': lastExportFormat,
      if (lastExportWidth != null) 'last_export_width': lastExportWidth,
      if (lastExportHeight != null) 'last_export_height': lastExportHeight,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProjectsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? originalImagePath,
    Value<String>? previewImagePath,
    Value<String>? thumbnailImagePath,
    Value<String>? originalFileName,
    Value<int>? imageWidth,
    Value<int>? imageHeight,
    Value<String>? recipeJson,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime>? lastOpenedAt,
    Value<String?>? lastExportPath,
    Value<DateTime?>? lastExportedAt,
    Value<String?>? lastExportFormat,
    Value<int?>? lastExportWidth,
    Value<int?>? lastExportHeight,
    Value<int>? rowid,
  }) {
    return ProjectsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      originalImagePath: originalImagePath ?? this.originalImagePath,
      previewImagePath: previewImagePath ?? this.previewImagePath,
      thumbnailImagePath: thumbnailImagePath ?? this.thumbnailImagePath,
      originalFileName: originalFileName ?? this.originalFileName,
      imageWidth: imageWidth ?? this.imageWidth,
      imageHeight: imageHeight ?? this.imageHeight,
      recipeJson: recipeJson ?? this.recipeJson,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastOpenedAt: lastOpenedAt ?? this.lastOpenedAt,
      lastExportPath: lastExportPath ?? this.lastExportPath,
      lastExportedAt: lastExportedAt ?? this.lastExportedAt,
      lastExportFormat: lastExportFormat ?? this.lastExportFormat,
      lastExportWidth: lastExportWidth ?? this.lastExportWidth,
      lastExportHeight: lastExportHeight ?? this.lastExportHeight,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (originalImagePath.present) {
      map['original_image_path'] = Variable<String>(originalImagePath.value);
    }
    if (previewImagePath.present) {
      map['preview_image_path'] = Variable<String>(previewImagePath.value);
    }
    if (thumbnailImagePath.present) {
      map['thumbnail_image_path'] = Variable<String>(thumbnailImagePath.value);
    }
    if (originalFileName.present) {
      map['original_file_name'] = Variable<String>(originalFileName.value);
    }
    if (imageWidth.present) {
      map['image_width'] = Variable<int>(imageWidth.value);
    }
    if (imageHeight.present) {
      map['image_height'] = Variable<int>(imageHeight.value);
    }
    if (recipeJson.present) {
      map['recipe_json'] = Variable<String>(recipeJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (lastOpenedAt.present) {
      map['last_opened_at'] = Variable<DateTime>(lastOpenedAt.value);
    }
    if (lastExportPath.present) {
      map['last_export_path'] = Variable<String>(lastExportPath.value);
    }
    if (lastExportedAt.present) {
      map['last_exported_at'] = Variable<DateTime>(lastExportedAt.value);
    }
    if (lastExportFormat.present) {
      map['last_export_format'] = Variable<String>(lastExportFormat.value);
    }
    if (lastExportWidth.present) {
      map['last_export_width'] = Variable<int>(lastExportWidth.value);
    }
    if (lastExportHeight.present) {
      map['last_export_height'] = Variable<int>(lastExportHeight.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProjectsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('originalImagePath: $originalImagePath, ')
          ..write('previewImagePath: $previewImagePath, ')
          ..write('thumbnailImagePath: $thumbnailImagePath, ')
          ..write('originalFileName: $originalFileName, ')
          ..write('imageWidth: $imageWidth, ')
          ..write('imageHeight: $imageHeight, ')
          ..write('recipeJson: $recipeJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('lastOpenedAt: $lastOpenedAt, ')
          ..write('lastExportPath: $lastExportPath, ')
          ..write('lastExportedAt: $lastExportedAt, ')
          ..write('lastExportFormat: $lastExportFormat, ')
          ..write('lastExportWidth: $lastExportWidth, ')
          ..write('lastExportHeight: $lastExportHeight, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PresetsTable extends Presets with TableInfo<$PresetsTable, Preset> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PresetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recipeJsonMeta = const VerificationMeta(
    'recipeJson',
  );
  @override
  late final GeneratedColumn<String> recipeJson = GeneratedColumn<String>(
    'recipe_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _thumbnailPathMeta = const VerificationMeta(
    'thumbnailPath',
  );
  @override
  late final GeneratedColumn<String> thumbnailPath = GeneratedColumn<String>(
    'thumbnail_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta(
    'isFavorite',
  );
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
    'is_favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isBuiltInMeta = const VerificationMeta(
    'isBuiltIn',
  );
  @override
  late final GeneratedColumn<bool> isBuiltIn = GeneratedColumn<bool>(
    'is_built_in',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_built_in" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    recipeJson,
    thumbnailPath,
    isFavorite,
    isBuiltIn,
    createdAt,
    updatedAt,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'presets';
  @override
  VerificationContext validateIntegrity(
    Insertable<Preset> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('recipe_json')) {
      context.handle(
        _recipeJsonMeta,
        recipeJson.isAcceptableOrUnknown(data['recipe_json']!, _recipeJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_recipeJsonMeta);
    }
    if (data.containsKey('thumbnail_path')) {
      context.handle(
        _thumbnailPathMeta,
        thumbnailPath.isAcceptableOrUnknown(
          data['thumbnail_path']!,
          _thumbnailPathMeta,
        ),
      );
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
        _isFavoriteMeta,
        isFavorite.isAcceptableOrUnknown(data['is_favorite']!, _isFavoriteMeta),
      );
    }
    if (data.containsKey('is_built_in')) {
      context.handle(
        _isBuiltInMeta,
        isBuiltIn.isAcceptableOrUnknown(data['is_built_in']!, _isBuiltInMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Preset map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Preset(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      recipeJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recipe_json'],
      )!,
      thumbnailPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thumbnail_path'],
      ),
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_favorite'],
      )!,
      isBuiltIn: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_built_in'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $PresetsTable createAlias(String alias) {
    return $PresetsTable(attachedDatabase, alias);
  }
}

class Preset extends DataClass implements Insertable<Preset> {
  final String id;
  final String name;
  final String recipeJson;
  final String? thumbnailPath;
  final bool isFavorite;
  final bool isBuiltIn;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int sortOrder;
  const Preset({
    required this.id,
    required this.name,
    required this.recipeJson,
    this.thumbnailPath,
    required this.isFavorite,
    required this.isBuiltIn,
    required this.createdAt,
    required this.updatedAt,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['recipe_json'] = Variable<String>(recipeJson);
    if (!nullToAbsent || thumbnailPath != null) {
      map['thumbnail_path'] = Variable<String>(thumbnailPath);
    }
    map['is_favorite'] = Variable<bool>(isFavorite);
    map['is_built_in'] = Variable<bool>(isBuiltIn);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  PresetsCompanion toCompanion(bool nullToAbsent) {
    return PresetsCompanion(
      id: Value(id),
      name: Value(name),
      recipeJson: Value(recipeJson),
      thumbnailPath: thumbnailPath == null && nullToAbsent
          ? const Value.absent()
          : Value(thumbnailPath),
      isFavorite: Value(isFavorite),
      isBuiltIn: Value(isBuiltIn),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      sortOrder: Value(sortOrder),
    );
  }

  factory Preset.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Preset(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      recipeJson: serializer.fromJson<String>(json['recipeJson']),
      thumbnailPath: serializer.fromJson<String?>(json['thumbnailPath']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
      isBuiltIn: serializer.fromJson<bool>(json['isBuiltIn']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'recipeJson': serializer.toJson<String>(recipeJson),
      'thumbnailPath': serializer.toJson<String?>(thumbnailPath),
      'isFavorite': serializer.toJson<bool>(isFavorite),
      'isBuiltIn': serializer.toJson<bool>(isBuiltIn),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  Preset copyWith({
    String? id,
    String? name,
    String? recipeJson,
    Value<String?> thumbnailPath = const Value.absent(),
    bool? isFavorite,
    bool? isBuiltIn,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? sortOrder,
  }) => Preset(
    id: id ?? this.id,
    name: name ?? this.name,
    recipeJson: recipeJson ?? this.recipeJson,
    thumbnailPath: thumbnailPath.present
        ? thumbnailPath.value
        : this.thumbnailPath,
    isFavorite: isFavorite ?? this.isFavorite,
    isBuiltIn: isBuiltIn ?? this.isBuiltIn,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  Preset copyWithCompanion(PresetsCompanion data) {
    return Preset(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      recipeJson: data.recipeJson.present
          ? data.recipeJson.value
          : this.recipeJson,
      thumbnailPath: data.thumbnailPath.present
          ? data.thumbnailPath.value
          : this.thumbnailPath,
      isFavorite: data.isFavorite.present
          ? data.isFavorite.value
          : this.isFavorite,
      isBuiltIn: data.isBuiltIn.present ? data.isBuiltIn.value : this.isBuiltIn,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Preset(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('recipeJson: $recipeJson, ')
          ..write('thumbnailPath: $thumbnailPath, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('isBuiltIn: $isBuiltIn, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    recipeJson,
    thumbnailPath,
    isFavorite,
    isBuiltIn,
    createdAt,
    updatedAt,
    sortOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Preset &&
          other.id == this.id &&
          other.name == this.name &&
          other.recipeJson == this.recipeJson &&
          other.thumbnailPath == this.thumbnailPath &&
          other.isFavorite == this.isFavorite &&
          other.isBuiltIn == this.isBuiltIn &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.sortOrder == this.sortOrder);
}

class PresetsCompanion extends UpdateCompanion<Preset> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> recipeJson;
  final Value<String?> thumbnailPath;
  final Value<bool> isFavorite;
  final Value<bool> isBuiltIn;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const PresetsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.recipeJson = const Value.absent(),
    this.thumbnailPath = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.isBuiltIn = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PresetsCompanion.insert({
    required String id,
    required String name,
    required String recipeJson,
    this.thumbnailPath = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.isBuiltIn = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       recipeJson = Value(recipeJson),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Preset> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? recipeJson,
    Expression<String>? thumbnailPath,
    Expression<bool>? isFavorite,
    Expression<bool>? isBuiltIn,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (recipeJson != null) 'recipe_json': recipeJson,
      if (thumbnailPath != null) 'thumbnail_path': thumbnailPath,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (isBuiltIn != null) 'is_built_in': isBuiltIn,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PresetsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? recipeJson,
    Value<String?>? thumbnailPath,
    Value<bool>? isFavorite,
    Value<bool>? isBuiltIn,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return PresetsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      recipeJson: recipeJson ?? this.recipeJson,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      isFavorite: isFavorite ?? this.isFavorite,
      isBuiltIn: isBuiltIn ?? this.isBuiltIn,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (recipeJson.present) {
      map['recipe_json'] = Variable<String>(recipeJson.value);
    }
    if (thumbnailPath.present) {
      map['thumbnail_path'] = Variable<String>(thumbnailPath.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    if (isBuiltIn.present) {
      map['is_built_in'] = Variable<bool>(isBuiltIn.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PresetsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('recipeJson: $recipeJson, ')
          ..write('thumbnailPath: $thumbnailPath, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('isBuiltIn: $isBuiltIn, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ProjectsTable projects = $ProjectsTable(this);
  late final $PresetsTable presets = $PresetsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [projects, presets];
}

typedef $$ProjectsTableCreateCompanionBuilder =
    ProjectsCompanion Function({
      required String id,
      required String title,
      required String originalImagePath,
      required String previewImagePath,
      required String thumbnailImagePath,
      required String originalFileName,
      required int imageWidth,
      required int imageHeight,
      Value<String> recipeJson,
      required DateTime createdAt,
      required DateTime updatedAt,
      required DateTime lastOpenedAt,
      Value<String?> lastExportPath,
      Value<DateTime?> lastExportedAt,
      Value<String?> lastExportFormat,
      Value<int?> lastExportWidth,
      Value<int?> lastExportHeight,
      Value<int> rowid,
    });
typedef $$ProjectsTableUpdateCompanionBuilder =
    ProjectsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> originalImagePath,
      Value<String> previewImagePath,
      Value<String> thumbnailImagePath,
      Value<String> originalFileName,
      Value<int> imageWidth,
      Value<int> imageHeight,
      Value<String> recipeJson,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime> lastOpenedAt,
      Value<String?> lastExportPath,
      Value<DateTime?> lastExportedAt,
      Value<String?> lastExportFormat,
      Value<int?> lastExportWidth,
      Value<int?> lastExportHeight,
      Value<int> rowid,
    });

class $$ProjectsTableFilterComposer
    extends Composer<_$AppDatabase, $ProjectsTable> {
  $$ProjectsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalImagePath => $composableBuilder(
    column: $table.originalImagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get previewImagePath => $composableBuilder(
    column: $table.previewImagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thumbnailImagePath => $composableBuilder(
    column: $table.thumbnailImagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalFileName => $composableBuilder(
    column: $table.originalFileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get imageWidth => $composableBuilder(
    column: $table.imageWidth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get imageHeight => $composableBuilder(
    column: $table.imageHeight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recipeJson => $composableBuilder(
    column: $table.recipeJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastOpenedAt => $composableBuilder(
    column: $table.lastOpenedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastExportPath => $composableBuilder(
    column: $table.lastExportPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastExportedAt => $composableBuilder(
    column: $table.lastExportedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastExportFormat => $composableBuilder(
    column: $table.lastExportFormat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastExportWidth => $composableBuilder(
    column: $table.lastExportWidth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastExportHeight => $composableBuilder(
    column: $table.lastExportHeight,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProjectsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProjectsTable> {
  $$ProjectsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalImagePath => $composableBuilder(
    column: $table.originalImagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get previewImagePath => $composableBuilder(
    column: $table.previewImagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thumbnailImagePath => $composableBuilder(
    column: $table.thumbnailImagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalFileName => $composableBuilder(
    column: $table.originalFileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get imageWidth => $composableBuilder(
    column: $table.imageWidth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get imageHeight => $composableBuilder(
    column: $table.imageHeight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recipeJson => $composableBuilder(
    column: $table.recipeJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastOpenedAt => $composableBuilder(
    column: $table.lastOpenedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastExportPath => $composableBuilder(
    column: $table.lastExportPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastExportedAt => $composableBuilder(
    column: $table.lastExportedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastExportFormat => $composableBuilder(
    column: $table.lastExportFormat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastExportWidth => $composableBuilder(
    column: $table.lastExportWidth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastExportHeight => $composableBuilder(
    column: $table.lastExportHeight,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProjectsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProjectsTable> {
  $$ProjectsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get originalImagePath => $composableBuilder(
    column: $table.originalImagePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get previewImagePath => $composableBuilder(
    column: $table.previewImagePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get thumbnailImagePath => $composableBuilder(
    column: $table.thumbnailImagePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get originalFileName => $composableBuilder(
    column: $table.originalFileName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get imageWidth => $composableBuilder(
    column: $table.imageWidth,
    builder: (column) => column,
  );

  GeneratedColumn<int> get imageHeight => $composableBuilder(
    column: $table.imageHeight,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recipeJson => $composableBuilder(
    column: $table.recipeJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastOpenedAt => $composableBuilder(
    column: $table.lastOpenedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastExportPath => $composableBuilder(
    column: $table.lastExportPath,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastExportedAt => $composableBuilder(
    column: $table.lastExportedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastExportFormat => $composableBuilder(
    column: $table.lastExportFormat,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastExportWidth => $composableBuilder(
    column: $table.lastExportWidth,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastExportHeight => $composableBuilder(
    column: $table.lastExportHeight,
    builder: (column) => column,
  );
}

class $$ProjectsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProjectsTable,
          Project,
          $$ProjectsTableFilterComposer,
          $$ProjectsTableOrderingComposer,
          $$ProjectsTableAnnotationComposer,
          $$ProjectsTableCreateCompanionBuilder,
          $$ProjectsTableUpdateCompanionBuilder,
          (Project, BaseReferences<_$AppDatabase, $ProjectsTable, Project>),
          Project,
          PrefetchHooks Function()
        > {
  $$ProjectsTableTableManager(_$AppDatabase db, $ProjectsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProjectsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProjectsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProjectsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> originalImagePath = const Value.absent(),
                Value<String> previewImagePath = const Value.absent(),
                Value<String> thumbnailImagePath = const Value.absent(),
                Value<String> originalFileName = const Value.absent(),
                Value<int> imageWidth = const Value.absent(),
                Value<int> imageHeight = const Value.absent(),
                Value<String> recipeJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime> lastOpenedAt = const Value.absent(),
                Value<String?> lastExportPath = const Value.absent(),
                Value<DateTime?> lastExportedAt = const Value.absent(),
                Value<String?> lastExportFormat = const Value.absent(),
                Value<int?> lastExportWidth = const Value.absent(),
                Value<int?> lastExportHeight = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProjectsCompanion(
                id: id,
                title: title,
                originalImagePath: originalImagePath,
                previewImagePath: previewImagePath,
                thumbnailImagePath: thumbnailImagePath,
                originalFileName: originalFileName,
                imageWidth: imageWidth,
                imageHeight: imageHeight,
                recipeJson: recipeJson,
                createdAt: createdAt,
                updatedAt: updatedAt,
                lastOpenedAt: lastOpenedAt,
                lastExportPath: lastExportPath,
                lastExportedAt: lastExportedAt,
                lastExportFormat: lastExportFormat,
                lastExportWidth: lastExportWidth,
                lastExportHeight: lastExportHeight,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String originalImagePath,
                required String previewImagePath,
                required String thumbnailImagePath,
                required String originalFileName,
                required int imageWidth,
                required int imageHeight,
                Value<String> recipeJson = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                required DateTime lastOpenedAt,
                Value<String?> lastExportPath = const Value.absent(),
                Value<DateTime?> lastExportedAt = const Value.absent(),
                Value<String?> lastExportFormat = const Value.absent(),
                Value<int?> lastExportWidth = const Value.absent(),
                Value<int?> lastExportHeight = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProjectsCompanion.insert(
                id: id,
                title: title,
                originalImagePath: originalImagePath,
                previewImagePath: previewImagePath,
                thumbnailImagePath: thumbnailImagePath,
                originalFileName: originalFileName,
                imageWidth: imageWidth,
                imageHeight: imageHeight,
                recipeJson: recipeJson,
                createdAt: createdAt,
                updatedAt: updatedAt,
                lastOpenedAt: lastOpenedAt,
                lastExportPath: lastExportPath,
                lastExportedAt: lastExportedAt,
                lastExportFormat: lastExportFormat,
                lastExportWidth: lastExportWidth,
                lastExportHeight: lastExportHeight,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProjectsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProjectsTable,
      Project,
      $$ProjectsTableFilterComposer,
      $$ProjectsTableOrderingComposer,
      $$ProjectsTableAnnotationComposer,
      $$ProjectsTableCreateCompanionBuilder,
      $$ProjectsTableUpdateCompanionBuilder,
      (Project, BaseReferences<_$AppDatabase, $ProjectsTable, Project>),
      Project,
      PrefetchHooks Function()
    >;
typedef $$PresetsTableCreateCompanionBuilder =
    PresetsCompanion Function({
      required String id,
      required String name,
      required String recipeJson,
      Value<String?> thumbnailPath,
      Value<bool> isFavorite,
      Value<bool> isBuiltIn,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> sortOrder,
      Value<int> rowid,
    });
typedef $$PresetsTableUpdateCompanionBuilder =
    PresetsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> recipeJson,
      Value<String?> thumbnailPath,
      Value<bool> isFavorite,
      Value<bool> isBuiltIn,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> sortOrder,
      Value<int> rowid,
    });

class $$PresetsTableFilterComposer
    extends Composer<_$AppDatabase, $PresetsTable> {
  $$PresetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recipeJson => $composableBuilder(
    column: $table.recipeJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thumbnailPath => $composableBuilder(
    column: $table.thumbnailPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isBuiltIn => $composableBuilder(
    column: $table.isBuiltIn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PresetsTableOrderingComposer
    extends Composer<_$AppDatabase, $PresetsTable> {
  $$PresetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recipeJson => $composableBuilder(
    column: $table.recipeJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thumbnailPath => $composableBuilder(
    column: $table.thumbnailPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isBuiltIn => $composableBuilder(
    column: $table.isBuiltIn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PresetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PresetsTable> {
  $$PresetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get recipeJson => $composableBuilder(
    column: $table.recipeJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get thumbnailPath => $composableBuilder(
    column: $table.thumbnailPath,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isBuiltIn =>
      $composableBuilder(column: $table.isBuiltIn, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$PresetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PresetsTable,
          Preset,
          $$PresetsTableFilterComposer,
          $$PresetsTableOrderingComposer,
          $$PresetsTableAnnotationComposer,
          $$PresetsTableCreateCompanionBuilder,
          $$PresetsTableUpdateCompanionBuilder,
          (Preset, BaseReferences<_$AppDatabase, $PresetsTable, Preset>),
          Preset,
          PrefetchHooks Function()
        > {
  $$PresetsTableTableManager(_$AppDatabase db, $PresetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PresetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PresetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PresetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> recipeJson = const Value.absent(),
                Value<String?> thumbnailPath = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<bool> isBuiltIn = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PresetsCompanion(
                id: id,
                name: name,
                recipeJson: recipeJson,
                thumbnailPath: thumbnailPath,
                isFavorite: isFavorite,
                isBuiltIn: isBuiltIn,
                createdAt: createdAt,
                updatedAt: updatedAt,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String recipeJson,
                Value<String?> thumbnailPath = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<bool> isBuiltIn = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PresetsCompanion.insert(
                id: id,
                name: name,
                recipeJson: recipeJson,
                thumbnailPath: thumbnailPath,
                isFavorite: isFavorite,
                isBuiltIn: isBuiltIn,
                createdAt: createdAt,
                updatedAt: updatedAt,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PresetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PresetsTable,
      Preset,
      $$PresetsTableFilterComposer,
      $$PresetsTableOrderingComposer,
      $$PresetsTableAnnotationComposer,
      $$PresetsTableCreateCompanionBuilder,
      $$PresetsTableUpdateCompanionBuilder,
      (Preset, BaseReferences<_$AppDatabase, $PresetsTable, Preset>),
      Preset,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ProjectsTableTableManager get projects =>
      $$ProjectsTableTableManager(_db, _db.projects);
  $$PresetsTableTableManager get presets =>
      $$PresetsTableTableManager(_db, _db.presets);
}
