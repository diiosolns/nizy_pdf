// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'library_database.dart';

// ignore_for_file: type=lint
class $DocumentsTable extends Documents
    with TableInfo<$DocumentsTable, DocumentRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DocumentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sourceUriMeta = const VerificationMeta(
    'sourceUri',
  );
  @override
  late final GeneratedColumn<String> sourceUri = GeneratedColumn<String>(
    'source_uri',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _bookmarkMeta = const VerificationMeta(
    'bookmark',
  );
  @override
  late final GeneratedColumn<Uint8List> bookmark = GeneratedColumn<Uint8List>(
    'bookmark',
    aliasedName,
    true,
    type: DriftSqlType.blob,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _privateFileMeta = const VerificationMeta(
    'privateFile',
  );
  @override
  late final GeneratedColumn<String> privateFile = GeneratedColumn<String>(
    'private_file',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DocumentAccessKind, String>
  access = GeneratedColumn<String>(
    'access',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<DocumentAccessKind>($DocumentsTable.$converteraccess);
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> modifiedAt =
      GeneratedColumn<int>(
        'modified_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($DocumentsTable.$convertermodifiedAtn);
  static const VerificationMeta _pageCountMeta = const VerificationMeta(
    'pageCount',
  );
  @override
  late final GeneratedColumn<int> pageCount = GeneratedColumn<int>(
    'page_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lockedMeta = const VerificationMeta('locked');
  @override
  late final GeneratedColumn<bool> locked = GeneratedColumn<bool>(
    'locked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("locked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _fingerprintMeta = const VerificationMeta(
    'fingerprint',
  );
  @override
  late final GeneratedColumn<String> fingerprint = GeneratedColumn<String>(
    'fingerprint',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _thumbnailFileMeta = const VerificationMeta(
    'thumbnailFile',
  );
  @override
  late final GeneratedColumn<String> thumbnailFile = GeneratedColumn<String>(
    'thumbnail_file',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _missingMeta = const VerificationMeta(
    'missing',
  );
  @override
  late final GeneratedColumn<bool> missing = GeneratedColumn<bool>(
    'missing',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("missing" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> addedAt =
      GeneratedColumn<int>(
        'added_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($DocumentsTable.$converteraddedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> lastOpenedAt =
      GeneratedColumn<int>(
        'last_opened_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($DocumentsTable.$converterlastOpenedAtn);
  static const VerificationMeta _inHistoryMeta = const VerificationMeta(
    'inHistory',
  );
  @override
  late final GeneratedColumn<bool> inHistory = GeneratedColumn<bool>(
    'in_history',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("in_history" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> favouritedAt =
      GeneratedColumn<int>(
        'favourited_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($DocumentsTable.$converterfavouritedAtn);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sourceUri,
    bookmark,
    privateFile,
    access,
    displayName,
    sizeBytes,
    modifiedAt,
    pageCount,
    locked,
    fingerprint,
    thumbnailFile,
    missing,
    addedAt,
    lastOpenedAt,
    inHistory,
    favouritedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'documents';
  @override
  VerificationContext validateIntegrity(
    Insertable<DocumentRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('source_uri')) {
      context.handle(
        _sourceUriMeta,
        sourceUri.isAcceptableOrUnknown(data['source_uri']!, _sourceUriMeta),
      );
    }
    if (data.containsKey('bookmark')) {
      context.handle(
        _bookmarkMeta,
        bookmark.isAcceptableOrUnknown(data['bookmark']!, _bookmarkMeta),
      );
    }
    if (data.containsKey('private_file')) {
      context.handle(
        _privateFileMeta,
        privateFile.isAcceptableOrUnknown(
          data['private_file']!,
          _privateFileMeta,
        ),
      );
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    }
    if (data.containsKey('page_count')) {
      context.handle(
        _pageCountMeta,
        pageCount.isAcceptableOrUnknown(data['page_count']!, _pageCountMeta),
      );
    }
    if (data.containsKey('locked')) {
      context.handle(
        _lockedMeta,
        locked.isAcceptableOrUnknown(data['locked']!, _lockedMeta),
      );
    }
    if (data.containsKey('fingerprint')) {
      context.handle(
        _fingerprintMeta,
        fingerprint.isAcceptableOrUnknown(
          data['fingerprint']!,
          _fingerprintMeta,
        ),
      );
    }
    if (data.containsKey('thumbnail_file')) {
      context.handle(
        _thumbnailFileMeta,
        thumbnailFile.isAcceptableOrUnknown(
          data['thumbnail_file']!,
          _thumbnailFileMeta,
        ),
      );
    }
    if (data.containsKey('missing')) {
      context.handle(
        _missingMeta,
        missing.isAcceptableOrUnknown(data['missing']!, _missingMeta),
      );
    }
    if (data.containsKey('in_history')) {
      context.handle(
        _inHistoryMeta,
        inHistory.isAcceptableOrUnknown(data['in_history']!, _inHistoryMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DocumentRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DocumentRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sourceUri: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_uri'],
      ),
      bookmark: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}bookmark'],
      ),
      privateFile: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}private_file'],
      ),
      access: $DocumentsTable.$converteraccess.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}access'],
        )!,
      ),
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      ),
      modifiedAt: $DocumentsTable.$convertermodifiedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}modified_at'],
        ),
      ),
      pageCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_count'],
      ),
      locked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}locked'],
      )!,
      fingerprint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fingerprint'],
      ),
      thumbnailFile: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thumbnail_file'],
      ),
      missing: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}missing'],
      )!,
      addedAt: $DocumentsTable.$converteraddedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}added_at'],
        )!,
      ),
      lastOpenedAt: $DocumentsTable.$converterlastOpenedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}last_opened_at'],
        ),
      ),
      inHistory: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}in_history'],
      )!,
      favouritedAt: $DocumentsTable.$converterfavouritedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}favourited_at'],
        ),
      ),
    );
  }

  @override
  $DocumentsTable createAlias(String alias) {
    return $DocumentsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<DocumentAccessKind, String, String>
  $converteraccess = const EnumNameConverter<DocumentAccessKind>(
    DocumentAccessKind.values,
  );
  static TypeConverter<DateTime, int> $convertermodifiedAt = const _UtcMillis();
  static TypeConverter<DateTime?, int?> $convertermodifiedAtn =
      NullAwareTypeConverter.wrap($convertermodifiedAt);
  static TypeConverter<DateTime, int> $converteraddedAt = const _UtcMillis();
  static TypeConverter<DateTime, int> $converterlastOpenedAt =
      const _UtcMillis();
  static TypeConverter<DateTime?, int?> $converterlastOpenedAtn =
      NullAwareTypeConverter.wrap($converterlastOpenedAt);
  static TypeConverter<DateTime, int> $converterfavouritedAt =
      const _UtcMillis();
  static TypeConverter<DateTime?, int?> $converterfavouritedAtn =
      NullAwareTypeConverter.wrap($converterfavouritedAt);
}

class DocumentRecord extends DataClass implements Insertable<DocumentRecord> {
  final int id;

  /// Android content URI or iOS file URL.
  final String? sourceUri;

  /// iOS security-scoped bookmark.
  final Uint8List? bookmark;

  /// File name of the app's own copy. Never a full path, because the iOS
  /// container moves between installs.
  final String? privateFile;
  final DocumentAccessKind access;
  final String displayName;
  final int? sizeBytes;
  final DateTime? modifiedAt;
  final int? pageCount;

  /// Opening it needs a password.
  final bool locked;

  /// SHA-256. Calculated only when two files might be the same.
  final String? fingerprint;
  final String? thumbnailFile;

  /// The file could not be found the last time the app looked.
  final bool missing;
  final DateTime addedAt;
  final DateTime? lastOpenedAt;
  final bool inHistory;
  final DateTime? favouritedAt;
  const DocumentRecord({
    required this.id,
    this.sourceUri,
    this.bookmark,
    this.privateFile,
    required this.access,
    required this.displayName,
    this.sizeBytes,
    this.modifiedAt,
    this.pageCount,
    required this.locked,
    this.fingerprint,
    this.thumbnailFile,
    required this.missing,
    required this.addedAt,
    this.lastOpenedAt,
    required this.inHistory,
    this.favouritedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || sourceUri != null) {
      map['source_uri'] = Variable<String>(sourceUri);
    }
    if (!nullToAbsent || bookmark != null) {
      map['bookmark'] = Variable<Uint8List>(bookmark);
    }
    if (!nullToAbsent || privateFile != null) {
      map['private_file'] = Variable<String>(privateFile);
    }
    {
      map['access'] = Variable<String>(
        $DocumentsTable.$converteraccess.toSql(access),
      );
    }
    map['display_name'] = Variable<String>(displayName);
    if (!nullToAbsent || sizeBytes != null) {
      map['size_bytes'] = Variable<int>(sizeBytes);
    }
    if (!nullToAbsent || modifiedAt != null) {
      map['modified_at'] = Variable<int>(
        $DocumentsTable.$convertermodifiedAtn.toSql(modifiedAt),
      );
    }
    if (!nullToAbsent || pageCount != null) {
      map['page_count'] = Variable<int>(pageCount);
    }
    map['locked'] = Variable<bool>(locked);
    if (!nullToAbsent || fingerprint != null) {
      map['fingerprint'] = Variable<String>(fingerprint);
    }
    if (!nullToAbsent || thumbnailFile != null) {
      map['thumbnail_file'] = Variable<String>(thumbnailFile);
    }
    map['missing'] = Variable<bool>(missing);
    {
      map['added_at'] = Variable<int>(
        $DocumentsTable.$converteraddedAt.toSql(addedAt),
      );
    }
    if (!nullToAbsent || lastOpenedAt != null) {
      map['last_opened_at'] = Variable<int>(
        $DocumentsTable.$converterlastOpenedAtn.toSql(lastOpenedAt),
      );
    }
    map['in_history'] = Variable<bool>(inHistory);
    if (!nullToAbsent || favouritedAt != null) {
      map['favourited_at'] = Variable<int>(
        $DocumentsTable.$converterfavouritedAtn.toSql(favouritedAt),
      );
    }
    return map;
  }

  DocumentsCompanion toCompanion(bool nullToAbsent) {
    return DocumentsCompanion(
      id: Value(id),
      sourceUri: sourceUri == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceUri),
      bookmark: bookmark == null && nullToAbsent
          ? const Value.absent()
          : Value(bookmark),
      privateFile: privateFile == null && nullToAbsent
          ? const Value.absent()
          : Value(privateFile),
      access: Value(access),
      displayName: Value(displayName),
      sizeBytes: sizeBytes == null && nullToAbsent
          ? const Value.absent()
          : Value(sizeBytes),
      modifiedAt: modifiedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(modifiedAt),
      pageCount: pageCount == null && nullToAbsent
          ? const Value.absent()
          : Value(pageCount),
      locked: Value(locked),
      fingerprint: fingerprint == null && nullToAbsent
          ? const Value.absent()
          : Value(fingerprint),
      thumbnailFile: thumbnailFile == null && nullToAbsent
          ? const Value.absent()
          : Value(thumbnailFile),
      missing: Value(missing),
      addedAt: Value(addedAt),
      lastOpenedAt: lastOpenedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastOpenedAt),
      inHistory: Value(inHistory),
      favouritedAt: favouritedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(favouritedAt),
    );
  }

  factory DocumentRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DocumentRecord(
      id: serializer.fromJson<int>(json['id']),
      sourceUri: serializer.fromJson<String?>(json['sourceUri']),
      bookmark: serializer.fromJson<Uint8List?>(json['bookmark']),
      privateFile: serializer.fromJson<String?>(json['privateFile']),
      access: $DocumentsTable.$converteraccess.fromJson(
        serializer.fromJson<String>(json['access']),
      ),
      displayName: serializer.fromJson<String>(json['displayName']),
      sizeBytes: serializer.fromJson<int?>(json['sizeBytes']),
      modifiedAt: serializer.fromJson<DateTime?>(json['modifiedAt']),
      pageCount: serializer.fromJson<int?>(json['pageCount']),
      locked: serializer.fromJson<bool>(json['locked']),
      fingerprint: serializer.fromJson<String?>(json['fingerprint']),
      thumbnailFile: serializer.fromJson<String?>(json['thumbnailFile']),
      missing: serializer.fromJson<bool>(json['missing']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
      lastOpenedAt: serializer.fromJson<DateTime?>(json['lastOpenedAt']),
      inHistory: serializer.fromJson<bool>(json['inHistory']),
      favouritedAt: serializer.fromJson<DateTime?>(json['favouritedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sourceUri': serializer.toJson<String?>(sourceUri),
      'bookmark': serializer.toJson<Uint8List?>(bookmark),
      'privateFile': serializer.toJson<String?>(privateFile),
      'access': serializer.toJson<String>(
        $DocumentsTable.$converteraccess.toJson(access),
      ),
      'displayName': serializer.toJson<String>(displayName),
      'sizeBytes': serializer.toJson<int?>(sizeBytes),
      'modifiedAt': serializer.toJson<DateTime?>(modifiedAt),
      'pageCount': serializer.toJson<int?>(pageCount),
      'locked': serializer.toJson<bool>(locked),
      'fingerprint': serializer.toJson<String?>(fingerprint),
      'thumbnailFile': serializer.toJson<String?>(thumbnailFile),
      'missing': serializer.toJson<bool>(missing),
      'addedAt': serializer.toJson<DateTime>(addedAt),
      'lastOpenedAt': serializer.toJson<DateTime?>(lastOpenedAt),
      'inHistory': serializer.toJson<bool>(inHistory),
      'favouritedAt': serializer.toJson<DateTime?>(favouritedAt),
    };
  }

  DocumentRecord copyWith({
    int? id,
    Value<String?> sourceUri = const Value.absent(),
    Value<Uint8List?> bookmark = const Value.absent(),
    Value<String?> privateFile = const Value.absent(),
    DocumentAccessKind? access,
    String? displayName,
    Value<int?> sizeBytes = const Value.absent(),
    Value<DateTime?> modifiedAt = const Value.absent(),
    Value<int?> pageCount = const Value.absent(),
    bool? locked,
    Value<String?> fingerprint = const Value.absent(),
    Value<String?> thumbnailFile = const Value.absent(),
    bool? missing,
    DateTime? addedAt,
    Value<DateTime?> lastOpenedAt = const Value.absent(),
    bool? inHistory,
    Value<DateTime?> favouritedAt = const Value.absent(),
  }) => DocumentRecord(
    id: id ?? this.id,
    sourceUri: sourceUri.present ? sourceUri.value : this.sourceUri,
    bookmark: bookmark.present ? bookmark.value : this.bookmark,
    privateFile: privateFile.present ? privateFile.value : this.privateFile,
    access: access ?? this.access,
    displayName: displayName ?? this.displayName,
    sizeBytes: sizeBytes.present ? sizeBytes.value : this.sizeBytes,
    modifiedAt: modifiedAt.present ? modifiedAt.value : this.modifiedAt,
    pageCount: pageCount.present ? pageCount.value : this.pageCount,
    locked: locked ?? this.locked,
    fingerprint: fingerprint.present ? fingerprint.value : this.fingerprint,
    thumbnailFile: thumbnailFile.present
        ? thumbnailFile.value
        : this.thumbnailFile,
    missing: missing ?? this.missing,
    addedAt: addedAt ?? this.addedAt,
    lastOpenedAt: lastOpenedAt.present ? lastOpenedAt.value : this.lastOpenedAt,
    inHistory: inHistory ?? this.inHistory,
    favouritedAt: favouritedAt.present ? favouritedAt.value : this.favouritedAt,
  );
  DocumentRecord copyWithCompanion(DocumentsCompanion data) {
    return DocumentRecord(
      id: data.id.present ? data.id.value : this.id,
      sourceUri: data.sourceUri.present ? data.sourceUri.value : this.sourceUri,
      bookmark: data.bookmark.present ? data.bookmark.value : this.bookmark,
      privateFile: data.privateFile.present
          ? data.privateFile.value
          : this.privateFile,
      access: data.access.present ? data.access.value : this.access,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      modifiedAt: data.modifiedAt.present
          ? data.modifiedAt.value
          : this.modifiedAt,
      pageCount: data.pageCount.present ? data.pageCount.value : this.pageCount,
      locked: data.locked.present ? data.locked.value : this.locked,
      fingerprint: data.fingerprint.present
          ? data.fingerprint.value
          : this.fingerprint,
      thumbnailFile: data.thumbnailFile.present
          ? data.thumbnailFile.value
          : this.thumbnailFile,
      missing: data.missing.present ? data.missing.value : this.missing,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
      lastOpenedAt: data.lastOpenedAt.present
          ? data.lastOpenedAt.value
          : this.lastOpenedAt,
      inHistory: data.inHistory.present ? data.inHistory.value : this.inHistory,
      favouritedAt: data.favouritedAt.present
          ? data.favouritedAt.value
          : this.favouritedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DocumentRecord(')
          ..write('id: $id, ')
          ..write('sourceUri: $sourceUri, ')
          ..write('bookmark: $bookmark, ')
          ..write('privateFile: $privateFile, ')
          ..write('access: $access, ')
          ..write('displayName: $displayName, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('pageCount: $pageCount, ')
          ..write('locked: $locked, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('thumbnailFile: $thumbnailFile, ')
          ..write('missing: $missing, ')
          ..write('addedAt: $addedAt, ')
          ..write('lastOpenedAt: $lastOpenedAt, ')
          ..write('inHistory: $inHistory, ')
          ..write('favouritedAt: $favouritedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sourceUri,
    $driftBlobEquality.hash(bookmark),
    privateFile,
    access,
    displayName,
    sizeBytes,
    modifiedAt,
    pageCount,
    locked,
    fingerprint,
    thumbnailFile,
    missing,
    addedAt,
    lastOpenedAt,
    inHistory,
    favouritedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DocumentRecord &&
          other.id == this.id &&
          other.sourceUri == this.sourceUri &&
          $driftBlobEquality.equals(other.bookmark, this.bookmark) &&
          other.privateFile == this.privateFile &&
          other.access == this.access &&
          other.displayName == this.displayName &&
          other.sizeBytes == this.sizeBytes &&
          other.modifiedAt == this.modifiedAt &&
          other.pageCount == this.pageCount &&
          other.locked == this.locked &&
          other.fingerprint == this.fingerprint &&
          other.thumbnailFile == this.thumbnailFile &&
          other.missing == this.missing &&
          other.addedAt == this.addedAt &&
          other.lastOpenedAt == this.lastOpenedAt &&
          other.inHistory == this.inHistory &&
          other.favouritedAt == this.favouritedAt);
}

class DocumentsCompanion extends UpdateCompanion<DocumentRecord> {
  final Value<int> id;
  final Value<String?> sourceUri;
  final Value<Uint8List?> bookmark;
  final Value<String?> privateFile;
  final Value<DocumentAccessKind> access;
  final Value<String> displayName;
  final Value<int?> sizeBytes;
  final Value<DateTime?> modifiedAt;
  final Value<int?> pageCount;
  final Value<bool> locked;
  final Value<String?> fingerprint;
  final Value<String?> thumbnailFile;
  final Value<bool> missing;
  final Value<DateTime> addedAt;
  final Value<DateTime?> lastOpenedAt;
  final Value<bool> inHistory;
  final Value<DateTime?> favouritedAt;
  const DocumentsCompanion({
    this.id = const Value.absent(),
    this.sourceUri = const Value.absent(),
    this.bookmark = const Value.absent(),
    this.privateFile = const Value.absent(),
    this.access = const Value.absent(),
    this.displayName = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.modifiedAt = const Value.absent(),
    this.pageCount = const Value.absent(),
    this.locked = const Value.absent(),
    this.fingerprint = const Value.absent(),
    this.thumbnailFile = const Value.absent(),
    this.missing = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.lastOpenedAt = const Value.absent(),
    this.inHistory = const Value.absent(),
    this.favouritedAt = const Value.absent(),
  });
  DocumentsCompanion.insert({
    this.id = const Value.absent(),
    this.sourceUri = const Value.absent(),
    this.bookmark = const Value.absent(),
    this.privateFile = const Value.absent(),
    required DocumentAccessKind access,
    required String displayName,
    this.sizeBytes = const Value.absent(),
    this.modifiedAt = const Value.absent(),
    this.pageCount = const Value.absent(),
    this.locked = const Value.absent(),
    this.fingerprint = const Value.absent(),
    this.thumbnailFile = const Value.absent(),
    this.missing = const Value.absent(),
    required DateTime addedAt,
    this.lastOpenedAt = const Value.absent(),
    this.inHistory = const Value.absent(),
    this.favouritedAt = const Value.absent(),
  }) : access = Value(access),
       displayName = Value(displayName),
       addedAt = Value(addedAt);
  static Insertable<DocumentRecord> custom({
    Expression<int>? id,
    Expression<String>? sourceUri,
    Expression<Uint8List>? bookmark,
    Expression<String>? privateFile,
    Expression<String>? access,
    Expression<String>? displayName,
    Expression<int>? sizeBytes,
    Expression<int>? modifiedAt,
    Expression<int>? pageCount,
    Expression<bool>? locked,
    Expression<String>? fingerprint,
    Expression<String>? thumbnailFile,
    Expression<bool>? missing,
    Expression<int>? addedAt,
    Expression<int>? lastOpenedAt,
    Expression<bool>? inHistory,
    Expression<int>? favouritedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sourceUri != null) 'source_uri': sourceUri,
      if (bookmark != null) 'bookmark': bookmark,
      if (privateFile != null) 'private_file': privateFile,
      if (access != null) 'access': access,
      if (displayName != null) 'display_name': displayName,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (modifiedAt != null) 'modified_at': modifiedAt,
      if (pageCount != null) 'page_count': pageCount,
      if (locked != null) 'locked': locked,
      if (fingerprint != null) 'fingerprint': fingerprint,
      if (thumbnailFile != null) 'thumbnail_file': thumbnailFile,
      if (missing != null) 'missing': missing,
      if (addedAt != null) 'added_at': addedAt,
      if (lastOpenedAt != null) 'last_opened_at': lastOpenedAt,
      if (inHistory != null) 'in_history': inHistory,
      if (favouritedAt != null) 'favourited_at': favouritedAt,
    });
  }

  DocumentsCompanion copyWith({
    Value<int>? id,
    Value<String?>? sourceUri,
    Value<Uint8List?>? bookmark,
    Value<String?>? privateFile,
    Value<DocumentAccessKind>? access,
    Value<String>? displayName,
    Value<int?>? sizeBytes,
    Value<DateTime?>? modifiedAt,
    Value<int?>? pageCount,
    Value<bool>? locked,
    Value<String?>? fingerprint,
    Value<String?>? thumbnailFile,
    Value<bool>? missing,
    Value<DateTime>? addedAt,
    Value<DateTime?>? lastOpenedAt,
    Value<bool>? inHistory,
    Value<DateTime?>? favouritedAt,
  }) {
    return DocumentsCompanion(
      id: id ?? this.id,
      sourceUri: sourceUri ?? this.sourceUri,
      bookmark: bookmark ?? this.bookmark,
      privateFile: privateFile ?? this.privateFile,
      access: access ?? this.access,
      displayName: displayName ?? this.displayName,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      modifiedAt: modifiedAt ?? this.modifiedAt,
      pageCount: pageCount ?? this.pageCount,
      locked: locked ?? this.locked,
      fingerprint: fingerprint ?? this.fingerprint,
      thumbnailFile: thumbnailFile ?? this.thumbnailFile,
      missing: missing ?? this.missing,
      addedAt: addedAt ?? this.addedAt,
      lastOpenedAt: lastOpenedAt ?? this.lastOpenedAt,
      inHistory: inHistory ?? this.inHistory,
      favouritedAt: favouritedAt ?? this.favouritedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sourceUri.present) {
      map['source_uri'] = Variable<String>(sourceUri.value);
    }
    if (bookmark.present) {
      map['bookmark'] = Variable<Uint8List>(bookmark.value);
    }
    if (privateFile.present) {
      map['private_file'] = Variable<String>(privateFile.value);
    }
    if (access.present) {
      map['access'] = Variable<String>(
        $DocumentsTable.$converteraccess.toSql(access.value),
      );
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (modifiedAt.present) {
      map['modified_at'] = Variable<int>(
        $DocumentsTable.$convertermodifiedAtn.toSql(modifiedAt.value),
      );
    }
    if (pageCount.present) {
      map['page_count'] = Variable<int>(pageCount.value);
    }
    if (locked.present) {
      map['locked'] = Variable<bool>(locked.value);
    }
    if (fingerprint.present) {
      map['fingerprint'] = Variable<String>(fingerprint.value);
    }
    if (thumbnailFile.present) {
      map['thumbnail_file'] = Variable<String>(thumbnailFile.value);
    }
    if (missing.present) {
      map['missing'] = Variable<bool>(missing.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<int>(
        $DocumentsTable.$converteraddedAt.toSql(addedAt.value),
      );
    }
    if (lastOpenedAt.present) {
      map['last_opened_at'] = Variable<int>(
        $DocumentsTable.$converterlastOpenedAtn.toSql(lastOpenedAt.value),
      );
    }
    if (inHistory.present) {
      map['in_history'] = Variable<bool>(inHistory.value);
    }
    if (favouritedAt.present) {
      map['favourited_at'] = Variable<int>(
        $DocumentsTable.$converterfavouritedAtn.toSql(favouritedAt.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DocumentsCompanion(')
          ..write('id: $id, ')
          ..write('sourceUri: $sourceUri, ')
          ..write('bookmark: $bookmark, ')
          ..write('privateFile: $privateFile, ')
          ..write('access: $access, ')
          ..write('displayName: $displayName, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('pageCount: $pageCount, ')
          ..write('locked: $locked, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('thumbnailFile: $thumbnailFile, ')
          ..write('missing: $missing, ')
          ..write('addedAt: $addedAt, ')
          ..write('lastOpenedAt: $lastOpenedAt, ')
          ..write('inHistory: $inHistory, ')
          ..write('favouritedAt: $favouritedAt')
          ..write(')'))
        .toString();
  }
}

class $ReadingStatesTable extends ReadingStates
    with TableInfo<$ReadingStatesTable, ReadingState> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadingStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _documentIdMeta = const VerificationMeta(
    'documentId',
  );
  @override
  late final GeneratedColumn<int> documentId = GeneratedColumn<int>(
    'document_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES documents (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _pageMeta = const VerificationMeta('page');
  @override
  late final GeneratedColumn<int> page = GeneratedColumn<int>(
    'page',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<PageScrolling?, String>
  scrolling = GeneratedColumn<String>(
    'scrolling',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<PageScrolling?>($ReadingStatesTable.$converterscrollingn);
  @override
  late final GeneratedColumnWithTypeConverter<PageFit?, String> fit =
      GeneratedColumn<String>(
        'fit',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<PageFit?>($ReadingStatesTable.$converterfitn);
  static const VerificationMeta _turnsMeta = const VerificationMeta('turns');
  @override
  late final GeneratedColumn<int> turns = GeneratedColumn<int>(
    'turns',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ReadingStatesTable.$converterupdatedAt);
  @override
  List<GeneratedColumn> get $columns => [
    documentId,
    page,
    scrolling,
    fit,
    turns,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reading_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReadingState> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('document_id')) {
      context.handle(
        _documentIdMeta,
        documentId.isAcceptableOrUnknown(data['document_id']!, _documentIdMeta),
      );
    }
    if (data.containsKey('page')) {
      context.handle(
        _pageMeta,
        page.isAcceptableOrUnknown(data['page']!, _pageMeta),
      );
    } else if (isInserting) {
      context.missing(_pageMeta);
    }
    if (data.containsKey('turns')) {
      context.handle(
        _turnsMeta,
        turns.isAcceptableOrUnknown(data['turns']!, _turnsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {documentId};
  @override
  ReadingState map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadingState(
      documentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}document_id'],
      )!,
      page: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page'],
      )!,
      scrolling: $ReadingStatesTable.$converterscrollingn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}scrolling'],
        ),
      ),
      fit: $ReadingStatesTable.$converterfitn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}fit'],
        ),
      ),
      turns: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}turns'],
      )!,
      updatedAt: $ReadingStatesTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
    );
  }

  @override
  $ReadingStatesTable createAlias(String alias) {
    return $ReadingStatesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<PageScrolling, String, String> $converterscrolling =
      const EnumNameConverter<PageScrolling>(PageScrolling.values);
  static JsonTypeConverter2<PageScrolling?, String?, String?>
  $converterscrollingn = JsonTypeConverter2.asNullable($converterscrolling);
  static JsonTypeConverter2<PageFit, String, String> $converterfit =
      const EnumNameConverter<PageFit>(PageFit.values);
  static JsonTypeConverter2<PageFit?, String?, String?> $converterfitn =
      JsonTypeConverter2.asNullable($converterfit);
  static TypeConverter<DateTime, int> $converterupdatedAt = const _UtcMillis();
}

class ReadingState extends DataClass implements Insertable<ReadingState> {
  final int documentId;

  /// Counted from 1.
  final int page;

  /// Empty until the reader chooses, so that a default can still change.
  final PageScrolling? scrolling;
  final PageFit? fit;

  /// Quarter turns to the right. Only the view turns, never the file.
  final int turns;
  final DateTime updatedAt;
  const ReadingState({
    required this.documentId,
    required this.page,
    this.scrolling,
    this.fit,
    required this.turns,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['document_id'] = Variable<int>(documentId);
    map['page'] = Variable<int>(page);
    if (!nullToAbsent || scrolling != null) {
      map['scrolling'] = Variable<String>(
        $ReadingStatesTable.$converterscrollingn.toSql(scrolling),
      );
    }
    if (!nullToAbsent || fit != null) {
      map['fit'] = Variable<String>(
        $ReadingStatesTable.$converterfitn.toSql(fit),
      );
    }
    map['turns'] = Variable<int>(turns);
    {
      map['updated_at'] = Variable<int>(
        $ReadingStatesTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    return map;
  }

  ReadingStatesCompanion toCompanion(bool nullToAbsent) {
    return ReadingStatesCompanion(
      documentId: Value(documentId),
      page: Value(page),
      scrolling: scrolling == null && nullToAbsent
          ? const Value.absent()
          : Value(scrolling),
      fit: fit == null && nullToAbsent ? const Value.absent() : Value(fit),
      turns: Value(turns),
      updatedAt: Value(updatedAt),
    );
  }

  factory ReadingState.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadingState(
      documentId: serializer.fromJson<int>(json['documentId']),
      page: serializer.fromJson<int>(json['page']),
      scrolling: $ReadingStatesTable.$converterscrollingn.fromJson(
        serializer.fromJson<String?>(json['scrolling']),
      ),
      fit: $ReadingStatesTable.$converterfitn.fromJson(
        serializer.fromJson<String?>(json['fit']),
      ),
      turns: serializer.fromJson<int>(json['turns']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'documentId': serializer.toJson<int>(documentId),
      'page': serializer.toJson<int>(page),
      'scrolling': serializer.toJson<String?>(
        $ReadingStatesTable.$converterscrollingn.toJson(scrolling),
      ),
      'fit': serializer.toJson<String?>(
        $ReadingStatesTable.$converterfitn.toJson(fit),
      ),
      'turns': serializer.toJson<int>(turns),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ReadingState copyWith({
    int? documentId,
    int? page,
    Value<PageScrolling?> scrolling = const Value.absent(),
    Value<PageFit?> fit = const Value.absent(),
    int? turns,
    DateTime? updatedAt,
  }) => ReadingState(
    documentId: documentId ?? this.documentId,
    page: page ?? this.page,
    scrolling: scrolling.present ? scrolling.value : this.scrolling,
    fit: fit.present ? fit.value : this.fit,
    turns: turns ?? this.turns,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ReadingState copyWithCompanion(ReadingStatesCompanion data) {
    return ReadingState(
      documentId: data.documentId.present
          ? data.documentId.value
          : this.documentId,
      page: data.page.present ? data.page.value : this.page,
      scrolling: data.scrolling.present ? data.scrolling.value : this.scrolling,
      fit: data.fit.present ? data.fit.value : this.fit,
      turns: data.turns.present ? data.turns.value : this.turns,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadingState(')
          ..write('documentId: $documentId, ')
          ..write('page: $page, ')
          ..write('scrolling: $scrolling, ')
          ..write('fit: $fit, ')
          ..write('turns: $turns, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(documentId, page, scrolling, fit, turns, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadingState &&
          other.documentId == this.documentId &&
          other.page == this.page &&
          other.scrolling == this.scrolling &&
          other.fit == this.fit &&
          other.turns == this.turns &&
          other.updatedAt == this.updatedAt);
}

class ReadingStatesCompanion extends UpdateCompanion<ReadingState> {
  final Value<int> documentId;
  final Value<int> page;
  final Value<PageScrolling?> scrolling;
  final Value<PageFit?> fit;
  final Value<int> turns;
  final Value<DateTime> updatedAt;
  const ReadingStatesCompanion({
    this.documentId = const Value.absent(),
    this.page = const Value.absent(),
    this.scrolling = const Value.absent(),
    this.fit = const Value.absent(),
    this.turns = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ReadingStatesCompanion.insert({
    this.documentId = const Value.absent(),
    required int page,
    this.scrolling = const Value.absent(),
    this.fit = const Value.absent(),
    this.turns = const Value.absent(),
    required DateTime updatedAt,
  }) : page = Value(page),
       updatedAt = Value(updatedAt);
  static Insertable<ReadingState> custom({
    Expression<int>? documentId,
    Expression<int>? page,
    Expression<String>? scrolling,
    Expression<String>? fit,
    Expression<int>? turns,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (documentId != null) 'document_id': documentId,
      if (page != null) 'page': page,
      if (scrolling != null) 'scrolling': scrolling,
      if (fit != null) 'fit': fit,
      if (turns != null) 'turns': turns,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ReadingStatesCompanion copyWith({
    Value<int>? documentId,
    Value<int>? page,
    Value<PageScrolling?>? scrolling,
    Value<PageFit?>? fit,
    Value<int>? turns,
    Value<DateTime>? updatedAt,
  }) {
    return ReadingStatesCompanion(
      documentId: documentId ?? this.documentId,
      page: page ?? this.page,
      scrolling: scrolling ?? this.scrolling,
      fit: fit ?? this.fit,
      turns: turns ?? this.turns,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (documentId.present) {
      map['document_id'] = Variable<int>(documentId.value);
    }
    if (page.present) {
      map['page'] = Variable<int>(page.value);
    }
    if (scrolling.present) {
      map['scrolling'] = Variable<String>(
        $ReadingStatesTable.$converterscrollingn.toSql(scrolling.value),
      );
    }
    if (fit.present) {
      map['fit'] = Variable<String>(
        $ReadingStatesTable.$converterfitn.toSql(fit.value),
      );
    }
    if (turns.present) {
      map['turns'] = Variable<int>(turns.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $ReadingStatesTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadingStatesCompanion(')
          ..write('documentId: $documentId, ')
          ..write('page: $page, ')
          ..write('scrolling: $scrolling, ')
          ..write('fit: $fit, ')
          ..write('turns: $turns, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $BookmarksTable extends Bookmarks
    with TableInfo<$BookmarksTable, Bookmark> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookmarksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _documentIdMeta = const VerificationMeta(
    'documentId',
  );
  @override
  late final GeneratedColumn<int> documentId = GeneratedColumn<int>(
    'document_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES documents (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _pageMeta = const VerificationMeta('page');
  @override
  late final GeneratedColumn<int> page = GeneratedColumn<int>(
    'page',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($BookmarksTable.$convertercreatedAt);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    documentId,
    page,
    label,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bookmarks';
  @override
  VerificationContext validateIntegrity(
    Insertable<Bookmark> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('document_id')) {
      context.handle(
        _documentIdMeta,
        documentId.isAcceptableOrUnknown(data['document_id']!, _documentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_documentIdMeta);
    }
    if (data.containsKey('page')) {
      context.handle(
        _pageMeta,
        page.isAcceptableOrUnknown(data['page']!, _pageMeta),
      );
    } else if (isInserting) {
      context.missing(_pageMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {documentId, page},
  ];
  @override
  Bookmark map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Bookmark(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      documentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}document_id'],
      )!,
      page: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      ),
      createdAt: $BookmarksTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
    );
  }

  @override
  $BookmarksTable createAlias(String alias) {
    return $BookmarksTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt = const _UtcMillis();
}

class Bookmark extends DataClass implements Insertable<Bookmark> {
  final int id;
  final int documentId;

  /// Counted from 1.
  final int page;

  /// Empty until the user gives it a name.
  final String? label;
  final DateTime createdAt;
  const Bookmark({
    required this.id,
    required this.documentId,
    required this.page,
    this.label,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['document_id'] = Variable<int>(documentId);
    map['page'] = Variable<int>(page);
    if (!nullToAbsent || label != null) {
      map['label'] = Variable<String>(label);
    }
    {
      map['created_at'] = Variable<int>(
        $BookmarksTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    return map;
  }

  BookmarksCompanion toCompanion(bool nullToAbsent) {
    return BookmarksCompanion(
      id: Value(id),
      documentId: Value(documentId),
      page: Value(page),
      label: label == null && nullToAbsent
          ? const Value.absent()
          : Value(label),
      createdAt: Value(createdAt),
    );
  }

  factory Bookmark.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Bookmark(
      id: serializer.fromJson<int>(json['id']),
      documentId: serializer.fromJson<int>(json['documentId']),
      page: serializer.fromJson<int>(json['page']),
      label: serializer.fromJson<String?>(json['label']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'documentId': serializer.toJson<int>(documentId),
      'page': serializer.toJson<int>(page),
      'label': serializer.toJson<String?>(label),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Bookmark copyWith({
    int? id,
    int? documentId,
    int? page,
    Value<String?> label = const Value.absent(),
    DateTime? createdAt,
  }) => Bookmark(
    id: id ?? this.id,
    documentId: documentId ?? this.documentId,
    page: page ?? this.page,
    label: label.present ? label.value : this.label,
    createdAt: createdAt ?? this.createdAt,
  );
  Bookmark copyWithCompanion(BookmarksCompanion data) {
    return Bookmark(
      id: data.id.present ? data.id.value : this.id,
      documentId: data.documentId.present
          ? data.documentId.value
          : this.documentId,
      page: data.page.present ? data.page.value : this.page,
      label: data.label.present ? data.label.value : this.label,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Bookmark(')
          ..write('id: $id, ')
          ..write('documentId: $documentId, ')
          ..write('page: $page, ')
          ..write('label: $label, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, documentId, page, label, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Bookmark &&
          other.id == this.id &&
          other.documentId == this.documentId &&
          other.page == this.page &&
          other.label == this.label &&
          other.createdAt == this.createdAt);
}

class BookmarksCompanion extends UpdateCompanion<Bookmark> {
  final Value<int> id;
  final Value<int> documentId;
  final Value<int> page;
  final Value<String?> label;
  final Value<DateTime> createdAt;
  const BookmarksCompanion({
    this.id = const Value.absent(),
    this.documentId = const Value.absent(),
    this.page = const Value.absent(),
    this.label = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  BookmarksCompanion.insert({
    this.id = const Value.absent(),
    required int documentId,
    required int page,
    this.label = const Value.absent(),
    required DateTime createdAt,
  }) : documentId = Value(documentId),
       page = Value(page),
       createdAt = Value(createdAt);
  static Insertable<Bookmark> custom({
    Expression<int>? id,
    Expression<int>? documentId,
    Expression<int>? page,
    Expression<String>? label,
    Expression<int>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (documentId != null) 'document_id': documentId,
      if (page != null) 'page': page,
      if (label != null) 'label': label,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  BookmarksCompanion copyWith({
    Value<int>? id,
    Value<int>? documentId,
    Value<int>? page,
    Value<String?>? label,
    Value<DateTime>? createdAt,
  }) {
    return BookmarksCompanion(
      id: id ?? this.id,
      documentId: documentId ?? this.documentId,
      page: page ?? this.page,
      label: label ?? this.label,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (documentId.present) {
      map['document_id'] = Variable<int>(documentId.value);
    }
    if (page.present) {
      map['page'] = Variable<int>(page.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $BookmarksTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookmarksCompanion(')
          ..write('id: $id, ')
          ..write('documentId: $documentId, ')
          ..write('page: $page, ')
          ..write('label: $label, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $OutputsTable extends Outputs
    with TableInfo<$OutputsTable, OutputRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutputsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _documentIdMeta = const VerificationMeta(
    'documentId',
  );
  @override
  late final GeneratedColumn<int> documentId = GeneratedColumn<int>(
    'document_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES documents (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<PdfTool, String> tool =
      GeneratedColumn<String>(
        'tool',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<PdfTool>($OutputsTable.$convertertool);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($OutputsTable.$convertercreatedAt);
  @override
  List<GeneratedColumn> get $columns => [documentId, tool, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outputs';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutputRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('document_id')) {
      context.handle(
        _documentIdMeta,
        documentId.isAcceptableOrUnknown(data['document_id']!, _documentIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {documentId};
  @override
  OutputRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutputRecord(
      documentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}document_id'],
      )!,
      tool: $OutputsTable.$convertertool.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}tool'],
        )!,
      ),
      createdAt: $OutputsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
    );
  }

  @override
  $OutputsTable createAlias(String alias) {
    return $OutputsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<PdfTool, String, String> $convertertool =
      const EnumNameConverter<PdfTool>(PdfTool.values);
  static TypeConverter<DateTime, int> $convertercreatedAt = const _UtcMillis();
}

class OutputRecord extends DataClass implements Insertable<OutputRecord> {
  final int documentId;
  final PdfTool tool;
  final DateTime createdAt;
  const OutputRecord({
    required this.documentId,
    required this.tool,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['document_id'] = Variable<int>(documentId);
    {
      map['tool'] = Variable<String>($OutputsTable.$convertertool.toSql(tool));
    }
    {
      map['created_at'] = Variable<int>(
        $OutputsTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    return map;
  }

  OutputsCompanion toCompanion(bool nullToAbsent) {
    return OutputsCompanion(
      documentId: Value(documentId),
      tool: Value(tool),
      createdAt: Value(createdAt),
    );
  }

  factory OutputRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutputRecord(
      documentId: serializer.fromJson<int>(json['documentId']),
      tool: $OutputsTable.$convertertool.fromJson(
        serializer.fromJson<String>(json['tool']),
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'documentId': serializer.toJson<int>(documentId),
      'tool': serializer.toJson<String>(
        $OutputsTable.$convertertool.toJson(tool),
      ),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  OutputRecord copyWith({
    int? documentId,
    PdfTool? tool,
    DateTime? createdAt,
  }) => OutputRecord(
    documentId: documentId ?? this.documentId,
    tool: tool ?? this.tool,
    createdAt: createdAt ?? this.createdAt,
  );
  OutputRecord copyWithCompanion(OutputsCompanion data) {
    return OutputRecord(
      documentId: data.documentId.present
          ? data.documentId.value
          : this.documentId,
      tool: data.tool.present ? data.tool.value : this.tool,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutputRecord(')
          ..write('documentId: $documentId, ')
          ..write('tool: $tool, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(documentId, tool, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutputRecord &&
          other.documentId == this.documentId &&
          other.tool == this.tool &&
          other.createdAt == this.createdAt);
}

class OutputsCompanion extends UpdateCompanion<OutputRecord> {
  final Value<int> documentId;
  final Value<PdfTool> tool;
  final Value<DateTime> createdAt;
  const OutputsCompanion({
    this.documentId = const Value.absent(),
    this.tool = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  OutputsCompanion.insert({
    this.documentId = const Value.absent(),
    required PdfTool tool,
    required DateTime createdAt,
  }) : tool = Value(tool),
       createdAt = Value(createdAt);
  static Insertable<OutputRecord> custom({
    Expression<int>? documentId,
    Expression<String>? tool,
    Expression<int>? createdAt,
  }) {
    return RawValuesInsertable({
      if (documentId != null) 'document_id': documentId,
      if (tool != null) 'tool': tool,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  OutputsCompanion copyWith({
    Value<int>? documentId,
    Value<PdfTool>? tool,
    Value<DateTime>? createdAt,
  }) {
    return OutputsCompanion(
      documentId: documentId ?? this.documentId,
      tool: tool ?? this.tool,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (documentId.present) {
      map['document_id'] = Variable<int>(documentId.value);
    }
    if (tool.present) {
      map['tool'] = Variable<String>(
        $OutputsTable.$convertertool.toSql(tool.value),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $OutputsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutputsCompanion(')
          ..write('documentId: $documentId, ')
          ..write('tool: $tool, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$LibraryDatabase extends GeneratedDatabase {
  _$LibraryDatabase(QueryExecutor e) : super(e);
  $LibraryDatabaseManager get managers => $LibraryDatabaseManager(this);
  late final $DocumentsTable documents = $DocumentsTable(this);
  late final $ReadingStatesTable readingStates = $ReadingStatesTable(this);
  late final $BookmarksTable bookmarks = $BookmarksTable(this);
  late final $OutputsTable outputs = $OutputsTable(this);
  late final Index documentsSize = Index(
    'documents_size',
    'CREATE INDEX documents_size ON documents (size_bytes)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    documents,
    readingStates,
    bookmarks,
    outputs,
    documentsSize,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'documents',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('reading_states', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'documents',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('bookmarks', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'documents',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('outputs', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$DocumentsTableCreateCompanionBuilder = DocumentsCompanion Function({
  Value<int> id,
  Value<String?> sourceUri,
  Value<Uint8List?> bookmark,
  Value<String?> privateFile,
  required DocumentAccessKind access,
  required String displayName,
  Value<int?> sizeBytes,
  Value<DateTime?> modifiedAt,
  Value<int?> pageCount,
  Value<bool> locked,
  Value<String?> fingerprint,
  Value<String?> thumbnailFile,
  Value<bool> missing,
  required DateTime addedAt,
  Value<DateTime?> lastOpenedAt,
  Value<bool> inHistory,
  Value<DateTime?> favouritedAt,
});
typedef $$DocumentsTableUpdateCompanionBuilder = DocumentsCompanion Function({
  Value<int> id,
  Value<String?> sourceUri,
  Value<Uint8List?> bookmark,
  Value<String?> privateFile,
  Value<DocumentAccessKind> access,
  Value<String> displayName,
  Value<int?> sizeBytes,
  Value<DateTime?> modifiedAt,
  Value<int?> pageCount,
  Value<bool> locked,
  Value<String?> fingerprint,
  Value<String?> thumbnailFile,
  Value<bool> missing,
  Value<DateTime> addedAt,
  Value<DateTime?> lastOpenedAt,
  Value<bool> inHistory,
  Value<DateTime?> favouritedAt,
});

final class $$DocumentsTableReferences
    extends BaseReferences<_$LibraryDatabase, $DocumentsTable, DocumentRecord> {
  $$DocumentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ReadingStatesTable, List<ReadingState>>
  _readingStatesRefsTable(_$LibraryDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.readingStates,
        aliasName: 'documents__id__reading_states__document_id',
      );

  $$ReadingStatesTableProcessedTableManager get readingStatesRefs {
    final manager = $$ReadingStatesTableTableManager(
      $_db,
      $_db.readingStates,
    ).filter((f) => f.documentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_readingStatesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BookmarksTable, List<Bookmark>>
  _bookmarksRefsTable(_$LibraryDatabase db) => MultiTypedResultKey.fromTable(
    db.bookmarks,
    aliasName: 'documents__id__bookmarks__document_id',
  );

  $$BookmarksTableProcessedTableManager get bookmarksRefs {
    final manager = $$BookmarksTableTableManager(
      $_db,
      $_db.bookmarks,
    ).filter((f) => f.documentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_bookmarksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$OutputsTable, List<OutputRecord>>
  _outputsRefsTable(_$LibraryDatabase db) => MultiTypedResultKey.fromTable(
    db.outputs,
    aliasName: 'documents__id__outputs__document_id',
  );

  $$OutputsTableProcessedTableManager get outputsRefs {
    final manager = $$OutputsTableTableManager(
      $_db,
      $_db.outputs,
    ).filter((f) => f.documentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_outputsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DocumentsTableFilterComposer
    extends Composer<_$LibraryDatabase, $DocumentsTable> {
  $$DocumentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceUri => $composableBuilder(
    column: $table.sourceUri,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get bookmark => $composableBuilder(
    column: $table.bookmark,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get privateFile => $composableBuilder(
    column: $table.privateFile,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DocumentAccessKind, DocumentAccessKind, String>
  get access => $composableBuilder(
    column: $table.access,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get modifiedAt =>
      $composableBuilder(
        column: $table.modifiedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get pageCount => $composableBuilder(
    column: $table.pageCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get locked => $composableBuilder(
    column: $table.locked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thumbnailFile => $composableBuilder(
    column: $table.thumbnailFile,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get missing => $composableBuilder(
    column: $table.missing,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get addedAt =>
      $composableBuilder(
        column: $table.addedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get lastOpenedAt =>
      $composableBuilder(
        column: $table.lastOpenedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get inHistory => $composableBuilder(
    column: $table.inHistory,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get favouritedAt =>
      $composableBuilder(
        column: $table.favouritedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  Expression<bool> readingStatesRefs(
    Expression<bool> Function($$ReadingStatesTableFilterComposer f) f,
  ) {
    final $$ReadingStatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.readingStates,
      getReferencedColumn: (t) => t.documentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReadingStatesTableFilterComposer(
            $db: $db,
            $table: $db.readingStates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> bookmarksRefs(
    Expression<bool> Function($$BookmarksTableFilterComposer f) f,
  ) {
    final $$BookmarksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bookmarks,
      getReferencedColumn: (t) => t.documentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookmarksTableFilterComposer(
            $db: $db,
            $table: $db.bookmarks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> outputsRefs(
    Expression<bool> Function($$OutputsTableFilterComposer f) f,
  ) {
    final $$OutputsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outputs,
      getReferencedColumn: (t) => t.documentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutputsTableFilterComposer(
            $db: $db,
            $table: $db.outputs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DocumentsTableOrderingComposer
    extends Composer<_$LibraryDatabase, $DocumentsTable> {
  $$DocumentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceUri => $composableBuilder(
    column: $table.sourceUri,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get bookmark => $composableBuilder(
    column: $table.bookmark,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get privateFile => $composableBuilder(
    column: $table.privateFile,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get access => $composableBuilder(
    column: $table.access,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pageCount => $composableBuilder(
    column: $table.pageCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get locked => $composableBuilder(
    column: $table.locked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thumbnailFile => $composableBuilder(
    column: $table.thumbnailFile,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get missing => $composableBuilder(
    column: $table.missing,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastOpenedAt => $composableBuilder(
    column: $table.lastOpenedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get inHistory => $composableBuilder(
    column: $table.inHistory,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get favouritedAt => $composableBuilder(
    column: $table.favouritedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DocumentsTableAnnotationComposer
    extends Composer<_$LibraryDatabase, $DocumentsTable> {
  $$DocumentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sourceUri =>
      $composableBuilder(column: $table.sourceUri, builder: (column) => column);

  GeneratedColumn<Uint8List> get bookmark =>
      $composableBuilder(column: $table.bookmark, builder: (column) => column);

  GeneratedColumn<String> get privateFile => $composableBuilder(
    column: $table.privateFile,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DocumentAccessKind, String> get access =>
      $composableBuilder(column: $table.access, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, int> get modifiedAt =>
      $composableBuilder(
        column: $table.modifiedAt,
        builder: (column) => column,
      );

  GeneratedColumn<int> get pageCount =>
      $composableBuilder(column: $table.pageCount, builder: (column) => column);

  GeneratedColumn<bool> get locked =>
      $composableBuilder(column: $table.locked, builder: (column) => column);

  GeneratedColumn<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => column,
  );

  GeneratedColumn<String> get thumbnailFile => $composableBuilder(
    column: $table.thumbnailFile,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get missing =>
      $composableBuilder(column: $table.missing, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, int> get lastOpenedAt =>
      $composableBuilder(
        column: $table.lastOpenedAt,
        builder: (column) => column,
      );

  GeneratedColumn<bool> get inHistory =>
      $composableBuilder(column: $table.inHistory, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, int> get favouritedAt =>
      $composableBuilder(
        column: $table.favouritedAt,
        builder: (column) => column,
      );

  Expression<T> readingStatesRefs<T extends Object>(
    Expression<T> Function($$ReadingStatesTableAnnotationComposer a) f,
  ) {
    final $$ReadingStatesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.readingStates,
      getReferencedColumn: (t) => t.documentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReadingStatesTableAnnotationComposer(
            $db: $db,
            $table: $db.readingStates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> bookmarksRefs<T extends Object>(
    Expression<T> Function($$BookmarksTableAnnotationComposer a) f,
  ) {
    final $$BookmarksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bookmarks,
      getReferencedColumn: (t) => t.documentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookmarksTableAnnotationComposer(
            $db: $db,
            $table: $db.bookmarks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> outputsRefs<T extends Object>(
    Expression<T> Function($$OutputsTableAnnotationComposer a) f,
  ) {
    final $$OutputsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outputs,
      getReferencedColumn: (t) => t.documentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutputsTableAnnotationComposer(
            $db: $db,
            $table: $db.outputs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DocumentsTableTableManager
    extends
        RootTableManager<
          _$LibraryDatabase,
          $DocumentsTable,
          DocumentRecord,
          $$DocumentsTableFilterComposer,
          $$DocumentsTableOrderingComposer,
          $$DocumentsTableAnnotationComposer,
          $$DocumentsTableCreateCompanionBuilder,
          $$DocumentsTableUpdateCompanionBuilder,
          (DocumentRecord, $$DocumentsTableReferences),
          DocumentRecord,
          PrefetchHooks Function({
            bool readingStatesRefs,
            bool bookmarksRefs,
            bool outputsRefs,
          })
        > {
  $$DocumentsTableTableManager(_$LibraryDatabase db, $DocumentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DocumentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DocumentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DocumentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> sourceUri = const Value.absent(),
                Value<Uint8List?> bookmark = const Value.absent(),
                Value<String?> privateFile = const Value.absent(),
                Value<DocumentAccessKind> access = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<int?> sizeBytes = const Value.absent(),
                Value<DateTime?> modifiedAt = const Value.absent(),
                Value<int?> pageCount = const Value.absent(),
                Value<bool> locked = const Value.absent(),
                Value<String?> fingerprint = const Value.absent(),
                Value<String?> thumbnailFile = const Value.absent(),
                Value<bool> missing = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<DateTime?> lastOpenedAt = const Value.absent(),
                Value<bool> inHistory = const Value.absent(),
                Value<DateTime?> favouritedAt = const Value.absent(),
              }) => DocumentsCompanion(
                id: id,
                sourceUri: sourceUri,
                bookmark: bookmark,
                privateFile: privateFile,
                access: access,
                displayName: displayName,
                sizeBytes: sizeBytes,
                modifiedAt: modifiedAt,
                pageCount: pageCount,
                locked: locked,
                fingerprint: fingerprint,
                thumbnailFile: thumbnailFile,
                missing: missing,
                addedAt: addedAt,
                lastOpenedAt: lastOpenedAt,
                inHistory: inHistory,
                favouritedAt: favouritedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> sourceUri = const Value.absent(),
                Value<Uint8List?> bookmark = const Value.absent(),
                Value<String?> privateFile = const Value.absent(),
                required DocumentAccessKind access,
                required String displayName,
                Value<int?> sizeBytes = const Value.absent(),
                Value<DateTime?> modifiedAt = const Value.absent(),
                Value<int?> pageCount = const Value.absent(),
                Value<bool> locked = const Value.absent(),
                Value<String?> fingerprint = const Value.absent(),
                Value<String?> thumbnailFile = const Value.absent(),
                Value<bool> missing = const Value.absent(),
                required DateTime addedAt,
                Value<DateTime?> lastOpenedAt = const Value.absent(),
                Value<bool> inHistory = const Value.absent(),
                Value<DateTime?> favouritedAt = const Value.absent(),
              }) => DocumentsCompanion.insert(
                id: id,
                sourceUri: sourceUri,
                bookmark: bookmark,
                privateFile: privateFile,
                access: access,
                displayName: displayName,
                sizeBytes: sizeBytes,
                modifiedAt: modifiedAt,
                pageCount: pageCount,
                locked: locked,
                fingerprint: fingerprint,
                thumbnailFile: thumbnailFile,
                missing: missing,
                addedAt: addedAt,
                lastOpenedAt: lastOpenedAt,
                inHistory: inHistory,
                favouritedAt: favouritedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DocumentsTable, DocumentRecord>(table),
                  $$DocumentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                readingStatesRefs = false,
                bookmarksRefs = false,
                outputsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (readingStatesRefs) db.readingStates,
                    if (bookmarksRefs) db.bookmarks,
                    if (outputsRefs) db.outputs,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (readingStatesRefs)
                        await $_getPrefetchedDataByColumns<
                          DocumentRecord,
                          $DocumentsTable,
                          ReadingState,
                          $ReadingStatesTable
                        >(
                          currentTable: table,
                          referencedTable: $$DocumentsTableReferences
                              ._readingStatesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DocumentsTableReferences(
                                db,
                                table,
                                p0,
                              ).readingStatesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'document_id',
                          typedResults: items,
                        ),
                      if (bookmarksRefs)
                        await $_getPrefetchedDataByColumns<
                          DocumentRecord,
                          $DocumentsTable,
                          Bookmark,
                          $BookmarksTable
                        >(
                          currentTable: table,
                          referencedTable: $$DocumentsTableReferences
                              ._bookmarksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DocumentsTableReferences(
                                db,
                                table,
                                p0,
                              ).bookmarksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'document_id',
                          typedResults: items,
                        ),
                      if (outputsRefs)
                        await $_getPrefetchedDataByColumns<
                          DocumentRecord,
                          $DocumentsTable,
                          OutputRecord,
                          $OutputsTable
                        >(
                          currentTable: table,
                          referencedTable: $$DocumentsTableReferences
                              ._outputsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DocumentsTableReferences(
                                db,
                                table,
                                p0,
                              ).outputsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'document_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$DocumentsTableProcessedTableManager =
    ProcessedTableManager<
      _$LibraryDatabase,
      $DocumentsTable,
      DocumentRecord,
      $$DocumentsTableFilterComposer,
      $$DocumentsTableOrderingComposer,
      $$DocumentsTableAnnotationComposer,
      $$DocumentsTableCreateCompanionBuilder,
      $$DocumentsTableUpdateCompanionBuilder,
      (DocumentRecord, $$DocumentsTableReferences),
      DocumentRecord,
      PrefetchHooks Function({
        bool readingStatesRefs,
        bool bookmarksRefs,
        bool outputsRefs,
      })
    >;
typedef $$ReadingStatesTableCreateCompanionBuilder =
    ReadingStatesCompanion Function({
      Value<int> documentId,
      required int page,
      Value<PageScrolling?> scrolling,
      Value<PageFit?> fit,
      Value<int> turns,
      required DateTime updatedAt,
    });
typedef $$ReadingStatesTableUpdateCompanionBuilder =
    ReadingStatesCompanion Function({
      Value<int> documentId,
      Value<int> page,
      Value<PageScrolling?> scrolling,
      Value<PageFit?> fit,
      Value<int> turns,
      Value<DateTime> updatedAt,
    });

final class $$ReadingStatesTableReferences
    extends
        BaseReferences<_$LibraryDatabase, $ReadingStatesTable, ReadingState> {
  $$ReadingStatesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $DocumentsTable _documentIdTable(_$LibraryDatabase db) =>
      db.documents.createAlias('reading_states__document_id__documents__id');

  $$DocumentsTableProcessedTableManager get documentId {
    final $_column = $_itemColumn<int>('document_id')!;

    final manager = $$DocumentsTableTableManager(
      $_db,
      $_db.documents,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_documentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReadingStatesTableFilterComposer
    extends Composer<_$LibraryDatabase, $ReadingStatesTable> {
  $$ReadingStatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<PageScrolling?, PageScrolling, String>
  get scrolling => $composableBuilder(
    column: $table.scrolling,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<PageFit?, PageFit, String> get fit =>
      $composableBuilder(
        column: $table.fit,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get turns => $composableBuilder(
    column: $table.turns,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$DocumentsTableFilterComposer get documentId {
    final $$DocumentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentId,
      referencedTable: $db.documents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentsTableFilterComposer(
            $db: $db,
            $table: $db.documents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReadingStatesTableOrderingComposer
    extends Composer<_$LibraryDatabase, $ReadingStatesTable> {
  $$ReadingStatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scrolling => $composableBuilder(
    column: $table.scrolling,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fit => $composableBuilder(
    column: $table.fit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get turns => $composableBuilder(
    column: $table.turns,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$DocumentsTableOrderingComposer get documentId {
    final $$DocumentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentId,
      referencedTable: $db.documents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentsTableOrderingComposer(
            $db: $db,
            $table: $db.documents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReadingStatesTableAnnotationComposer
    extends Composer<_$LibraryDatabase, $ReadingStatesTable> {
  $$ReadingStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get page =>
      $composableBuilder(column: $table.page, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PageScrolling?, String> get scrolling =>
      $composableBuilder(column: $table.scrolling, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PageFit?, String> get fit =>
      $composableBuilder(column: $table.fit, builder: (column) => column);

  GeneratedColumn<int> get turns =>
      $composableBuilder(column: $table.turns, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$DocumentsTableAnnotationComposer get documentId {
    final $$DocumentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentId,
      referencedTable: $db.documents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentsTableAnnotationComposer(
            $db: $db,
            $table: $db.documents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReadingStatesTableTableManager
    extends
        RootTableManager<
          _$LibraryDatabase,
          $ReadingStatesTable,
          ReadingState,
          $$ReadingStatesTableFilterComposer,
          $$ReadingStatesTableOrderingComposer,
          $$ReadingStatesTableAnnotationComposer,
          $$ReadingStatesTableCreateCompanionBuilder,
          $$ReadingStatesTableUpdateCompanionBuilder,
          (ReadingState, $$ReadingStatesTableReferences),
          ReadingState,
          PrefetchHooks Function({bool documentId})
        > {
  $$ReadingStatesTableTableManager(
    _$LibraryDatabase db,
    $ReadingStatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadingStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadingStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReadingStatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> documentId = const Value.absent(),
                Value<int> page = const Value.absent(),
                Value<PageScrolling?> scrolling = const Value.absent(),
                Value<PageFit?> fit = const Value.absent(),
                Value<int> turns = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ReadingStatesCompanion(
                documentId: documentId,
                page: page,
                scrolling: scrolling,
                fit: fit,
                turns: turns,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> documentId = const Value.absent(),
                required int page,
                Value<PageScrolling?> scrolling = const Value.absent(),
                Value<PageFit?> fit = const Value.absent(),
                Value<int> turns = const Value.absent(),
                required DateTime updatedAt,
              }) => ReadingStatesCompanion.insert(
                documentId: documentId,
                page: page,
                scrolling: scrolling,
                fit: fit,
                turns: turns,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReadingStatesTable, ReadingState>(table),
                  $$ReadingStatesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({documentId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (documentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.documentId,
                        referencedTable: $$ReadingStatesTableReferences
                            ._documentIdTable(db),
                        referencedColumn: $$ReadingStatesTableReferences
                            ._documentIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ReadingStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$LibraryDatabase,
      $ReadingStatesTable,
      ReadingState,
      $$ReadingStatesTableFilterComposer,
      $$ReadingStatesTableOrderingComposer,
      $$ReadingStatesTableAnnotationComposer,
      $$ReadingStatesTableCreateCompanionBuilder,
      $$ReadingStatesTableUpdateCompanionBuilder,
      (ReadingState, $$ReadingStatesTableReferences),
      ReadingState,
      PrefetchHooks Function({bool documentId})
    >;
typedef $$BookmarksTableCreateCompanionBuilder = BookmarksCompanion Function({
  Value<int> id,
  required int documentId,
  required int page,
  Value<String?> label,
  required DateTime createdAt,
});
typedef $$BookmarksTableUpdateCompanionBuilder = BookmarksCompanion Function({
  Value<int> id,
  Value<int> documentId,
  Value<int> page,
  Value<String?> label,
  Value<DateTime> createdAt,
});

final class $$BookmarksTableReferences
    extends BaseReferences<_$LibraryDatabase, $BookmarksTable, Bookmark> {
  $$BookmarksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $DocumentsTable _documentIdTable(_$LibraryDatabase db) =>
      db.documents.createAlias('bookmarks__document_id__documents__id');

  $$DocumentsTableProcessedTableManager get documentId {
    final $_column = $_itemColumn<int>('document_id')!;

    final manager = $$DocumentsTableTableManager(
      $_db,
      $_db.documents,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_documentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BookmarksTableFilterComposer
    extends Composer<_$LibraryDatabase, $BookmarksTable> {
  $$BookmarksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$DocumentsTableFilterComposer get documentId {
    final $$DocumentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentId,
      referencedTable: $db.documents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentsTableFilterComposer(
            $db: $db,
            $table: $db.documents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BookmarksTableOrderingComposer
    extends Composer<_$LibraryDatabase, $BookmarksTable> {
  $$BookmarksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$DocumentsTableOrderingComposer get documentId {
    final $$DocumentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentId,
      referencedTable: $db.documents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentsTableOrderingComposer(
            $db: $db,
            $table: $db.documents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BookmarksTableAnnotationComposer
    extends Composer<_$LibraryDatabase, $BookmarksTable> {
  $$BookmarksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get page =>
      $composableBuilder(column: $table.page, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$DocumentsTableAnnotationComposer get documentId {
    final $$DocumentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentId,
      referencedTable: $db.documents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentsTableAnnotationComposer(
            $db: $db,
            $table: $db.documents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BookmarksTableTableManager
    extends
        RootTableManager<
          _$LibraryDatabase,
          $BookmarksTable,
          Bookmark,
          $$BookmarksTableFilterComposer,
          $$BookmarksTableOrderingComposer,
          $$BookmarksTableAnnotationComposer,
          $$BookmarksTableCreateCompanionBuilder,
          $$BookmarksTableUpdateCompanionBuilder,
          (Bookmark, $$BookmarksTableReferences),
          Bookmark,
          PrefetchHooks Function({bool documentId})
        > {
  $$BookmarksTableTableManager(_$LibraryDatabase db, $BookmarksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookmarksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookmarksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookmarksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> documentId = const Value.absent(),
                Value<int> page = const Value.absent(),
                Value<String?> label = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => BookmarksCompanion(
                id: id,
                documentId: documentId,
                page: page,
                label: label,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int documentId,
                required int page,
                Value<String?> label = const Value.absent(),
                required DateTime createdAt,
              }) => BookmarksCompanion.insert(
                id: id,
                documentId: documentId,
                page: page,
                label: label,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BookmarksTable, Bookmark>(table),
                  $$BookmarksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({documentId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (documentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.documentId,
                        referencedTable: $$BookmarksTableReferences
                            ._documentIdTable(db),
                        referencedColumn: $$BookmarksTableReferences
                            ._documentIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$BookmarksTableProcessedTableManager =
    ProcessedTableManager<
      _$LibraryDatabase,
      $BookmarksTable,
      Bookmark,
      $$BookmarksTableFilterComposer,
      $$BookmarksTableOrderingComposer,
      $$BookmarksTableAnnotationComposer,
      $$BookmarksTableCreateCompanionBuilder,
      $$BookmarksTableUpdateCompanionBuilder,
      (Bookmark, $$BookmarksTableReferences),
      Bookmark,
      PrefetchHooks Function({bool documentId})
    >;
typedef $$OutputsTableCreateCompanionBuilder = OutputsCompanion Function({
  Value<int> documentId,
  required PdfTool tool,
  required DateTime createdAt,
});
typedef $$OutputsTableUpdateCompanionBuilder = OutputsCompanion Function({
  Value<int> documentId,
  Value<PdfTool> tool,
  Value<DateTime> createdAt,
});

final class $$OutputsTableReferences
    extends BaseReferences<_$LibraryDatabase, $OutputsTable, OutputRecord> {
  $$OutputsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $DocumentsTable _documentIdTable(_$LibraryDatabase db) =>
      db.documents.createAlias('outputs__document_id__documents__id');

  $$DocumentsTableProcessedTableManager get documentId {
    final $_column = $_itemColumn<int>('document_id')!;

    final manager = $$DocumentsTableTableManager(
      $_db,
      $_db.documents,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_documentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$OutputsTableFilterComposer
    extends Composer<_$LibraryDatabase, $OutputsTable> {
  $$OutputsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<PdfTool, PdfTool, String> get tool =>
      $composableBuilder(
        column: $table.tool,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$DocumentsTableFilterComposer get documentId {
    final $$DocumentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentId,
      referencedTable: $db.documents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentsTableFilterComposer(
            $db: $db,
            $table: $db.documents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OutputsTableOrderingComposer
    extends Composer<_$LibraryDatabase, $OutputsTable> {
  $$OutputsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get tool => $composableBuilder(
    column: $table.tool,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$DocumentsTableOrderingComposer get documentId {
    final $$DocumentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentId,
      referencedTable: $db.documents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentsTableOrderingComposer(
            $db: $db,
            $table: $db.documents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OutputsTableAnnotationComposer
    extends Composer<_$LibraryDatabase, $OutputsTable> {
  $$OutputsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<PdfTool, String> get tool =>
      $composableBuilder(column: $table.tool, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$DocumentsTableAnnotationComposer get documentId {
    final $$DocumentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentId,
      referencedTable: $db.documents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentsTableAnnotationComposer(
            $db: $db,
            $table: $db.documents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OutputsTableTableManager
    extends
        RootTableManager<
          _$LibraryDatabase,
          $OutputsTable,
          OutputRecord,
          $$OutputsTableFilterComposer,
          $$OutputsTableOrderingComposer,
          $$OutputsTableAnnotationComposer,
          $$OutputsTableCreateCompanionBuilder,
          $$OutputsTableUpdateCompanionBuilder,
          (OutputRecord, $$OutputsTableReferences),
          OutputRecord,
          PrefetchHooks Function({bool documentId})
        > {
  $$OutputsTableTableManager(_$LibraryDatabase db, $OutputsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutputsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutputsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutputsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> documentId = const Value.absent(),
                Value<PdfTool> tool = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => OutputsCompanion(
                documentId: documentId,
                tool: tool,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> documentId = const Value.absent(),
                required PdfTool tool,
                required DateTime createdAt,
              }) => OutputsCompanion.insert(
                documentId: documentId,
                tool: tool,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutputsTable, OutputRecord>(table),
                  $$OutputsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({documentId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (documentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.documentId,
                        referencedTable: $$OutputsTableReferences
                            ._documentIdTable(db),
                        referencedColumn: $$OutputsTableReferences
                            ._documentIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$OutputsTableProcessedTableManager =
    ProcessedTableManager<
      _$LibraryDatabase,
      $OutputsTable,
      OutputRecord,
      $$OutputsTableFilterComposer,
      $$OutputsTableOrderingComposer,
      $$OutputsTableAnnotationComposer,
      $$OutputsTableCreateCompanionBuilder,
      $$OutputsTableUpdateCompanionBuilder,
      (OutputRecord, $$OutputsTableReferences),
      OutputRecord,
      PrefetchHooks Function({bool documentId})
    >;

class $LibraryDatabaseManager {
  final _$LibraryDatabase _db;
  $LibraryDatabaseManager(this._db);
  $$DocumentsTableTableManager get documents =>
      $$DocumentsTableTableManager(_db, _db.documents);
  $$ReadingStatesTableTableManager get readingStates =>
      $$ReadingStatesTableTableManager(_db, _db.readingStates);
  $$BookmarksTableTableManager get bookmarks =>
      $$BookmarksTableTableManager(_db, _db.bookmarks);
  $$OutputsTableTableManager get outputs =>
      $$OutputsTableTableManager(_db, _db.outputs);
}
