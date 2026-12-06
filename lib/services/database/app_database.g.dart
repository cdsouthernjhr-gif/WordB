// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $LocalCategoriesTable extends LocalCategories with TableInfo<$LocalCategoriesTable, CategoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalCategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _slugMeta = const VerificationMeta('slug');
  @override
  late final GeneratedColumn<String> slug = GeneratedColumn<String>(
    'slug',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameEnMeta = const VerificationMeta('nameEn');
  @override
  late final GeneratedColumn<String> nameEn = GeneratedColumn<String>(
    'name_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMsMeta = const VerificationMeta('nameMs');
  @override
  late final GeneratedColumn<String> nameMs = GeneratedColumn<String>(
    'name_ms',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionEnMeta = const VerificationMeta('descriptionEn');
  @override
  late final GeneratedColumn<String> descriptionEn = GeneratedColumn<String>(
    'description_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _descriptionMsMeta = const VerificationMeta('descriptionMs');
  @override
  late final GeneratedColumn<String> descriptionMs = GeneratedColumn<String>(
    'description_ms',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _aliasesJsonMeta = const VerificationMeta('aliasesJson');
  @override
  late final GeneratedColumn<String> aliasesJson = GeneratedColumn<String>(
    'aliases_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('category'),
  );
  static const VerificationMeta _languagesJsonMeta = const VerificationMeta('languagesJson');
  @override
  late final GeneratedColumn<String> languagesJson = GeneratedColumn<String>(
    'languages_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('["en","ms"]'),
  );
  static const VerificationMeta _isDefaultMeta = const VerificationMeta('isDefault');
  @override
  late final GeneratedColumn<bool> isDefault = GeneratedColumn<bool>(
    'is_default',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("is_default" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta('ownerId');
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _visibilityMeta = const VerificationMeta('visibility');
  @override
  late final GeneratedColumn<String> visibility = GeneratedColumn<String>(
    'visibility',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('private'),
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta('archived');
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("archived" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isLocalOnlyMeta = const VerificationMeta('isLocalOnly');
  @override
  late final GeneratedColumn<bool> isLocalOnly = GeneratedColumn<bool>(
    'is_local_only',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("is_local_only" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    slug,
    nameEn,
    nameMs,
    descriptionEn,
    descriptionMs,
    aliasesJson,
    icon,
    languagesJson,
    isDefault,
    ownerId,
    visibility,
    archived,
    isLocalOnly,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_categories';
  @override
  VerificationContext validateIntegrity(Insertable<CategoryRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('slug')) {
      context.handle(_slugMeta, slug.isAcceptableOrUnknown(data['slug']!, _slugMeta));
    }
    if (data.containsKey('name_en')) {
      context.handle(_nameEnMeta, nameEn.isAcceptableOrUnknown(data['name_en']!, _nameEnMeta));
    } else if (isInserting) {
      context.missing(_nameEnMeta);
    }
    if (data.containsKey('name_ms')) {
      context.handle(_nameMsMeta, nameMs.isAcceptableOrUnknown(data['name_ms']!, _nameMsMeta));
    } else if (isInserting) {
      context.missing(_nameMsMeta);
    }
    if (data.containsKey('description_en')) {
      context.handle(
        _descriptionEnMeta,
        descriptionEn.isAcceptableOrUnknown(data['description_en']!, _descriptionEnMeta),
      );
    }
    if (data.containsKey('description_ms')) {
      context.handle(
        _descriptionMsMeta,
        descriptionMs.isAcceptableOrUnknown(data['description_ms']!, _descriptionMsMeta),
      );
    }
    if (data.containsKey('aliases_json')) {
      context.handle(_aliasesJsonMeta, aliasesJson.isAcceptableOrUnknown(data['aliases_json']!, _aliasesJsonMeta));
    }
    if (data.containsKey('icon')) {
      context.handle(_iconMeta, icon.isAcceptableOrUnknown(data['icon']!, _iconMeta));
    }
    if (data.containsKey('languages_json')) {
      context.handle(
        _languagesJsonMeta,
        languagesJson.isAcceptableOrUnknown(data['languages_json']!, _languagesJsonMeta),
      );
    }
    if (data.containsKey('is_default')) {
      context.handle(_isDefaultMeta, isDefault.isAcceptableOrUnknown(data['is_default']!, _isDefaultMeta));
    }
    if (data.containsKey('owner_id')) {
      context.handle(_ownerIdMeta, ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta));
    }
    if (data.containsKey('visibility')) {
      context.handle(_visibilityMeta, visibility.isAcceptableOrUnknown(data['visibility']!, _visibilityMeta));
    }
    if (data.containsKey('archived')) {
      context.handle(_archivedMeta, archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta));
    }
    if (data.containsKey('is_local_only')) {
      context.handle(_isLocalOnlyMeta, isLocalOnly.isAcceptableOrUnknown(data['is_local_only']!, _isLocalOnlyMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CategoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoryRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      slug: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}slug']),
      nameEn: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name_en'])!,
      nameMs: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name_ms'])!,
      descriptionEn: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}description_en'])!,
      descriptionMs: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}description_ms'])!,
      aliasesJson: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}aliases_json'])!,
      icon: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}icon'])!,
      languagesJson: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}languages_json'])!,
      isDefault: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}is_default'])!,
      ownerId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}owner_id']),
      visibility: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}visibility'])!,
      archived: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}archived'])!,
      isLocalOnly: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}is_local_only'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $LocalCategoriesTable createAlias(String alias) {
    return $LocalCategoriesTable(attachedDatabase, alias);
  }
}

class CategoryRow extends DataClass implements Insertable<CategoryRow> {
  final String id;
  final String? slug;
  final String nameEn;
  final String nameMs;
  final String descriptionEn;
  final String descriptionMs;
  final String aliasesJson;
  final String icon;
  final String languagesJson;
  final bool isDefault;
  final String? ownerId;
  final String visibility;
  final bool archived;

  /// Created on this device and not (yet) stored on the server.
  final bool isLocalOnly;
  final DateTime updatedAt;
  const CategoryRow({
    required this.id,
    this.slug,
    required this.nameEn,
    required this.nameMs,
    required this.descriptionEn,
    required this.descriptionMs,
    required this.aliasesJson,
    required this.icon,
    required this.languagesJson,
    required this.isDefault,
    this.ownerId,
    required this.visibility,
    required this.archived,
    required this.isLocalOnly,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || slug != null) {
      map['slug'] = Variable<String>(slug);
    }
    map['name_en'] = Variable<String>(nameEn);
    map['name_ms'] = Variable<String>(nameMs);
    map['description_en'] = Variable<String>(descriptionEn);
    map['description_ms'] = Variable<String>(descriptionMs);
    map['aliases_json'] = Variable<String>(aliasesJson);
    map['icon'] = Variable<String>(icon);
    map['languages_json'] = Variable<String>(languagesJson);
    map['is_default'] = Variable<bool>(isDefault);
    if (!nullToAbsent || ownerId != null) {
      map['owner_id'] = Variable<String>(ownerId);
    }
    map['visibility'] = Variable<String>(visibility);
    map['archived'] = Variable<bool>(archived);
    map['is_local_only'] = Variable<bool>(isLocalOnly);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  LocalCategoriesCompanion toCompanion(bool nullToAbsent) {
    return LocalCategoriesCompanion(
      id: Value(id),
      slug: slug == null && nullToAbsent ? const Value.absent() : Value(slug),
      nameEn: Value(nameEn),
      nameMs: Value(nameMs),
      descriptionEn: Value(descriptionEn),
      descriptionMs: Value(descriptionMs),
      aliasesJson: Value(aliasesJson),
      icon: Value(icon),
      languagesJson: Value(languagesJson),
      isDefault: Value(isDefault),
      ownerId: ownerId == null && nullToAbsent ? const Value.absent() : Value(ownerId),
      visibility: Value(visibility),
      archived: Value(archived),
      isLocalOnly: Value(isLocalOnly),
      updatedAt: Value(updatedAt),
    );
  }

  factory CategoryRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoryRow(
      id: serializer.fromJson<String>(json['id']),
      slug: serializer.fromJson<String?>(json['slug']),
      nameEn: serializer.fromJson<String>(json['nameEn']),
      nameMs: serializer.fromJson<String>(json['nameMs']),
      descriptionEn: serializer.fromJson<String>(json['descriptionEn']),
      descriptionMs: serializer.fromJson<String>(json['descriptionMs']),
      aliasesJson: serializer.fromJson<String>(json['aliasesJson']),
      icon: serializer.fromJson<String>(json['icon']),
      languagesJson: serializer.fromJson<String>(json['languagesJson']),
      isDefault: serializer.fromJson<bool>(json['isDefault']),
      ownerId: serializer.fromJson<String?>(json['ownerId']),
      visibility: serializer.fromJson<String>(json['visibility']),
      archived: serializer.fromJson<bool>(json['archived']),
      isLocalOnly: serializer.fromJson<bool>(json['isLocalOnly']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'slug': serializer.toJson<String?>(slug),
      'nameEn': serializer.toJson<String>(nameEn),
      'nameMs': serializer.toJson<String>(nameMs),
      'descriptionEn': serializer.toJson<String>(descriptionEn),
      'descriptionMs': serializer.toJson<String>(descriptionMs),
      'aliasesJson': serializer.toJson<String>(aliasesJson),
      'icon': serializer.toJson<String>(icon),
      'languagesJson': serializer.toJson<String>(languagesJson),
      'isDefault': serializer.toJson<bool>(isDefault),
      'ownerId': serializer.toJson<String?>(ownerId),
      'visibility': serializer.toJson<String>(visibility),
      'archived': serializer.toJson<bool>(archived),
      'isLocalOnly': serializer.toJson<bool>(isLocalOnly),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  CategoryRow copyWith({
    String? id,
    Value<String?> slug = const Value.absent(),
    String? nameEn,
    String? nameMs,
    String? descriptionEn,
    String? descriptionMs,
    String? aliasesJson,
    String? icon,
    String? languagesJson,
    bool? isDefault,
    Value<String?> ownerId = const Value.absent(),
    String? visibility,
    bool? archived,
    bool? isLocalOnly,
    DateTime? updatedAt,
  }) => CategoryRow(
    id: id ?? this.id,
    slug: slug.present ? slug.value : this.slug,
    nameEn: nameEn ?? this.nameEn,
    nameMs: nameMs ?? this.nameMs,
    descriptionEn: descriptionEn ?? this.descriptionEn,
    descriptionMs: descriptionMs ?? this.descriptionMs,
    aliasesJson: aliasesJson ?? this.aliasesJson,
    icon: icon ?? this.icon,
    languagesJson: languagesJson ?? this.languagesJson,
    isDefault: isDefault ?? this.isDefault,
    ownerId: ownerId.present ? ownerId.value : this.ownerId,
    visibility: visibility ?? this.visibility,
    archived: archived ?? this.archived,
    isLocalOnly: isLocalOnly ?? this.isLocalOnly,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CategoryRow copyWithCompanion(LocalCategoriesCompanion data) {
    return CategoryRow(
      id: data.id.present ? data.id.value : this.id,
      slug: data.slug.present ? data.slug.value : this.slug,
      nameEn: data.nameEn.present ? data.nameEn.value : this.nameEn,
      nameMs: data.nameMs.present ? data.nameMs.value : this.nameMs,
      descriptionEn: data.descriptionEn.present ? data.descriptionEn.value : this.descriptionEn,
      descriptionMs: data.descriptionMs.present ? data.descriptionMs.value : this.descriptionMs,
      aliasesJson: data.aliasesJson.present ? data.aliasesJson.value : this.aliasesJson,
      icon: data.icon.present ? data.icon.value : this.icon,
      languagesJson: data.languagesJson.present ? data.languagesJson.value : this.languagesJson,
      isDefault: data.isDefault.present ? data.isDefault.value : this.isDefault,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      visibility: data.visibility.present ? data.visibility.value : this.visibility,
      archived: data.archived.present ? data.archived.value : this.archived,
      isLocalOnly: data.isLocalOnly.present ? data.isLocalOnly.value : this.isLocalOnly,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoryRow(')
          ..write('id: $id, ')
          ..write('slug: $slug, ')
          ..write('nameEn: $nameEn, ')
          ..write('nameMs: $nameMs, ')
          ..write('descriptionEn: $descriptionEn, ')
          ..write('descriptionMs: $descriptionMs, ')
          ..write('aliasesJson: $aliasesJson, ')
          ..write('icon: $icon, ')
          ..write('languagesJson: $languagesJson, ')
          ..write('isDefault: $isDefault, ')
          ..write('ownerId: $ownerId, ')
          ..write('visibility: $visibility, ')
          ..write('archived: $archived, ')
          ..write('isLocalOnly: $isLocalOnly, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    slug,
    nameEn,
    nameMs,
    descriptionEn,
    descriptionMs,
    aliasesJson,
    icon,
    languagesJson,
    isDefault,
    ownerId,
    visibility,
    archived,
    isLocalOnly,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoryRow &&
          other.id == this.id &&
          other.slug == this.slug &&
          other.nameEn == this.nameEn &&
          other.nameMs == this.nameMs &&
          other.descriptionEn == this.descriptionEn &&
          other.descriptionMs == this.descriptionMs &&
          other.aliasesJson == this.aliasesJson &&
          other.icon == this.icon &&
          other.languagesJson == this.languagesJson &&
          other.isDefault == this.isDefault &&
          other.ownerId == this.ownerId &&
          other.visibility == this.visibility &&
          other.archived == this.archived &&
          other.isLocalOnly == this.isLocalOnly &&
          other.updatedAt == this.updatedAt);
}

class LocalCategoriesCompanion extends UpdateCompanion<CategoryRow> {
  final Value<String> id;
  final Value<String?> slug;
  final Value<String> nameEn;
  final Value<String> nameMs;
  final Value<String> descriptionEn;
  final Value<String> descriptionMs;
  final Value<String> aliasesJson;
  final Value<String> icon;
  final Value<String> languagesJson;
  final Value<bool> isDefault;
  final Value<String?> ownerId;
  final Value<String> visibility;
  final Value<bool> archived;
  final Value<bool> isLocalOnly;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const LocalCategoriesCompanion({
    this.id = const Value.absent(),
    this.slug = const Value.absent(),
    this.nameEn = const Value.absent(),
    this.nameMs = const Value.absent(),
    this.descriptionEn = const Value.absent(),
    this.descriptionMs = const Value.absent(),
    this.aliasesJson = const Value.absent(),
    this.icon = const Value.absent(),
    this.languagesJson = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.visibility = const Value.absent(),
    this.archived = const Value.absent(),
    this.isLocalOnly = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalCategoriesCompanion.insert({
    required String id,
    this.slug = const Value.absent(),
    required String nameEn,
    required String nameMs,
    this.descriptionEn = const Value.absent(),
    this.descriptionMs = const Value.absent(),
    this.aliasesJson = const Value.absent(),
    this.icon = const Value.absent(),
    this.languagesJson = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.visibility = const Value.absent(),
    this.archived = const Value.absent(),
    this.isLocalOnly = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nameEn = Value(nameEn),
       nameMs = Value(nameMs);
  static Insertable<CategoryRow> custom({
    Expression<String>? id,
    Expression<String>? slug,
    Expression<String>? nameEn,
    Expression<String>? nameMs,
    Expression<String>? descriptionEn,
    Expression<String>? descriptionMs,
    Expression<String>? aliasesJson,
    Expression<String>? icon,
    Expression<String>? languagesJson,
    Expression<bool>? isDefault,
    Expression<String>? ownerId,
    Expression<String>? visibility,
    Expression<bool>? archived,
    Expression<bool>? isLocalOnly,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (slug != null) 'slug': slug,
      if (nameEn != null) 'name_en': nameEn,
      if (nameMs != null) 'name_ms': nameMs,
      if (descriptionEn != null) 'description_en': descriptionEn,
      if (descriptionMs != null) 'description_ms': descriptionMs,
      if (aliasesJson != null) 'aliases_json': aliasesJson,
      if (icon != null) 'icon': icon,
      if (languagesJson != null) 'languages_json': languagesJson,
      if (isDefault != null) 'is_default': isDefault,
      if (ownerId != null) 'owner_id': ownerId,
      if (visibility != null) 'visibility': visibility,
      if (archived != null) 'archived': archived,
      if (isLocalOnly != null) 'is_local_only': isLocalOnly,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalCategoriesCompanion copyWith({
    Value<String>? id,
    Value<String?>? slug,
    Value<String>? nameEn,
    Value<String>? nameMs,
    Value<String>? descriptionEn,
    Value<String>? descriptionMs,
    Value<String>? aliasesJson,
    Value<String>? icon,
    Value<String>? languagesJson,
    Value<bool>? isDefault,
    Value<String?>? ownerId,
    Value<String>? visibility,
    Value<bool>? archived,
    Value<bool>? isLocalOnly,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return LocalCategoriesCompanion(
      id: id ?? this.id,
      slug: slug ?? this.slug,
      nameEn: nameEn ?? this.nameEn,
      nameMs: nameMs ?? this.nameMs,
      descriptionEn: descriptionEn ?? this.descriptionEn,
      descriptionMs: descriptionMs ?? this.descriptionMs,
      aliasesJson: aliasesJson ?? this.aliasesJson,
      icon: icon ?? this.icon,
      languagesJson: languagesJson ?? this.languagesJson,
      isDefault: isDefault ?? this.isDefault,
      ownerId: ownerId ?? this.ownerId,
      visibility: visibility ?? this.visibility,
      archived: archived ?? this.archived,
      isLocalOnly: isLocalOnly ?? this.isLocalOnly,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (slug.present) {
      map['slug'] = Variable<String>(slug.value);
    }
    if (nameEn.present) {
      map['name_en'] = Variable<String>(nameEn.value);
    }
    if (nameMs.present) {
      map['name_ms'] = Variable<String>(nameMs.value);
    }
    if (descriptionEn.present) {
      map['description_en'] = Variable<String>(descriptionEn.value);
    }
    if (descriptionMs.present) {
      map['description_ms'] = Variable<String>(descriptionMs.value);
    }
    if (aliasesJson.present) {
      map['aliases_json'] = Variable<String>(aliasesJson.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (languagesJson.present) {
      map['languages_json'] = Variable<String>(languagesJson.value);
    }
    if (isDefault.present) {
      map['is_default'] = Variable<bool>(isDefault.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (visibility.present) {
      map['visibility'] = Variable<String>(visibility.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (isLocalOnly.present) {
      map['is_local_only'] = Variable<bool>(isLocalOnly.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalCategoriesCompanion(')
          ..write('id: $id, ')
          ..write('slug: $slug, ')
          ..write('nameEn: $nameEn, ')
          ..write('nameMs: $nameMs, ')
          ..write('descriptionEn: $descriptionEn, ')
          ..write('descriptionMs: $descriptionMs, ')
          ..write('aliasesJson: $aliasesJson, ')
          ..write('icon: $icon, ')
          ..write('languagesJson: $languagesJson, ')
          ..write('isDefault: $isDefault, ')
          ..write('ownerId: $ownerId, ')
          ..write('visibility: $visibility, ')
          ..write('archived: $archived, ')
          ..write('isLocalOnly: $isLocalOnly, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalWordsTable extends LocalWords with TableInfo<$LocalWordsTable, WordRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalWordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta('categoryId');
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES local_categories (id) ON DELETE CASCADE'),
  );
  static const VerificationMeta _languageMeta = const VerificationMeta('language');
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wordMeta = const VerificationMeta('word');
  @override
  late final GeneratedColumn<String> word = GeneratedColumn<String>(
    'word',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _canonicalWordMeta = const VerificationMeta('canonicalWord');
  @override
  late final GeneratedColumn<String> canonicalWord = GeneratedColumn<String>(
    'canonical_word',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isAliasMeta = const VerificationMeta('isAlias');
  @override
  late final GeneratedColumn<bool> isAlias = GeneratedColumn<bool>(
    'is_alias',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("is_alias" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [id, categoryId, language, word, canonicalWord, isAlias];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_words';
  @override
  VerificationContext validateIntegrity(Insertable<WordRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('category_id')) {
      context.handle(_categoryIdMeta, categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta));
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('language')) {
      context.handle(_languageMeta, language.isAcceptableOrUnknown(data['language']!, _languageMeta));
    } else if (isInserting) {
      context.missing(_languageMeta);
    }
    if (data.containsKey('word')) {
      context.handle(_wordMeta, word.isAcceptableOrUnknown(data['word']!, _wordMeta));
    } else if (isInserting) {
      context.missing(_wordMeta);
    }
    if (data.containsKey('canonical_word')) {
      context.handle(
        _canonicalWordMeta,
        canonicalWord.isAcceptableOrUnknown(data['canonical_word']!, _canonicalWordMeta),
      );
    } else if (isInserting) {
      context.missing(_canonicalWordMeta);
    }
    if (data.containsKey('is_alias')) {
      context.handle(_isAliasMeta, isAlias.isAcceptableOrUnknown(data['is_alias']!, _isAliasMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {categoryId, language, word},
  ];
  @override
  WordRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WordRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      categoryId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}category_id'])!,
      language: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}language'])!,
      word: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}word'])!,
      canonicalWord: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}canonical_word'])!,
      isAlias: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}is_alias'])!,
    );
  }

  @override
  $LocalWordsTable createAlias(String alias) {
    return $LocalWordsTable(attachedDatabase, alias);
  }
}

class WordRow extends DataClass implements Insertable<WordRow> {
  final int id;
  final String categoryId;
  final String language;
  final String word;
  final String canonicalWord;
  final bool isAlias;
  const WordRow({
    required this.id,
    required this.categoryId,
    required this.language,
    required this.word,
    required this.canonicalWord,
    required this.isAlias,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['category_id'] = Variable<String>(categoryId);
    map['language'] = Variable<String>(language);
    map['word'] = Variable<String>(word);
    map['canonical_word'] = Variable<String>(canonicalWord);
    map['is_alias'] = Variable<bool>(isAlias);
    return map;
  }

  LocalWordsCompanion toCompanion(bool nullToAbsent) {
    return LocalWordsCompanion(
      id: Value(id),
      categoryId: Value(categoryId),
      language: Value(language),
      word: Value(word),
      canonicalWord: Value(canonicalWord),
      isAlias: Value(isAlias),
    );
  }

  factory WordRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WordRow(
      id: serializer.fromJson<int>(json['id']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      language: serializer.fromJson<String>(json['language']),
      word: serializer.fromJson<String>(json['word']),
      canonicalWord: serializer.fromJson<String>(json['canonicalWord']),
      isAlias: serializer.fromJson<bool>(json['isAlias']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'categoryId': serializer.toJson<String>(categoryId),
      'language': serializer.toJson<String>(language),
      'word': serializer.toJson<String>(word),
      'canonicalWord': serializer.toJson<String>(canonicalWord),
      'isAlias': serializer.toJson<bool>(isAlias),
    };
  }

  WordRow copyWith({
    int? id,
    String? categoryId,
    String? language,
    String? word,
    String? canonicalWord,
    bool? isAlias,
  }) => WordRow(
    id: id ?? this.id,
    categoryId: categoryId ?? this.categoryId,
    language: language ?? this.language,
    word: word ?? this.word,
    canonicalWord: canonicalWord ?? this.canonicalWord,
    isAlias: isAlias ?? this.isAlias,
  );
  WordRow copyWithCompanion(LocalWordsCompanion data) {
    return WordRow(
      id: data.id.present ? data.id.value : this.id,
      categoryId: data.categoryId.present ? data.categoryId.value : this.categoryId,
      language: data.language.present ? data.language.value : this.language,
      word: data.word.present ? data.word.value : this.word,
      canonicalWord: data.canonicalWord.present ? data.canonicalWord.value : this.canonicalWord,
      isAlias: data.isAlias.present ? data.isAlias.value : this.isAlias,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WordRow(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('language: $language, ')
          ..write('word: $word, ')
          ..write('canonicalWord: $canonicalWord, ')
          ..write('isAlias: $isAlias')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, categoryId, language, word, canonicalWord, isAlias);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WordRow &&
          other.id == this.id &&
          other.categoryId == this.categoryId &&
          other.language == this.language &&
          other.word == this.word &&
          other.canonicalWord == this.canonicalWord &&
          other.isAlias == this.isAlias);
}

class LocalWordsCompanion extends UpdateCompanion<WordRow> {
  final Value<int> id;
  final Value<String> categoryId;
  final Value<String> language;
  final Value<String> word;
  final Value<String> canonicalWord;
  final Value<bool> isAlias;
  const LocalWordsCompanion({
    this.id = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.language = const Value.absent(),
    this.word = const Value.absent(),
    this.canonicalWord = const Value.absent(),
    this.isAlias = const Value.absent(),
  });
  LocalWordsCompanion.insert({
    this.id = const Value.absent(),
    required String categoryId,
    required String language,
    required String word,
    required String canonicalWord,
    this.isAlias = const Value.absent(),
  }) : categoryId = Value(categoryId),
       language = Value(language),
       word = Value(word),
       canonicalWord = Value(canonicalWord);
  static Insertable<WordRow> custom({
    Expression<int>? id,
    Expression<String>? categoryId,
    Expression<String>? language,
    Expression<String>? word,
    Expression<String>? canonicalWord,
    Expression<bool>? isAlias,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (categoryId != null) 'category_id': categoryId,
      if (language != null) 'language': language,
      if (word != null) 'word': word,
      if (canonicalWord != null) 'canonical_word': canonicalWord,
      if (isAlias != null) 'is_alias': isAlias,
    });
  }

  LocalWordsCompanion copyWith({
    Value<int>? id,
    Value<String>? categoryId,
    Value<String>? language,
    Value<String>? word,
    Value<String>? canonicalWord,
    Value<bool>? isAlias,
  }) {
    return LocalWordsCompanion(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      language: language ?? this.language,
      word: word ?? this.word,
      canonicalWord: canonicalWord ?? this.canonicalWord,
      isAlias: isAlias ?? this.isAlias,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (word.present) {
      map['word'] = Variable<String>(word.value);
    }
    if (canonicalWord.present) {
      map['canonical_word'] = Variable<String>(canonicalWord.value);
    }
    if (isAlias.present) {
      map['is_alias'] = Variable<bool>(isAlias.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalWordsCompanion(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('language: $language, ')
          ..write('word: $word, ')
          ..write('canonicalWord: $canonicalWord, ')
          ..write('isAlias: $isAlias')
          ..write(')'))
        .toString();
  }
}

class $DictionaryMetaTable extends DictionaryMeta with TableInfo<$DictionaryMetaTable, MetaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DictionaryMetaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dictionary_meta';
  @override
  VerificationContext validateIntegrity(Insertable<MetaRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(_keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(_valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  MetaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MetaRow(
      key: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      value: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}value'])!,
    );
  }

  @override
  $DictionaryMetaTable createAlias(String alias) {
    return $DictionaryMetaTable(attachedDatabase, alias);
  }
}

class MetaRow extends DataClass implements Insertable<MetaRow> {
  final String key;
  final String value;
  const MetaRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  DictionaryMetaCompanion toCompanion(bool nullToAbsent) {
    return DictionaryMetaCompanion(key: Value(key), value: Value(value));
  }

  factory MetaRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MetaRow(key: serializer.fromJson<String>(json['key']), value: serializer.fromJson<String>(json['value']));
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'key': serializer.toJson<String>(key), 'value': serializer.toJson<String>(value)};
  }

  MetaRow copyWith({String? key, String? value}) => MetaRow(key: key ?? this.key, value: value ?? this.value);
  MetaRow copyWithCompanion(DictionaryMetaCompanion data) {
    return MetaRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MetaRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is MetaRow && other.key == this.key && other.value == this.value);
}

class DictionaryMetaCompanion extends UpdateCompanion<MetaRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const DictionaryMetaCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DictionaryMetaCompanion.insert({required String key, required String value, this.rowid = const Value.absent()})
    : key = Value(key),
      value = Value(value);
  static Insertable<MetaRow> custom({Expression<String>? key, Expression<String>? value, Expression<int>? rowid}) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DictionaryMetaCompanion copyWith({Value<String>? key, Value<String>? value, Value<int>? rowid}) {
    return DictionaryMetaCompanion(key: key ?? this.key, value: value ?? this.value, rowid: rowid ?? this.rowid);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DictionaryMetaCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SpSessionsTable extends SpSessions with TableInfo<$SpSessionsTable, SessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SpSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _guestIdMeta = const VerificationMeta('guestId');
  @override
  late final GeneratedColumn<String> guestId = GeneratedColumn<String>(
    'guest_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _languageMeta = const VerificationMeta('language');
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryModeMeta = const VerificationMeta('categoryMode');
  @override
  late final GeneratedColumn<String> categoryMode = GeneratedColumn<String>(
    'category_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdsJsonMeta = const VerificationMeta('categoryIdsJson');
  @override
  late final GeneratedColumn<String> categoryIdsJson = GeneratedColumn<String>(
    'category_ids_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _letterModeMeta = const VerificationMeta('letterMode');
  @override
  late final GeneratedColumn<String> letterMode = GeneratedColumn<String>(
    'letter_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _miniRoundSecondsMeta = const VerificationMeta('miniRoundSeconds');
  @override
  late final GeneratedColumn<int> miniRoundSeconds = GeneratedColumn<int>(
    'mini_round_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta('durationSeconds');
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _difficultyMeta = const VerificationMeta('difficulty');
  @override
  late final GeneratedColumn<String> difficulty = GeneratedColumn<String>(
    'difficulty',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _validationPolicyMeta = const VerificationMeta('validationPolicy');
  @override
  late final GeneratedColumn<String> validationPolicy = GeneratedColumn<String>(
    'validation_policy',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pauseEnabledMeta = const VerificationMeta('pauseEnabled');
  @override
  late final GeneratedColumn<bool> pauseEnabled = GeneratedColumn<bool>(
    'pause_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("pause_enabled" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lettersJsonMeta = const VerificationMeta('lettersJson');
  @override
  late final GeneratedColumn<String> lettersJson = GeneratedColumn<String>(
    'letters_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _acceptedCountMeta = const VerificationMeta('acceptedCount');
  @override
  late final GeneratedColumn<int> acceptedCount = GeneratedColumn<int>(
    'accepted_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _provisionalCountMeta = const VerificationMeta('provisionalCount');
  @override
  late final GeneratedColumn<int> provisionalCount = GeneratedColumn<int>(
    'provisional_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _invalidCountMeta = const VerificationMeta('invalidCount');
  @override
  late final GeneratedColumn<int> invalidCount = GeneratedColumn<int>(
    'invalid_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _duplicateCountMeta = const VerificationMeta('duplicateCount');
  @override
  late final GeneratedColumn<int> duplicateCount = GeneratedColumn<int>(
    'duplicate_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _basePointsMeta = const VerificationMeta('basePoints');
  @override
  late final GeneratedColumn<int> basePoints = GeneratedColumn<int>(
    'base_points',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _multiplierMeta = const VerificationMeta('multiplier');
  @override
  late final GeneratedColumn<double> multiplier = GeneratedColumn<double>(
    'multiplier',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _finalScoreMeta = const VerificationMeta('finalScore');
  @override
  late final GeneratedColumn<int> finalScore = GeneratedColumn<int>(
    'final_score',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta('startedAt');
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta('completedAt');
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('in_progress'),
  );
  static const VerificationMeta _elapsedMsMeta = const VerificationMeta('elapsedMs');
  @override
  late final GeneratedColumn<int> elapsedMs = GeneratedColumn<int>(
    'elapsed_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _pausedMsMeta = const VerificationMeta('pausedMs');
  @override
  late final GeneratedColumn<int> pausedMs = GeneratedColumn<int>(
    'paused_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _pauseCountMeta = const VerificationMeta('pauseCount');
  @override
  late final GeneratedColumn<int> pauseCount = GeneratedColumn<int>(
    'pause_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _verificationMeta = const VerificationMeta('verification');
  @override
  late final GeneratedColumn<String> verification = GeneratedColumn<String>(
    'verification',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('local_unverified'),
  );
  static const VerificationMeta _serverFinalScoreMeta = const VerificationMeta('serverFinalScore');
  @override
  late final GeneratedColumn<int> serverFinalScore = GeneratedColumn<int>(
    'server_final_score',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta('syncStatus');
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('local_only'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    guestId,
    language,
    categoryMode,
    categoryIdsJson,
    letterMode,
    miniRoundSeconds,
    durationSeconds,
    difficulty,
    validationPolicy,
    pauseEnabled,
    lettersJson,
    acceptedCount,
    provisionalCount,
    invalidCount,
    duplicateCount,
    basePoints,
    multiplier,
    finalScore,
    startedAt,
    completedAt,
    status,
    elapsedMs,
    pausedMs,
    pauseCount,
    verification,
    serverFinalScore,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sp_sessions';
  @override
  VerificationContext validateIntegrity(Insertable<SessionRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta, userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    }
    if (data.containsKey('guest_id')) {
      context.handle(_guestIdMeta, guestId.isAcceptableOrUnknown(data['guest_id']!, _guestIdMeta));
    } else if (isInserting) {
      context.missing(_guestIdMeta);
    }
    if (data.containsKey('language')) {
      context.handle(_languageMeta, language.isAcceptableOrUnknown(data['language']!, _languageMeta));
    } else if (isInserting) {
      context.missing(_languageMeta);
    }
    if (data.containsKey('category_mode')) {
      context.handle(_categoryModeMeta, categoryMode.isAcceptableOrUnknown(data['category_mode']!, _categoryModeMeta));
    } else if (isInserting) {
      context.missing(_categoryModeMeta);
    }
    if (data.containsKey('category_ids_json')) {
      context.handle(
        _categoryIdsJsonMeta,
        categoryIdsJson.isAcceptableOrUnknown(data['category_ids_json']!, _categoryIdsJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdsJsonMeta);
    }
    if (data.containsKey('letter_mode')) {
      context.handle(_letterModeMeta, letterMode.isAcceptableOrUnknown(data['letter_mode']!, _letterModeMeta));
    } else if (isInserting) {
      context.missing(_letterModeMeta);
    }
    if (data.containsKey('mini_round_seconds')) {
      context.handle(
        _miniRoundSecondsMeta,
        miniRoundSeconds.isAcceptableOrUnknown(data['mini_round_seconds']!, _miniRoundSecondsMeta),
      );
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(data['duration_seconds']!, _durationSecondsMeta),
      );
    } else if (isInserting) {
      context.missing(_durationSecondsMeta);
    }
    if (data.containsKey('difficulty')) {
      context.handle(_difficultyMeta, difficulty.isAcceptableOrUnknown(data['difficulty']!, _difficultyMeta));
    } else if (isInserting) {
      context.missing(_difficultyMeta);
    }
    if (data.containsKey('validation_policy')) {
      context.handle(
        _validationPolicyMeta,
        validationPolicy.isAcceptableOrUnknown(data['validation_policy']!, _validationPolicyMeta),
      );
    } else if (isInserting) {
      context.missing(_validationPolicyMeta);
    }
    if (data.containsKey('pause_enabled')) {
      context.handle(_pauseEnabledMeta, pauseEnabled.isAcceptableOrUnknown(data['pause_enabled']!, _pauseEnabledMeta));
    }
    if (data.containsKey('letters_json')) {
      context.handle(_lettersJsonMeta, lettersJson.isAcceptableOrUnknown(data['letters_json']!, _lettersJsonMeta));
    }
    if (data.containsKey('accepted_count')) {
      context.handle(
        _acceptedCountMeta,
        acceptedCount.isAcceptableOrUnknown(data['accepted_count']!, _acceptedCountMeta),
      );
    }
    if (data.containsKey('provisional_count')) {
      context.handle(
        _provisionalCountMeta,
        provisionalCount.isAcceptableOrUnknown(data['provisional_count']!, _provisionalCountMeta),
      );
    }
    if (data.containsKey('invalid_count')) {
      context.handle(_invalidCountMeta, invalidCount.isAcceptableOrUnknown(data['invalid_count']!, _invalidCountMeta));
    }
    if (data.containsKey('duplicate_count')) {
      context.handle(
        _duplicateCountMeta,
        duplicateCount.isAcceptableOrUnknown(data['duplicate_count']!, _duplicateCountMeta),
      );
    }
    if (data.containsKey('base_points')) {
      context.handle(_basePointsMeta, basePoints.isAcceptableOrUnknown(data['base_points']!, _basePointsMeta));
    }
    if (data.containsKey('multiplier')) {
      context.handle(_multiplierMeta, multiplier.isAcceptableOrUnknown(data['multiplier']!, _multiplierMeta));
    } else if (isInserting) {
      context.missing(_multiplierMeta);
    }
    if (data.containsKey('final_score')) {
      context.handle(_finalScoreMeta, finalScore.isAcceptableOrUnknown(data['final_score']!, _finalScoreMeta));
    }
    if (data.containsKey('started_at')) {
      context.handle(_startedAtMeta, startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta));
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(_completedAtMeta, completedAt.isAcceptableOrUnknown(data['completed_at']!, _completedAtMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta, status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('elapsed_ms')) {
      context.handle(_elapsedMsMeta, elapsedMs.isAcceptableOrUnknown(data['elapsed_ms']!, _elapsedMsMeta));
    }
    if (data.containsKey('paused_ms')) {
      context.handle(_pausedMsMeta, pausedMs.isAcceptableOrUnknown(data['paused_ms']!, _pausedMsMeta));
    }
    if (data.containsKey('pause_count')) {
      context.handle(_pauseCountMeta, pauseCount.isAcceptableOrUnknown(data['pause_count']!, _pauseCountMeta));
    }
    if (data.containsKey('verification')) {
      context.handle(_verificationMeta, verification.isAcceptableOrUnknown(data['verification']!, _verificationMeta));
    }
    if (data.containsKey('server_final_score')) {
      context.handle(
        _serverFinalScoreMeta,
        serverFinalScore.isAcceptableOrUnknown(data['server_final_score']!, _serverFinalScoreMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(_syncStatusMeta, syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      userId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}user_id']),
      guestId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}guest_id'])!,
      language: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}language'])!,
      categoryMode: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}category_mode'])!,
      categoryIdsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_ids_json'],
      )!,
      letterMode: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}letter_mode'])!,
      miniRoundSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mini_round_seconds'],
      ),
      durationSeconds: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}duration_seconds'])!,
      difficulty: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}difficulty'])!,
      validationPolicy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}validation_policy'],
      )!,
      pauseEnabled: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}pause_enabled'])!,
      lettersJson: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}letters_json'])!,
      acceptedCount: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}accepted_count'])!,
      provisionalCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}provisional_count'],
      )!,
      invalidCount: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}invalid_count'])!,
      duplicateCount: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}duplicate_count'])!,
      basePoints: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}base_points'])!,
      multiplier: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}multiplier'])!,
      finalScore: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}final_score'])!,
      startedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}started_at'])!,
      completedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}completed_at']),
      status: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      elapsedMs: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}elapsed_ms'])!,
      pausedMs: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}paused_ms'])!,
      pauseCount: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}pause_count'])!,
      verification: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}verification'])!,
      serverFinalScore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_final_score'],
      ),
      syncStatus: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}sync_status'])!,
    );
  }

  @override
  $SpSessionsTable createAlias(String alias) {
    return $SpSessionsTable(attachedDatabase, alias);
  }
}

class SessionRow extends DataClass implements Insertable<SessionRow> {
  final String id;

  /// Signed-in user id, or null for guest play.
  final String? userId;
  final String guestId;
  final String language;
  final String categoryMode;
  final String categoryIdsJson;
  final String letterMode;
  final int? miniRoundSeconds;
  final int durationSeconds;
  final String difficulty;
  final String validationPolicy;
  final bool pauseEnabled;
  final String lettersJson;
  final int acceptedCount;
  final int provisionalCount;
  final int invalidCount;
  final int duplicateCount;
  final int basePoints;
  final double multiplier;
  final int finalScore;
  final DateTime startedAt;
  final DateTime? completedAt;

  /// in_progress | completed
  final String status;
  final int elapsedMs;
  final int pausedMs;
  final int pauseCount;

  /// local_unverified | server_rechecked | server_mismatch
  final String verification;
  final int? serverFinalScore;

  /// local_only | pending | synced
  final String syncStatus;
  const SessionRow({
    required this.id,
    this.userId,
    required this.guestId,
    required this.language,
    required this.categoryMode,
    required this.categoryIdsJson,
    required this.letterMode,
    this.miniRoundSeconds,
    required this.durationSeconds,
    required this.difficulty,
    required this.validationPolicy,
    required this.pauseEnabled,
    required this.lettersJson,
    required this.acceptedCount,
    required this.provisionalCount,
    required this.invalidCount,
    required this.duplicateCount,
    required this.basePoints,
    required this.multiplier,
    required this.finalScore,
    required this.startedAt,
    this.completedAt,
    required this.status,
    required this.elapsedMs,
    required this.pausedMs,
    required this.pauseCount,
    required this.verification,
    this.serverFinalScore,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<String>(userId);
    }
    map['guest_id'] = Variable<String>(guestId);
    map['language'] = Variable<String>(language);
    map['category_mode'] = Variable<String>(categoryMode);
    map['category_ids_json'] = Variable<String>(categoryIdsJson);
    map['letter_mode'] = Variable<String>(letterMode);
    if (!nullToAbsent || miniRoundSeconds != null) {
      map['mini_round_seconds'] = Variable<int>(miniRoundSeconds);
    }
    map['duration_seconds'] = Variable<int>(durationSeconds);
    map['difficulty'] = Variable<String>(difficulty);
    map['validation_policy'] = Variable<String>(validationPolicy);
    map['pause_enabled'] = Variable<bool>(pauseEnabled);
    map['letters_json'] = Variable<String>(lettersJson);
    map['accepted_count'] = Variable<int>(acceptedCount);
    map['provisional_count'] = Variable<int>(provisionalCount);
    map['invalid_count'] = Variable<int>(invalidCount);
    map['duplicate_count'] = Variable<int>(duplicateCount);
    map['base_points'] = Variable<int>(basePoints);
    map['multiplier'] = Variable<double>(multiplier);
    map['final_score'] = Variable<int>(finalScore);
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    map['status'] = Variable<String>(status);
    map['elapsed_ms'] = Variable<int>(elapsedMs);
    map['paused_ms'] = Variable<int>(pausedMs);
    map['pause_count'] = Variable<int>(pauseCount);
    map['verification'] = Variable<String>(verification);
    if (!nullToAbsent || serverFinalScore != null) {
      map['server_final_score'] = Variable<int>(serverFinalScore);
    }
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  SpSessionsCompanion toCompanion(bool nullToAbsent) {
    return SpSessionsCompanion(
      id: Value(id),
      userId: userId == null && nullToAbsent ? const Value.absent() : Value(userId),
      guestId: Value(guestId),
      language: Value(language),
      categoryMode: Value(categoryMode),
      categoryIdsJson: Value(categoryIdsJson),
      letterMode: Value(letterMode),
      miniRoundSeconds: miniRoundSeconds == null && nullToAbsent ? const Value.absent() : Value(miniRoundSeconds),
      durationSeconds: Value(durationSeconds),
      difficulty: Value(difficulty),
      validationPolicy: Value(validationPolicy),
      pauseEnabled: Value(pauseEnabled),
      lettersJson: Value(lettersJson),
      acceptedCount: Value(acceptedCount),
      provisionalCount: Value(provisionalCount),
      invalidCount: Value(invalidCount),
      duplicateCount: Value(duplicateCount),
      basePoints: Value(basePoints),
      multiplier: Value(multiplier),
      finalScore: Value(finalScore),
      startedAt: Value(startedAt),
      completedAt: completedAt == null && nullToAbsent ? const Value.absent() : Value(completedAt),
      status: Value(status),
      elapsedMs: Value(elapsedMs),
      pausedMs: Value(pausedMs),
      pauseCount: Value(pauseCount),
      verification: Value(verification),
      serverFinalScore: serverFinalScore == null && nullToAbsent ? const Value.absent() : Value(serverFinalScore),
      syncStatus: Value(syncStatus),
    );
  }

  factory SessionRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionRow(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String?>(json['userId']),
      guestId: serializer.fromJson<String>(json['guestId']),
      language: serializer.fromJson<String>(json['language']),
      categoryMode: serializer.fromJson<String>(json['categoryMode']),
      categoryIdsJson: serializer.fromJson<String>(json['categoryIdsJson']),
      letterMode: serializer.fromJson<String>(json['letterMode']),
      miniRoundSeconds: serializer.fromJson<int?>(json['miniRoundSeconds']),
      durationSeconds: serializer.fromJson<int>(json['durationSeconds']),
      difficulty: serializer.fromJson<String>(json['difficulty']),
      validationPolicy: serializer.fromJson<String>(json['validationPolicy']),
      pauseEnabled: serializer.fromJson<bool>(json['pauseEnabled']),
      lettersJson: serializer.fromJson<String>(json['lettersJson']),
      acceptedCount: serializer.fromJson<int>(json['acceptedCount']),
      provisionalCount: serializer.fromJson<int>(json['provisionalCount']),
      invalidCount: serializer.fromJson<int>(json['invalidCount']),
      duplicateCount: serializer.fromJson<int>(json['duplicateCount']),
      basePoints: serializer.fromJson<int>(json['basePoints']),
      multiplier: serializer.fromJson<double>(json['multiplier']),
      finalScore: serializer.fromJson<int>(json['finalScore']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      status: serializer.fromJson<String>(json['status']),
      elapsedMs: serializer.fromJson<int>(json['elapsedMs']),
      pausedMs: serializer.fromJson<int>(json['pausedMs']),
      pauseCount: serializer.fromJson<int>(json['pauseCount']),
      verification: serializer.fromJson<String>(json['verification']),
      serverFinalScore: serializer.fromJson<int?>(json['serverFinalScore']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String?>(userId),
      'guestId': serializer.toJson<String>(guestId),
      'language': serializer.toJson<String>(language),
      'categoryMode': serializer.toJson<String>(categoryMode),
      'categoryIdsJson': serializer.toJson<String>(categoryIdsJson),
      'letterMode': serializer.toJson<String>(letterMode),
      'miniRoundSeconds': serializer.toJson<int?>(miniRoundSeconds),
      'durationSeconds': serializer.toJson<int>(durationSeconds),
      'difficulty': serializer.toJson<String>(difficulty),
      'validationPolicy': serializer.toJson<String>(validationPolicy),
      'pauseEnabled': serializer.toJson<bool>(pauseEnabled),
      'lettersJson': serializer.toJson<String>(lettersJson),
      'acceptedCount': serializer.toJson<int>(acceptedCount),
      'provisionalCount': serializer.toJson<int>(provisionalCount),
      'invalidCount': serializer.toJson<int>(invalidCount),
      'duplicateCount': serializer.toJson<int>(duplicateCount),
      'basePoints': serializer.toJson<int>(basePoints),
      'multiplier': serializer.toJson<double>(multiplier),
      'finalScore': serializer.toJson<int>(finalScore),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'status': serializer.toJson<String>(status),
      'elapsedMs': serializer.toJson<int>(elapsedMs),
      'pausedMs': serializer.toJson<int>(pausedMs),
      'pauseCount': serializer.toJson<int>(pauseCount),
      'verification': serializer.toJson<String>(verification),
      'serverFinalScore': serializer.toJson<int?>(serverFinalScore),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  SessionRow copyWith({
    String? id,
    Value<String?> userId = const Value.absent(),
    String? guestId,
    String? language,
    String? categoryMode,
    String? categoryIdsJson,
    String? letterMode,
    Value<int?> miniRoundSeconds = const Value.absent(),
    int? durationSeconds,
    String? difficulty,
    String? validationPolicy,
    bool? pauseEnabled,
    String? lettersJson,
    int? acceptedCount,
    int? provisionalCount,
    int? invalidCount,
    int? duplicateCount,
    int? basePoints,
    double? multiplier,
    int? finalScore,
    DateTime? startedAt,
    Value<DateTime?> completedAt = const Value.absent(),
    String? status,
    int? elapsedMs,
    int? pausedMs,
    int? pauseCount,
    String? verification,
    Value<int?> serverFinalScore = const Value.absent(),
    String? syncStatus,
  }) => SessionRow(
    id: id ?? this.id,
    userId: userId.present ? userId.value : this.userId,
    guestId: guestId ?? this.guestId,
    language: language ?? this.language,
    categoryMode: categoryMode ?? this.categoryMode,
    categoryIdsJson: categoryIdsJson ?? this.categoryIdsJson,
    letterMode: letterMode ?? this.letterMode,
    miniRoundSeconds: miniRoundSeconds.present ? miniRoundSeconds.value : this.miniRoundSeconds,
    durationSeconds: durationSeconds ?? this.durationSeconds,
    difficulty: difficulty ?? this.difficulty,
    validationPolicy: validationPolicy ?? this.validationPolicy,
    pauseEnabled: pauseEnabled ?? this.pauseEnabled,
    lettersJson: lettersJson ?? this.lettersJson,
    acceptedCount: acceptedCount ?? this.acceptedCount,
    provisionalCount: provisionalCount ?? this.provisionalCount,
    invalidCount: invalidCount ?? this.invalidCount,
    duplicateCount: duplicateCount ?? this.duplicateCount,
    basePoints: basePoints ?? this.basePoints,
    multiplier: multiplier ?? this.multiplier,
    finalScore: finalScore ?? this.finalScore,
    startedAt: startedAt ?? this.startedAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    status: status ?? this.status,
    elapsedMs: elapsedMs ?? this.elapsedMs,
    pausedMs: pausedMs ?? this.pausedMs,
    pauseCount: pauseCount ?? this.pauseCount,
    verification: verification ?? this.verification,
    serverFinalScore: serverFinalScore.present ? serverFinalScore.value : this.serverFinalScore,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  SessionRow copyWithCompanion(SpSessionsCompanion data) {
    return SessionRow(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      guestId: data.guestId.present ? data.guestId.value : this.guestId,
      language: data.language.present ? data.language.value : this.language,
      categoryMode: data.categoryMode.present ? data.categoryMode.value : this.categoryMode,
      categoryIdsJson: data.categoryIdsJson.present ? data.categoryIdsJson.value : this.categoryIdsJson,
      letterMode: data.letterMode.present ? data.letterMode.value : this.letterMode,
      miniRoundSeconds: data.miniRoundSeconds.present ? data.miniRoundSeconds.value : this.miniRoundSeconds,
      durationSeconds: data.durationSeconds.present ? data.durationSeconds.value : this.durationSeconds,
      difficulty: data.difficulty.present ? data.difficulty.value : this.difficulty,
      validationPolicy: data.validationPolicy.present ? data.validationPolicy.value : this.validationPolicy,
      pauseEnabled: data.pauseEnabled.present ? data.pauseEnabled.value : this.pauseEnabled,
      lettersJson: data.lettersJson.present ? data.lettersJson.value : this.lettersJson,
      acceptedCount: data.acceptedCount.present ? data.acceptedCount.value : this.acceptedCount,
      provisionalCount: data.provisionalCount.present ? data.provisionalCount.value : this.provisionalCount,
      invalidCount: data.invalidCount.present ? data.invalidCount.value : this.invalidCount,
      duplicateCount: data.duplicateCount.present ? data.duplicateCount.value : this.duplicateCount,
      basePoints: data.basePoints.present ? data.basePoints.value : this.basePoints,
      multiplier: data.multiplier.present ? data.multiplier.value : this.multiplier,
      finalScore: data.finalScore.present ? data.finalScore.value : this.finalScore,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      completedAt: data.completedAt.present ? data.completedAt.value : this.completedAt,
      status: data.status.present ? data.status.value : this.status,
      elapsedMs: data.elapsedMs.present ? data.elapsedMs.value : this.elapsedMs,
      pausedMs: data.pausedMs.present ? data.pausedMs.value : this.pausedMs,
      pauseCount: data.pauseCount.present ? data.pauseCount.value : this.pauseCount,
      verification: data.verification.present ? data.verification.value : this.verification,
      serverFinalScore: data.serverFinalScore.present ? data.serverFinalScore.value : this.serverFinalScore,
      syncStatus: data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionRow(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('guestId: $guestId, ')
          ..write('language: $language, ')
          ..write('categoryMode: $categoryMode, ')
          ..write('categoryIdsJson: $categoryIdsJson, ')
          ..write('letterMode: $letterMode, ')
          ..write('miniRoundSeconds: $miniRoundSeconds, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('difficulty: $difficulty, ')
          ..write('validationPolicy: $validationPolicy, ')
          ..write('pauseEnabled: $pauseEnabled, ')
          ..write('lettersJson: $lettersJson, ')
          ..write('acceptedCount: $acceptedCount, ')
          ..write('provisionalCount: $provisionalCount, ')
          ..write('invalidCount: $invalidCount, ')
          ..write('duplicateCount: $duplicateCount, ')
          ..write('basePoints: $basePoints, ')
          ..write('multiplier: $multiplier, ')
          ..write('finalScore: $finalScore, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('status: $status, ')
          ..write('elapsedMs: $elapsedMs, ')
          ..write('pausedMs: $pausedMs, ')
          ..write('pauseCount: $pauseCount, ')
          ..write('verification: $verification, ')
          ..write('serverFinalScore: $serverFinalScore, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    userId,
    guestId,
    language,
    categoryMode,
    categoryIdsJson,
    letterMode,
    miniRoundSeconds,
    durationSeconds,
    difficulty,
    validationPolicy,
    pauseEnabled,
    lettersJson,
    acceptedCount,
    provisionalCount,
    invalidCount,
    duplicateCount,
    basePoints,
    multiplier,
    finalScore,
    startedAt,
    completedAt,
    status,
    elapsedMs,
    pausedMs,
    pauseCount,
    verification,
    serverFinalScore,
    syncStatus,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionRow &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.guestId == this.guestId &&
          other.language == this.language &&
          other.categoryMode == this.categoryMode &&
          other.categoryIdsJson == this.categoryIdsJson &&
          other.letterMode == this.letterMode &&
          other.miniRoundSeconds == this.miniRoundSeconds &&
          other.durationSeconds == this.durationSeconds &&
          other.difficulty == this.difficulty &&
          other.validationPolicy == this.validationPolicy &&
          other.pauseEnabled == this.pauseEnabled &&
          other.lettersJson == this.lettersJson &&
          other.acceptedCount == this.acceptedCount &&
          other.provisionalCount == this.provisionalCount &&
          other.invalidCount == this.invalidCount &&
          other.duplicateCount == this.duplicateCount &&
          other.basePoints == this.basePoints &&
          other.multiplier == this.multiplier &&
          other.finalScore == this.finalScore &&
          other.startedAt == this.startedAt &&
          other.completedAt == this.completedAt &&
          other.status == this.status &&
          other.elapsedMs == this.elapsedMs &&
          other.pausedMs == this.pausedMs &&
          other.pauseCount == this.pauseCount &&
          other.verification == this.verification &&
          other.serverFinalScore == this.serverFinalScore &&
          other.syncStatus == this.syncStatus);
}

class SpSessionsCompanion extends UpdateCompanion<SessionRow> {
  final Value<String> id;
  final Value<String?> userId;
  final Value<String> guestId;
  final Value<String> language;
  final Value<String> categoryMode;
  final Value<String> categoryIdsJson;
  final Value<String> letterMode;
  final Value<int?> miniRoundSeconds;
  final Value<int> durationSeconds;
  final Value<String> difficulty;
  final Value<String> validationPolicy;
  final Value<bool> pauseEnabled;
  final Value<String> lettersJson;
  final Value<int> acceptedCount;
  final Value<int> provisionalCount;
  final Value<int> invalidCount;
  final Value<int> duplicateCount;
  final Value<int> basePoints;
  final Value<double> multiplier;
  final Value<int> finalScore;
  final Value<DateTime> startedAt;
  final Value<DateTime?> completedAt;
  final Value<String> status;
  final Value<int> elapsedMs;
  final Value<int> pausedMs;
  final Value<int> pauseCount;
  final Value<String> verification;
  final Value<int?> serverFinalScore;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const SpSessionsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.guestId = const Value.absent(),
    this.language = const Value.absent(),
    this.categoryMode = const Value.absent(),
    this.categoryIdsJson = const Value.absent(),
    this.letterMode = const Value.absent(),
    this.miniRoundSeconds = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.validationPolicy = const Value.absent(),
    this.pauseEnabled = const Value.absent(),
    this.lettersJson = const Value.absent(),
    this.acceptedCount = const Value.absent(),
    this.provisionalCount = const Value.absent(),
    this.invalidCount = const Value.absent(),
    this.duplicateCount = const Value.absent(),
    this.basePoints = const Value.absent(),
    this.multiplier = const Value.absent(),
    this.finalScore = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.status = const Value.absent(),
    this.elapsedMs = const Value.absent(),
    this.pausedMs = const Value.absent(),
    this.pauseCount = const Value.absent(),
    this.verification = const Value.absent(),
    this.serverFinalScore = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SpSessionsCompanion.insert({
    required String id,
    this.userId = const Value.absent(),
    required String guestId,
    required String language,
    required String categoryMode,
    required String categoryIdsJson,
    required String letterMode,
    this.miniRoundSeconds = const Value.absent(),
    required int durationSeconds,
    required String difficulty,
    required String validationPolicy,
    this.pauseEnabled = const Value.absent(),
    this.lettersJson = const Value.absent(),
    this.acceptedCount = const Value.absent(),
    this.provisionalCount = const Value.absent(),
    this.invalidCount = const Value.absent(),
    this.duplicateCount = const Value.absent(),
    this.basePoints = const Value.absent(),
    required double multiplier,
    this.finalScore = const Value.absent(),
    required DateTime startedAt,
    this.completedAt = const Value.absent(),
    this.status = const Value.absent(),
    this.elapsedMs = const Value.absent(),
    this.pausedMs = const Value.absent(),
    this.pauseCount = const Value.absent(),
    this.verification = const Value.absent(),
    this.serverFinalScore = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       guestId = Value(guestId),
       language = Value(language),
       categoryMode = Value(categoryMode),
       categoryIdsJson = Value(categoryIdsJson),
       letterMode = Value(letterMode),
       durationSeconds = Value(durationSeconds),
       difficulty = Value(difficulty),
       validationPolicy = Value(validationPolicy),
       multiplier = Value(multiplier),
       startedAt = Value(startedAt);
  static Insertable<SessionRow> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? guestId,
    Expression<String>? language,
    Expression<String>? categoryMode,
    Expression<String>? categoryIdsJson,
    Expression<String>? letterMode,
    Expression<int>? miniRoundSeconds,
    Expression<int>? durationSeconds,
    Expression<String>? difficulty,
    Expression<String>? validationPolicy,
    Expression<bool>? pauseEnabled,
    Expression<String>? lettersJson,
    Expression<int>? acceptedCount,
    Expression<int>? provisionalCount,
    Expression<int>? invalidCount,
    Expression<int>? duplicateCount,
    Expression<int>? basePoints,
    Expression<double>? multiplier,
    Expression<int>? finalScore,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? completedAt,
    Expression<String>? status,
    Expression<int>? elapsedMs,
    Expression<int>? pausedMs,
    Expression<int>? pauseCount,
    Expression<String>? verification,
    Expression<int>? serverFinalScore,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (guestId != null) 'guest_id': guestId,
      if (language != null) 'language': language,
      if (categoryMode != null) 'category_mode': categoryMode,
      if (categoryIdsJson != null) 'category_ids_json': categoryIdsJson,
      if (letterMode != null) 'letter_mode': letterMode,
      if (miniRoundSeconds != null) 'mini_round_seconds': miniRoundSeconds,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (difficulty != null) 'difficulty': difficulty,
      if (validationPolicy != null) 'validation_policy': validationPolicy,
      if (pauseEnabled != null) 'pause_enabled': pauseEnabled,
      if (lettersJson != null) 'letters_json': lettersJson,
      if (acceptedCount != null) 'accepted_count': acceptedCount,
      if (provisionalCount != null) 'provisional_count': provisionalCount,
      if (invalidCount != null) 'invalid_count': invalidCount,
      if (duplicateCount != null) 'duplicate_count': duplicateCount,
      if (basePoints != null) 'base_points': basePoints,
      if (multiplier != null) 'multiplier': multiplier,
      if (finalScore != null) 'final_score': finalScore,
      if (startedAt != null) 'started_at': startedAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (status != null) 'status': status,
      if (elapsedMs != null) 'elapsed_ms': elapsedMs,
      if (pausedMs != null) 'paused_ms': pausedMs,
      if (pauseCount != null) 'pause_count': pauseCount,
      if (verification != null) 'verification': verification,
      if (serverFinalScore != null) 'server_final_score': serverFinalScore,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SpSessionsCompanion copyWith({
    Value<String>? id,
    Value<String?>? userId,
    Value<String>? guestId,
    Value<String>? language,
    Value<String>? categoryMode,
    Value<String>? categoryIdsJson,
    Value<String>? letterMode,
    Value<int?>? miniRoundSeconds,
    Value<int>? durationSeconds,
    Value<String>? difficulty,
    Value<String>? validationPolicy,
    Value<bool>? pauseEnabled,
    Value<String>? lettersJson,
    Value<int>? acceptedCount,
    Value<int>? provisionalCount,
    Value<int>? invalidCount,
    Value<int>? duplicateCount,
    Value<int>? basePoints,
    Value<double>? multiplier,
    Value<int>? finalScore,
    Value<DateTime>? startedAt,
    Value<DateTime?>? completedAt,
    Value<String>? status,
    Value<int>? elapsedMs,
    Value<int>? pausedMs,
    Value<int>? pauseCount,
    Value<String>? verification,
    Value<int?>? serverFinalScore,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return SpSessionsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      guestId: guestId ?? this.guestId,
      language: language ?? this.language,
      categoryMode: categoryMode ?? this.categoryMode,
      categoryIdsJson: categoryIdsJson ?? this.categoryIdsJson,
      letterMode: letterMode ?? this.letterMode,
      miniRoundSeconds: miniRoundSeconds ?? this.miniRoundSeconds,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      difficulty: difficulty ?? this.difficulty,
      validationPolicy: validationPolicy ?? this.validationPolicy,
      pauseEnabled: pauseEnabled ?? this.pauseEnabled,
      lettersJson: lettersJson ?? this.lettersJson,
      acceptedCount: acceptedCount ?? this.acceptedCount,
      provisionalCount: provisionalCount ?? this.provisionalCount,
      invalidCount: invalidCount ?? this.invalidCount,
      duplicateCount: duplicateCount ?? this.duplicateCount,
      basePoints: basePoints ?? this.basePoints,
      multiplier: multiplier ?? this.multiplier,
      finalScore: finalScore ?? this.finalScore,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      status: status ?? this.status,
      elapsedMs: elapsedMs ?? this.elapsedMs,
      pausedMs: pausedMs ?? this.pausedMs,
      pauseCount: pauseCount ?? this.pauseCount,
      verification: verification ?? this.verification,
      serverFinalScore: serverFinalScore ?? this.serverFinalScore,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (guestId.present) {
      map['guest_id'] = Variable<String>(guestId.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (categoryMode.present) {
      map['category_mode'] = Variable<String>(categoryMode.value);
    }
    if (categoryIdsJson.present) {
      map['category_ids_json'] = Variable<String>(categoryIdsJson.value);
    }
    if (letterMode.present) {
      map['letter_mode'] = Variable<String>(letterMode.value);
    }
    if (miniRoundSeconds.present) {
      map['mini_round_seconds'] = Variable<int>(miniRoundSeconds.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<String>(difficulty.value);
    }
    if (validationPolicy.present) {
      map['validation_policy'] = Variable<String>(validationPolicy.value);
    }
    if (pauseEnabled.present) {
      map['pause_enabled'] = Variable<bool>(pauseEnabled.value);
    }
    if (lettersJson.present) {
      map['letters_json'] = Variable<String>(lettersJson.value);
    }
    if (acceptedCount.present) {
      map['accepted_count'] = Variable<int>(acceptedCount.value);
    }
    if (provisionalCount.present) {
      map['provisional_count'] = Variable<int>(provisionalCount.value);
    }
    if (invalidCount.present) {
      map['invalid_count'] = Variable<int>(invalidCount.value);
    }
    if (duplicateCount.present) {
      map['duplicate_count'] = Variable<int>(duplicateCount.value);
    }
    if (basePoints.present) {
      map['base_points'] = Variable<int>(basePoints.value);
    }
    if (multiplier.present) {
      map['multiplier'] = Variable<double>(multiplier.value);
    }
    if (finalScore.present) {
      map['final_score'] = Variable<int>(finalScore.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (elapsedMs.present) {
      map['elapsed_ms'] = Variable<int>(elapsedMs.value);
    }
    if (pausedMs.present) {
      map['paused_ms'] = Variable<int>(pausedMs.value);
    }
    if (pauseCount.present) {
      map['pause_count'] = Variable<int>(pauseCount.value);
    }
    if (verification.present) {
      map['verification'] = Variable<String>(verification.value);
    }
    if (serverFinalScore.present) {
      map['server_final_score'] = Variable<int>(serverFinalScore.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SpSessionsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('guestId: $guestId, ')
          ..write('language: $language, ')
          ..write('categoryMode: $categoryMode, ')
          ..write('categoryIdsJson: $categoryIdsJson, ')
          ..write('letterMode: $letterMode, ')
          ..write('miniRoundSeconds: $miniRoundSeconds, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('difficulty: $difficulty, ')
          ..write('validationPolicy: $validationPolicy, ')
          ..write('pauseEnabled: $pauseEnabled, ')
          ..write('lettersJson: $lettersJson, ')
          ..write('acceptedCount: $acceptedCount, ')
          ..write('provisionalCount: $provisionalCount, ')
          ..write('invalidCount: $invalidCount, ')
          ..write('duplicateCount: $duplicateCount, ')
          ..write('basePoints: $basePoints, ')
          ..write('multiplier: $multiplier, ')
          ..write('finalScore: $finalScore, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('status: $status, ')
          ..write('elapsedMs: $elapsedMs, ')
          ..write('pausedMs: $pausedMs, ')
          ..write('pauseCount: $pauseCount, ')
          ..write('verification: $verification, ')
          ..write('serverFinalScore: $serverFinalScore, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SpAnswersTable extends SpAnswers with TableInfo<$SpAnswersTable, AnswerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SpAnswersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta('sessionId');
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES sp_sessions (id) ON DELETE CASCADE'),
  );
  static const VerificationMeta _rawAnswerMeta = const VerificationMeta('rawAnswer');
  @override
  late final GeneratedColumn<String> rawAnswer = GeneratedColumn<String>(
    'raw_answer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _normalizedMeta = const VerificationMeta('normalized');
  @override
  late final GeneratedColumn<String> normalized = GeneratedColumn<String>(
    'normalized',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _identityMeta = const VerificationMeta('identity');
  @override
  late final GeneratedColumn<String> identity = GeneratedColumn<String>(
    'identity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _letterMeta = const VerificationMeta('letter');
  @override
  late final GeneratedColumn<String> letter = GeneratedColumn<String>(
    'letter',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta('categoryId');
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pointsMeta = const VerificationMeta('points');
  @override
  late final GeneratedColumn<int> points = GeneratedColumn<int>(
    'points',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _offsetMsMeta = const VerificationMeta('offsetMs');
  @override
  late final GeneratedColumn<int> offsetMs = GeneratedColumn<int>(
    'offset_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    rawAnswer,
    normalized,
    identity,
    letter,
    categoryId,
    status,
    points,
    offsetMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sp_answers';
  @override
  VerificationContext validateIntegrity(Insertable<AnswerRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(_sessionIdMeta, sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta));
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('raw_answer')) {
      context.handle(_rawAnswerMeta, rawAnswer.isAcceptableOrUnknown(data['raw_answer']!, _rawAnswerMeta));
    } else if (isInserting) {
      context.missing(_rawAnswerMeta);
    }
    if (data.containsKey('normalized')) {
      context.handle(_normalizedMeta, normalized.isAcceptableOrUnknown(data['normalized']!, _normalizedMeta));
    } else if (isInserting) {
      context.missing(_normalizedMeta);
    }
    if (data.containsKey('identity')) {
      context.handle(_identityMeta, identity.isAcceptableOrUnknown(data['identity']!, _identityMeta));
    } else if (isInserting) {
      context.missing(_identityMeta);
    }
    if (data.containsKey('letter')) {
      context.handle(_letterMeta, letter.isAcceptableOrUnknown(data['letter']!, _letterMeta));
    } else if (isInserting) {
      context.missing(_letterMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(_categoryIdMeta, categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta, status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('points')) {
      context.handle(_pointsMeta, points.isAcceptableOrUnknown(data['points']!, _pointsMeta));
    } else if (isInserting) {
      context.missing(_pointsMeta);
    }
    if (data.containsKey('offset_ms')) {
      context.handle(_offsetMsMeta, offsetMs.isAcceptableOrUnknown(data['offset_ms']!, _offsetMsMeta));
    } else if (isInserting) {
      context.missing(_offsetMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AnswerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AnswerRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      sessionId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}session_id'])!,
      rawAnswer: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}raw_answer'])!,
      normalized: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}normalized'])!,
      identity: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}identity'])!,
      letter: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}letter'])!,
      categoryId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}category_id']),
      status: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      points: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}points'])!,
      offsetMs: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}offset_ms'])!,
    );
  }

  @override
  $SpAnswersTable createAlias(String alias) {
    return $SpAnswersTable(attachedDatabase, alias);
  }
}

class AnswerRow extends DataClass implements Insertable<AnswerRow> {
  final String id;
  final String sessionId;
  final String rawAnswer;
  final String normalized;
  final String identity;
  final String letter;
  final String? categoryId;
  final String status;
  final int points;
  final int offsetMs;
  const AnswerRow({
    required this.id,
    required this.sessionId,
    required this.rawAnswer,
    required this.normalized,
    required this.identity,
    required this.letter,
    this.categoryId,
    required this.status,
    required this.points,
    required this.offsetMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['session_id'] = Variable<String>(sessionId);
    map['raw_answer'] = Variable<String>(rawAnswer);
    map['normalized'] = Variable<String>(normalized);
    map['identity'] = Variable<String>(identity);
    map['letter'] = Variable<String>(letter);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    map['status'] = Variable<String>(status);
    map['points'] = Variable<int>(points);
    map['offset_ms'] = Variable<int>(offsetMs);
    return map;
  }

  SpAnswersCompanion toCompanion(bool nullToAbsent) {
    return SpAnswersCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      rawAnswer: Value(rawAnswer),
      normalized: Value(normalized),
      identity: Value(identity),
      letter: Value(letter),
      categoryId: categoryId == null && nullToAbsent ? const Value.absent() : Value(categoryId),
      status: Value(status),
      points: Value(points),
      offsetMs: Value(offsetMs),
    );
  }

  factory AnswerRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AnswerRow(
      id: serializer.fromJson<String>(json['id']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      rawAnswer: serializer.fromJson<String>(json['rawAnswer']),
      normalized: serializer.fromJson<String>(json['normalized']),
      identity: serializer.fromJson<String>(json['identity']),
      letter: serializer.fromJson<String>(json['letter']),
      categoryId: serializer.fromJson<String?>(json['categoryId']),
      status: serializer.fromJson<String>(json['status']),
      points: serializer.fromJson<int>(json['points']),
      offsetMs: serializer.fromJson<int>(json['offsetMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sessionId': serializer.toJson<String>(sessionId),
      'rawAnswer': serializer.toJson<String>(rawAnswer),
      'normalized': serializer.toJson<String>(normalized),
      'identity': serializer.toJson<String>(identity),
      'letter': serializer.toJson<String>(letter),
      'categoryId': serializer.toJson<String?>(categoryId),
      'status': serializer.toJson<String>(status),
      'points': serializer.toJson<int>(points),
      'offsetMs': serializer.toJson<int>(offsetMs),
    };
  }

  AnswerRow copyWith({
    String? id,
    String? sessionId,
    String? rawAnswer,
    String? normalized,
    String? identity,
    String? letter,
    Value<String?> categoryId = const Value.absent(),
    String? status,
    int? points,
    int? offsetMs,
  }) => AnswerRow(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    rawAnswer: rawAnswer ?? this.rawAnswer,
    normalized: normalized ?? this.normalized,
    identity: identity ?? this.identity,
    letter: letter ?? this.letter,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    status: status ?? this.status,
    points: points ?? this.points,
    offsetMs: offsetMs ?? this.offsetMs,
  );
  AnswerRow copyWithCompanion(SpAnswersCompanion data) {
    return AnswerRow(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      rawAnswer: data.rawAnswer.present ? data.rawAnswer.value : this.rawAnswer,
      normalized: data.normalized.present ? data.normalized.value : this.normalized,
      identity: data.identity.present ? data.identity.value : this.identity,
      letter: data.letter.present ? data.letter.value : this.letter,
      categoryId: data.categoryId.present ? data.categoryId.value : this.categoryId,
      status: data.status.present ? data.status.value : this.status,
      points: data.points.present ? data.points.value : this.points,
      offsetMs: data.offsetMs.present ? data.offsetMs.value : this.offsetMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AnswerRow(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('rawAnswer: $rawAnswer, ')
          ..write('normalized: $normalized, ')
          ..write('identity: $identity, ')
          ..write('letter: $letter, ')
          ..write('categoryId: $categoryId, ')
          ..write('status: $status, ')
          ..write('points: $points, ')
          ..write('offsetMs: $offsetMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, sessionId, rawAnswer, normalized, identity, letter, categoryId, status, points, offsetMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AnswerRow &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.rawAnswer == this.rawAnswer &&
          other.normalized == this.normalized &&
          other.identity == this.identity &&
          other.letter == this.letter &&
          other.categoryId == this.categoryId &&
          other.status == this.status &&
          other.points == this.points &&
          other.offsetMs == this.offsetMs);
}

class SpAnswersCompanion extends UpdateCompanion<AnswerRow> {
  final Value<String> id;
  final Value<String> sessionId;
  final Value<String> rawAnswer;
  final Value<String> normalized;
  final Value<String> identity;
  final Value<String> letter;
  final Value<String?> categoryId;
  final Value<String> status;
  final Value<int> points;
  final Value<int> offsetMs;
  final Value<int> rowid;
  const SpAnswersCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.rawAnswer = const Value.absent(),
    this.normalized = const Value.absent(),
    this.identity = const Value.absent(),
    this.letter = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.status = const Value.absent(),
    this.points = const Value.absent(),
    this.offsetMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SpAnswersCompanion.insert({
    required String id,
    required String sessionId,
    required String rawAnswer,
    required String normalized,
    required String identity,
    required String letter,
    this.categoryId = const Value.absent(),
    required String status,
    required int points,
    required int offsetMs,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sessionId = Value(sessionId),
       rawAnswer = Value(rawAnswer),
       normalized = Value(normalized),
       identity = Value(identity),
       letter = Value(letter),
       status = Value(status),
       points = Value(points),
       offsetMs = Value(offsetMs);
  static Insertable<AnswerRow> custom({
    Expression<String>? id,
    Expression<String>? sessionId,
    Expression<String>? rawAnswer,
    Expression<String>? normalized,
    Expression<String>? identity,
    Expression<String>? letter,
    Expression<String>? categoryId,
    Expression<String>? status,
    Expression<int>? points,
    Expression<int>? offsetMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (rawAnswer != null) 'raw_answer': rawAnswer,
      if (normalized != null) 'normalized': normalized,
      if (identity != null) 'identity': identity,
      if (letter != null) 'letter': letter,
      if (categoryId != null) 'category_id': categoryId,
      if (status != null) 'status': status,
      if (points != null) 'points': points,
      if (offsetMs != null) 'offset_ms': offsetMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SpAnswersCompanion copyWith({
    Value<String>? id,
    Value<String>? sessionId,
    Value<String>? rawAnswer,
    Value<String>? normalized,
    Value<String>? identity,
    Value<String>? letter,
    Value<String?>? categoryId,
    Value<String>? status,
    Value<int>? points,
    Value<int>? offsetMs,
    Value<int>? rowid,
  }) {
    return SpAnswersCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      rawAnswer: rawAnswer ?? this.rawAnswer,
      normalized: normalized ?? this.normalized,
      identity: identity ?? this.identity,
      letter: letter ?? this.letter,
      categoryId: categoryId ?? this.categoryId,
      status: status ?? this.status,
      points: points ?? this.points,
      offsetMs: offsetMs ?? this.offsetMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (rawAnswer.present) {
      map['raw_answer'] = Variable<String>(rawAnswer.value);
    }
    if (normalized.present) {
      map['normalized'] = Variable<String>(normalized.value);
    }
    if (identity.present) {
      map['identity'] = Variable<String>(identity.value);
    }
    if (letter.present) {
      map['letter'] = Variable<String>(letter.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (points.present) {
      map['points'] = Variable<int>(points.value);
    }
    if (offsetMs.present) {
      map['offset_ms'] = Variable<int>(offsetMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SpAnswersCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('rawAnswer: $rawAnswer, ')
          ..write('normalized: $normalized, ')
          ..write('identity: $identity, ')
          ..write('letter: $letter, ')
          ..write('categoryId: $categoryId, ')
          ..write('status: $status, ')
          ..write('points: $points, ')
          ..write('offsetMs: $offsetMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncQueueTable extends SyncQueue with TableInfo<$SyncQueueTable, SyncQueueRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncQueueTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _entityTypeMeta = const VerificationMeta('entityType');
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
    'entity_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta('entityId');
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta('attempts');
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _nextAttemptAtMeta = const VerificationMeta('nextAttemptAt');
  @override
  late final GeneratedColumn<DateTime> nextAttemptAt = GeneratedColumn<DateTime>(
    'next_attempt_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta('lastError');
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, entityType, entityId, attempts, nextAttemptAt, lastError, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_queue';
  @override
  VerificationContext validateIntegrity(Insertable<SyncQueueRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('entity_type')) {
      context.handle(_entityTypeMeta, entityType.isAcceptableOrUnknown(data['entity_type']!, _entityTypeMeta));
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(_entityIdMeta, entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta));
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(_attemptsMeta, attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta));
    }
    if (data.containsKey('next_attempt_at')) {
      context.handle(
        _nextAttemptAtMeta,
        nextAttemptAt.isAcceptableOrUnknown(data['next_attempt_at']!, _nextAttemptAtMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(_lastErrorMeta, lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {entityType, entityId},
  ];
  @override
  SyncQueueRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncQueueRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      entityType: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}entity_type'])!,
      entityId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}entity_id'])!,
      attempts: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}attempts'])!,
      nextAttemptAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_attempt_at'],
      )!,
      lastError: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}last_error']),
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $SyncQueueTable createAlias(String alias) {
    return $SyncQueueTable(attachedDatabase, alias);
  }
}

class SyncQueueRow extends DataClass implements Insertable<SyncQueueRow> {
  final int id;
  final String entityType;
  final String entityId;
  final int attempts;
  final DateTime nextAttemptAt;
  final String? lastError;
  final DateTime createdAt;
  const SyncQueueRow({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.attempts,
    required this.nextAttemptAt,
    this.lastError,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['attempts'] = Variable<int>(attempts);
    map['next_attempt_at'] = Variable<DateTime>(nextAttemptAt);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SyncQueueCompanion toCompanion(bool nullToAbsent) {
    return SyncQueueCompanion(
      id: Value(id),
      entityType: Value(entityType),
      entityId: Value(entityId),
      attempts: Value(attempts),
      nextAttemptAt: Value(nextAttemptAt),
      lastError: lastError == null && nullToAbsent ? const Value.absent() : Value(lastError),
      createdAt: Value(createdAt),
    );
  }

  factory SyncQueueRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncQueueRow(
      id: serializer.fromJson<int>(json['id']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      attempts: serializer.fromJson<int>(json['attempts']),
      nextAttemptAt: serializer.fromJson<DateTime>(json['nextAttemptAt']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'attempts': serializer.toJson<int>(attempts),
      'nextAttemptAt': serializer.toJson<DateTime>(nextAttemptAt),
      'lastError': serializer.toJson<String?>(lastError),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  SyncQueueRow copyWith({
    int? id,
    String? entityType,
    String? entityId,
    int? attempts,
    DateTime? nextAttemptAt,
    Value<String?> lastError = const Value.absent(),
    DateTime? createdAt,
  }) => SyncQueueRow(
    id: id ?? this.id,
    entityType: entityType ?? this.entityType,
    entityId: entityId ?? this.entityId,
    attempts: attempts ?? this.attempts,
    nextAttemptAt: nextAttemptAt ?? this.nextAttemptAt,
    lastError: lastError.present ? lastError.value : this.lastError,
    createdAt: createdAt ?? this.createdAt,
  );
  SyncQueueRow copyWithCompanion(SyncQueueCompanion data) {
    return SyncQueueRow(
      id: data.id.present ? data.id.value : this.id,
      entityType: data.entityType.present ? data.entityType.value : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      nextAttemptAt: data.nextAttemptAt.present ? data.nextAttemptAt.value : this.nextAttemptAt,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncQueueRow(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('attempts: $attempts, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, entityType, entityId, attempts, nextAttemptAt, lastError, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncQueueRow &&
          other.id == this.id &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.attempts == this.attempts &&
          other.nextAttemptAt == this.nextAttemptAt &&
          other.lastError == this.lastError &&
          other.createdAt == this.createdAt);
}

class SyncQueueCompanion extends UpdateCompanion<SyncQueueRow> {
  final Value<int> id;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<int> attempts;
  final Value<DateTime> nextAttemptAt;
  final Value<String?> lastError;
  final Value<DateTime> createdAt;
  const SyncQueueCompanion({
    this.id = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.attempts = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  SyncQueueCompanion.insert({
    this.id = const Value.absent(),
    required String entityType,
    required String entityId,
    this.attempts = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : entityType = Value(entityType),
       entityId = Value(entityId);
  static Insertable<SyncQueueRow> custom({
    Expression<int>? id,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<int>? attempts,
    Expression<DateTime>? nextAttemptAt,
    Expression<String>? lastError,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (attempts != null) 'attempts': attempts,
      if (nextAttemptAt != null) 'next_attempt_at': nextAttemptAt,
      if (lastError != null) 'last_error': lastError,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  SyncQueueCompanion copyWith({
    Value<int>? id,
    Value<String>? entityType,
    Value<String>? entityId,
    Value<int>? attempts,
    Value<DateTime>? nextAttemptAt,
    Value<String?>? lastError,
    Value<DateTime>? createdAt,
  }) {
    return SyncQueueCompanion(
      id: id ?? this.id,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      attempts: attempts ?? this.attempts,
      nextAttemptAt: nextAttemptAt ?? this.nextAttemptAt,
      lastError: lastError ?? this.lastError,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (nextAttemptAt.present) {
      map['next_attempt_at'] = Variable<DateTime>(nextAttemptAt.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncQueueCompanion(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('attempts: $attempts, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $LocalCategoriesTable localCategories = $LocalCategoriesTable(this);
  late final $LocalWordsTable localWords = $LocalWordsTable(this);
  late final $DictionaryMetaTable dictionaryMeta = $DictionaryMetaTable(this);
  late final $SpSessionsTable spSessions = $SpSessionsTable(this);
  late final $SpAnswersTable spAnswers = $SpAnswersTable(this);
  late final $SyncQueueTable syncQueue = $SyncQueueTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables => allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    localCategories,
    localWords,
    dictionaryMeta,
    spSessions,
    spAnswers,
    syncQueue,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName('local_categories', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('local_words', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('sp_sessions', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('sp_answers', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$LocalCategoriesTableCreateCompanionBuilder = LocalCategoriesCompanion Function({
  required String id,
  Value<String?> slug,
  required String nameEn,
  required String nameMs,
  Value<String> descriptionEn,
  Value<String> descriptionMs,
  Value<String> aliasesJson,
  Value<String> icon,
  Value<String> languagesJson,
  Value<bool> isDefault,
  Value<String?> ownerId,
  Value<String> visibility,
  Value<bool> archived,
  Value<bool> isLocalOnly,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});
typedef $$LocalCategoriesTableUpdateCompanionBuilder = LocalCategoriesCompanion Function({
  Value<String> id,
  Value<String?> slug,
  Value<String> nameEn,
  Value<String> nameMs,
  Value<String> descriptionEn,
  Value<String> descriptionMs,
  Value<String> aliasesJson,
  Value<String> icon,
  Value<String> languagesJson,
  Value<bool> isDefault,
  Value<String?> ownerId,
  Value<String> visibility,
  Value<bool> archived,
  Value<bool> isLocalOnly,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

final class $$LocalCategoriesTableReferences extends BaseReferences<_$AppDatabase, $LocalCategoriesTable, CategoryRow> {
  $$LocalCategoriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$LocalWordsTable, List<WordRow>> _localWordsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.localWords, aliasName: 'local_categories__id__local_words__category_id');

  $$LocalWordsTableProcessedTableManager get localWordsRefs {
    final manager = $$LocalWordsTableTableManager(
      $_db,
      $_db.localWords,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_localWordsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$LocalCategoriesTableFilterComposer extends Composer<_$AppDatabase, $LocalCategoriesTable> {
  $$LocalCategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get slug => $composableBuilder(column: $table.slug, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nameEn =>
      $composableBuilder(column: $table.nameEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nameMs =>
      $composableBuilder(column: $table.nameMs, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get descriptionEn =>
      $composableBuilder(column: $table.descriptionEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get descriptionMs =>
      $composableBuilder(column: $table.descriptionMs, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get aliasesJson =>
      $composableBuilder(column: $table.aliasesJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get icon => $composableBuilder(column: $table.icon, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get languagesJson =>
      $composableBuilder(column: $table.languagesJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDefault =>
      $composableBuilder(column: $table.isDefault, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get visibility =>
      $composableBuilder(column: $table.visibility, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isLocalOnly =>
      $composableBuilder(column: $table.isLocalOnly, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  Expression<bool> localWordsRefs(Expression<bool> Function($$LocalWordsTableFilterComposer f) f) {
    final $$LocalWordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.localWords,
      getReferencedColumn: (t) => t.categoryId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$LocalWordsTableFilterComposer(
            $db: $db,
            $table: $db.localWords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LocalCategoriesTableOrderingComposer extends Composer<_$AppDatabase, $LocalCategoriesTable> {
  $$LocalCategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get slug =>
      $composableBuilder(column: $table.slug, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nameEn =>
      $composableBuilder(column: $table.nameEn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nameMs =>
      $composableBuilder(column: $table.nameMs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get descriptionEn =>
      $composableBuilder(column: $table.descriptionEn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get descriptionMs =>
      $composableBuilder(column: $table.descriptionMs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get aliasesJson =>
      $composableBuilder(column: $table.aliasesJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get languagesJson =>
      $composableBuilder(column: $table.languagesJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDefault =>
      $composableBuilder(column: $table.isDefault, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get visibility =>
      $composableBuilder(column: $table.visibility, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isLocalOnly =>
      $composableBuilder(column: $table.isLocalOnly, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$LocalCategoriesTableAnnotationComposer extends Composer<_$AppDatabase, $LocalCategoriesTable> {
  $$LocalCategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get slug => $composableBuilder(column: $table.slug, builder: (column) => column);

  GeneratedColumn<String> get nameEn => $composableBuilder(column: $table.nameEn, builder: (column) => column);

  GeneratedColumn<String> get nameMs => $composableBuilder(column: $table.nameMs, builder: (column) => column);

  GeneratedColumn<String> get descriptionEn =>
      $composableBuilder(column: $table.descriptionEn, builder: (column) => column);

  GeneratedColumn<String> get descriptionMs =>
      $composableBuilder(column: $table.descriptionMs, builder: (column) => column);

  GeneratedColumn<String> get aliasesJson =>
      $composableBuilder(column: $table.aliasesJson, builder: (column) => column);

  GeneratedColumn<String> get icon => $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<String> get languagesJson =>
      $composableBuilder(column: $table.languagesJson, builder: (column) => column);

  GeneratedColumn<bool> get isDefault => $composableBuilder(column: $table.isDefault, builder: (column) => column);

  GeneratedColumn<String> get ownerId => $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get visibility => $composableBuilder(column: $table.visibility, builder: (column) => column);

  GeneratedColumn<bool> get archived => $composableBuilder(column: $table.archived, builder: (column) => column);

  GeneratedColumn<bool> get isLocalOnly => $composableBuilder(column: $table.isLocalOnly, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> localWordsRefs<T extends Object>(Expression<T> Function($$LocalWordsTableAnnotationComposer a) f) {
    final $$LocalWordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.localWords,
      getReferencedColumn: (t) => t.categoryId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$LocalWordsTableAnnotationComposer(
            $db: $db,
            $table: $db.localWords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LocalCategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalCategoriesTable,
          CategoryRow,
          $$LocalCategoriesTableFilterComposer,
          $$LocalCategoriesTableOrderingComposer,
          $$LocalCategoriesTableAnnotationComposer,
          $$LocalCategoriesTableCreateCompanionBuilder,
          $$LocalCategoriesTableUpdateCompanionBuilder,
          (CategoryRow, $$LocalCategoriesTableReferences),
          CategoryRow,
          PrefetchHooks Function({bool localWordsRefs})
        > {
  $$LocalCategoriesTableTableManager(_$AppDatabase db, $LocalCategoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$LocalCategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$LocalCategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$LocalCategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> slug = const Value.absent(),
                Value<String> nameEn = const Value.absent(),
                Value<String> nameMs = const Value.absent(),
                Value<String> descriptionEn = const Value.absent(),
                Value<String> descriptionMs = const Value.absent(),
                Value<String> aliasesJson = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<String> languagesJson = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<String> visibility = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<bool> isLocalOnly = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalCategoriesCompanion(
                id: id,
                slug: slug,
                nameEn: nameEn,
                nameMs: nameMs,
                descriptionEn: descriptionEn,
                descriptionMs: descriptionMs,
                aliasesJson: aliasesJson,
                icon: icon,
                languagesJson: languagesJson,
                isDefault: isDefault,
                ownerId: ownerId,
                visibility: visibility,
                archived: archived,
                isLocalOnly: isLocalOnly,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> slug = const Value.absent(),
                required String nameEn,
                required String nameMs,
                Value<String> descriptionEn = const Value.absent(),
                Value<String> descriptionMs = const Value.absent(),
                Value<String> aliasesJson = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<String> languagesJson = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<String> visibility = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<bool> isLocalOnly = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalCategoriesCompanion.insert(
                id: id,
                slug: slug,
                nameEn: nameEn,
                nameMs: nameMs,
                descriptionEn: descriptionEn,
                descriptionMs: descriptionMs,
                aliasesJson: aliasesJson,
                icon: icon,
                languagesJson: languagesJson,
                isDefault: isDefault,
                ownerId: ownerId,
                visibility: visibility,
                archived: archived,
                isLocalOnly: isLocalOnly,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalCategoriesTable, CategoryRow>(table),
                  $$LocalCategoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({localWordsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (localWordsRefs) db.localWords],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (localWordsRefs)
                    await $_getPrefetchedDataByColumns<CategoryRow, $LocalCategoriesTable, WordRow, $LocalWordsTable>(
                      currentTable: table,
                      referencedTable: $$LocalCategoriesTableReferences._localWordsRefsTable(db),
                      managerFromTypedResult: (p0) => $$LocalCategoriesTableReferences(db, table, p0).localWordsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'category_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$LocalCategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalCategoriesTable,
      CategoryRow,
      $$LocalCategoriesTableFilterComposer,
      $$LocalCategoriesTableOrderingComposer,
      $$LocalCategoriesTableAnnotationComposer,
      $$LocalCategoriesTableCreateCompanionBuilder,
      $$LocalCategoriesTableUpdateCompanionBuilder,
      (CategoryRow, $$LocalCategoriesTableReferences),
      CategoryRow,
      PrefetchHooks Function({bool localWordsRefs})
    >;
typedef $$LocalWordsTableCreateCompanionBuilder = LocalWordsCompanion Function({
  Value<int> id,
  required String categoryId,
  required String language,
  required String word,
  required String canonicalWord,
  Value<bool> isAlias,
});
typedef $$LocalWordsTableUpdateCompanionBuilder = LocalWordsCompanion Function({
  Value<int> id,
  Value<String> categoryId,
  Value<String> language,
  Value<String> word,
  Value<String> canonicalWord,
  Value<bool> isAlias,
});

final class $$LocalWordsTableReferences extends BaseReferences<_$AppDatabase, $LocalWordsTable, WordRow> {
  $$LocalWordsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $LocalCategoriesTable _categoryIdTable(_$AppDatabase db) =>
      db.localCategories.createAlias('local_words__category_id__local_categories__id');

  $$LocalCategoriesTableProcessedTableManager get categoryId {
    final $_column = $_itemColumn<String>('category_id')!;

    final manager = $$LocalCategoriesTableTableManager(
      $_db,
      $_db.localCategories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$LocalWordsTableFilterComposer extends Composer<_$AppDatabase, $LocalWordsTable> {
  $$LocalWordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get word => $composableBuilder(column: $table.word, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get canonicalWord =>
      $composableBuilder(column: $table.canonicalWord, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isAlias =>
      $composableBuilder(column: $table.isAlias, builder: (column) => ColumnFilters(column));

  $$LocalCategoriesTableFilterComposer get categoryId {
    final $$LocalCategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.localCategories,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$LocalCategoriesTableFilterComposer(
            $db: $db,
            $table: $db.localCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LocalWordsTableOrderingComposer extends Composer<_$AppDatabase, $LocalWordsTable> {
  $$LocalWordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get word =>
      $composableBuilder(column: $table.word, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get canonicalWord =>
      $composableBuilder(column: $table.canonicalWord, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isAlias =>
      $composableBuilder(column: $table.isAlias, builder: (column) => ColumnOrderings(column));

  $$LocalCategoriesTableOrderingComposer get categoryId {
    final $$LocalCategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.localCategories,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$LocalCategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.localCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LocalWordsTableAnnotationComposer extends Composer<_$AppDatabase, $LocalWordsTable> {
  $$LocalWordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get language => $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<String> get word => $composableBuilder(column: $table.word, builder: (column) => column);

  GeneratedColumn<String> get canonicalWord =>
      $composableBuilder(column: $table.canonicalWord, builder: (column) => column);

  GeneratedColumn<bool> get isAlias => $composableBuilder(column: $table.isAlias, builder: (column) => column);

  $$LocalCategoriesTableAnnotationComposer get categoryId {
    final $$LocalCategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.localCategories,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$LocalCategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.localCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LocalWordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalWordsTable,
          WordRow,
          $$LocalWordsTableFilterComposer,
          $$LocalWordsTableOrderingComposer,
          $$LocalWordsTableAnnotationComposer,
          $$LocalWordsTableCreateCompanionBuilder,
          $$LocalWordsTableUpdateCompanionBuilder,
          (WordRow, $$LocalWordsTableReferences),
          WordRow,
          PrefetchHooks Function({bool categoryId})
        > {
  $$LocalWordsTableTableManager(_$AppDatabase db, $LocalWordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$LocalWordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$LocalWordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$LocalWordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<String> word = const Value.absent(),
                Value<String> canonicalWord = const Value.absent(),
                Value<bool> isAlias = const Value.absent(),
              }) => LocalWordsCompanion(
                id: id,
                categoryId: categoryId,
                language: language,
                word: word,
                canonicalWord: canonicalWord,
                isAlias: isAlias,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String categoryId,
                required String language,
                required String word,
                required String canonicalWord,
                Value<bool> isAlias = const Value.absent(),
              }) => LocalWordsCompanion.insert(
                id: id,
                categoryId: categoryId,
                language: language,
                word: word,
                canonicalWord: canonicalWord,
                isAlias: isAlias,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable<$LocalWordsTable, WordRow>(table), $$LocalWordsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: ({categoryId = false}) {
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
                    if (categoryId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.categoryId,
                        referencedTable: $$LocalWordsTableReferences._categoryIdTable(db),
                        referencedColumn: $$LocalWordsTableReferences._categoryIdTable(db).id,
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

typedef $$LocalWordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalWordsTable,
      WordRow,
      $$LocalWordsTableFilterComposer,
      $$LocalWordsTableOrderingComposer,
      $$LocalWordsTableAnnotationComposer,
      $$LocalWordsTableCreateCompanionBuilder,
      $$LocalWordsTableUpdateCompanionBuilder,
      (WordRow, $$LocalWordsTableReferences),
      WordRow,
      PrefetchHooks Function({bool categoryId})
    >;
typedef $$DictionaryMetaTableCreateCompanionBuilder = DictionaryMetaCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$DictionaryMetaTableUpdateCompanionBuilder = DictionaryMetaCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$DictionaryMetaTableFilterComposer extends Composer<_$AppDatabase, $DictionaryMetaTable> {
  $$DictionaryMetaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => ColumnFilters(column));
}

class $$DictionaryMetaTableOrderingComposer extends Composer<_$AppDatabase, $DictionaryMetaTable> {
  $$DictionaryMetaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => ColumnOrderings(column));
}

class $$DictionaryMetaTableAnnotationComposer extends Composer<_$AppDatabase, $DictionaryMetaTable> {
  $$DictionaryMetaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key => $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value => $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$DictionaryMetaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DictionaryMetaTable,
          MetaRow,
          $$DictionaryMetaTableFilterComposer,
          $$DictionaryMetaTableOrderingComposer,
          $$DictionaryMetaTableAnnotationComposer,
          $$DictionaryMetaTableCreateCompanionBuilder,
          $$DictionaryMetaTableUpdateCompanionBuilder,
          (MetaRow, BaseReferences<_$AppDatabase, $DictionaryMetaTable, MetaRow>),
          MetaRow,
          PrefetchHooks Function()
        > {
  $$DictionaryMetaTableTableManager(_$AppDatabase db, $DictionaryMetaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$DictionaryMetaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$DictionaryMetaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$DictionaryMetaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => DictionaryMetaCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => DictionaryMetaCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DictionaryMetaTable, MetaRow>(table),
                  BaseReferences<_$AppDatabase, $DictionaryMetaTable, MetaRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DictionaryMetaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DictionaryMetaTable,
      MetaRow,
      $$DictionaryMetaTableFilterComposer,
      $$DictionaryMetaTableOrderingComposer,
      $$DictionaryMetaTableAnnotationComposer,
      $$DictionaryMetaTableCreateCompanionBuilder,
      $$DictionaryMetaTableUpdateCompanionBuilder,
      (MetaRow, BaseReferences<_$AppDatabase, $DictionaryMetaTable, MetaRow>),
      MetaRow,
      PrefetchHooks Function()
    >;
typedef $$SpSessionsTableCreateCompanionBuilder = SpSessionsCompanion Function({
  required String id,
  Value<String?> userId,
  required String guestId,
  required String language,
  required String categoryMode,
  required String categoryIdsJson,
  required String letterMode,
  Value<int?> miniRoundSeconds,
  required int durationSeconds,
  required String difficulty,
  required String validationPolicy,
  Value<bool> pauseEnabled,
  Value<String> lettersJson,
  Value<int> acceptedCount,
  Value<int> provisionalCount,
  Value<int> invalidCount,
  Value<int> duplicateCount,
  Value<int> basePoints,
  required double multiplier,
  Value<int> finalScore,
  required DateTime startedAt,
  Value<DateTime?> completedAt,
  Value<String> status,
  Value<int> elapsedMs,
  Value<int> pausedMs,
  Value<int> pauseCount,
  Value<String> verification,
  Value<int?> serverFinalScore,
  Value<String> syncStatus,
  Value<int> rowid,
});
typedef $$SpSessionsTableUpdateCompanionBuilder = SpSessionsCompanion Function({
  Value<String> id,
  Value<String?> userId,
  Value<String> guestId,
  Value<String> language,
  Value<String> categoryMode,
  Value<String> categoryIdsJson,
  Value<String> letterMode,
  Value<int?> miniRoundSeconds,
  Value<int> durationSeconds,
  Value<String> difficulty,
  Value<String> validationPolicy,
  Value<bool> pauseEnabled,
  Value<String> lettersJson,
  Value<int> acceptedCount,
  Value<int> provisionalCount,
  Value<int> invalidCount,
  Value<int> duplicateCount,
  Value<int> basePoints,
  Value<double> multiplier,
  Value<int> finalScore,
  Value<DateTime> startedAt,
  Value<DateTime?> completedAt,
  Value<String> status,
  Value<int> elapsedMs,
  Value<int> pausedMs,
  Value<int> pauseCount,
  Value<String> verification,
  Value<int?> serverFinalScore,
  Value<String> syncStatus,
  Value<int> rowid,
});

final class $$SpSessionsTableReferences extends BaseReferences<_$AppDatabase, $SpSessionsTable, SessionRow> {
  $$SpSessionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SpAnswersTable, List<AnswerRow>> _spAnswersRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.spAnswers, aliasName: 'sp_sessions__id__sp_answers__session_id');

  $$SpAnswersTableProcessedTableManager get spAnswersRefs {
    final manager = $$SpAnswersTableTableManager(
      $_db,
      $_db.spAnswers,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_spAnswersRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$SpSessionsTableFilterComposer extends Composer<_$AppDatabase, $SpSessionsTable> {
  $$SpSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get guestId =>
      $composableBuilder(column: $table.guestId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get categoryMode =>
      $composableBuilder(column: $table.categoryMode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get categoryIdsJson =>
      $composableBuilder(column: $table.categoryIdsJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get letterMode =>
      $composableBuilder(column: $table.letterMode, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get miniRoundSeconds =>
      $composableBuilder(column: $table.miniRoundSeconds, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get durationSeconds =>
      $composableBuilder(column: $table.durationSeconds, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get difficulty =>
      $composableBuilder(column: $table.difficulty, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get validationPolicy =>
      $composableBuilder(column: $table.validationPolicy, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get pauseEnabled =>
      $composableBuilder(column: $table.pauseEnabled, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lettersJson =>
      $composableBuilder(column: $table.lettersJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get acceptedCount =>
      $composableBuilder(column: $table.acceptedCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get provisionalCount =>
      $composableBuilder(column: $table.provisionalCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get invalidCount =>
      $composableBuilder(column: $table.invalidCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get duplicateCount =>
      $composableBuilder(column: $table.duplicateCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get basePoints =>
      $composableBuilder(column: $table.basePoints, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get multiplier =>
      $composableBuilder(column: $table.multiplier, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get finalScore =>
      $composableBuilder(column: $table.finalScore, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get completedAt =>
      $composableBuilder(column: $table.completedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get elapsedMs =>
      $composableBuilder(column: $table.elapsedMs, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get pausedMs =>
      $composableBuilder(column: $table.pausedMs, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get pauseCount =>
      $composableBuilder(column: $table.pauseCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get verification =>
      $composableBuilder(column: $table.verification, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get serverFinalScore =>
      $composableBuilder(column: $table.serverFinalScore, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncStatus =>
      $composableBuilder(column: $table.syncStatus, builder: (column) => ColumnFilters(column));

  Expression<bool> spAnswersRefs(Expression<bool> Function($$SpAnswersTableFilterComposer f) f) {
    final $$SpAnswersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.spAnswers,
      getReferencedColumn: (t) => t.sessionId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$SpAnswersTableFilterComposer(
            $db: $db,
            $table: $db.spAnswers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SpSessionsTableOrderingComposer extends Composer<_$AppDatabase, $SpSessionsTable> {
  $$SpSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get guestId =>
      $composableBuilder(column: $table.guestId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get categoryMode =>
      $composableBuilder(column: $table.categoryMode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get categoryIdsJson =>
      $composableBuilder(column: $table.categoryIdsJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get letterMode =>
      $composableBuilder(column: $table.letterMode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get miniRoundSeconds =>
      $composableBuilder(column: $table.miniRoundSeconds, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get durationSeconds =>
      $composableBuilder(column: $table.durationSeconds, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get difficulty =>
      $composableBuilder(column: $table.difficulty, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get validationPolicy =>
      $composableBuilder(column: $table.validationPolicy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get pauseEnabled =>
      $composableBuilder(column: $table.pauseEnabled, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lettersJson =>
      $composableBuilder(column: $table.lettersJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get acceptedCount =>
      $composableBuilder(column: $table.acceptedCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get provisionalCount =>
      $composableBuilder(column: $table.provisionalCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get invalidCount =>
      $composableBuilder(column: $table.invalidCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get duplicateCount =>
      $composableBuilder(column: $table.duplicateCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get basePoints =>
      $composableBuilder(column: $table.basePoints, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get multiplier =>
      $composableBuilder(column: $table.multiplier, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get finalScore =>
      $composableBuilder(column: $table.finalScore, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get completedAt =>
      $composableBuilder(column: $table.completedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get elapsedMs =>
      $composableBuilder(column: $table.elapsedMs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get pausedMs =>
      $composableBuilder(column: $table.pausedMs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get pauseCount =>
      $composableBuilder(column: $table.pauseCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get verification =>
      $composableBuilder(column: $table.verification, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get serverFinalScore =>
      $composableBuilder(column: $table.serverFinalScore, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncStatus =>
      $composableBuilder(column: $table.syncStatus, builder: (column) => ColumnOrderings(column));
}

class $$SpSessionsTableAnnotationComposer extends Composer<_$AppDatabase, $SpSessionsTable> {
  $$SpSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId => $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get guestId => $composableBuilder(column: $table.guestId, builder: (column) => column);

  GeneratedColumn<String> get language => $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<String> get categoryMode =>
      $composableBuilder(column: $table.categoryMode, builder: (column) => column);

  GeneratedColumn<String> get categoryIdsJson =>
      $composableBuilder(column: $table.categoryIdsJson, builder: (column) => column);

  GeneratedColumn<String> get letterMode => $composableBuilder(column: $table.letterMode, builder: (column) => column);

  GeneratedColumn<int> get miniRoundSeconds =>
      $composableBuilder(column: $table.miniRoundSeconds, builder: (column) => column);

  GeneratedColumn<int> get durationSeconds =>
      $composableBuilder(column: $table.durationSeconds, builder: (column) => column);

  GeneratedColumn<String> get difficulty => $composableBuilder(column: $table.difficulty, builder: (column) => column);

  GeneratedColumn<String> get validationPolicy =>
      $composableBuilder(column: $table.validationPolicy, builder: (column) => column);

  GeneratedColumn<bool> get pauseEnabled =>
      $composableBuilder(column: $table.pauseEnabled, builder: (column) => column);

  GeneratedColumn<String> get lettersJson =>
      $composableBuilder(column: $table.lettersJson, builder: (column) => column);

  GeneratedColumn<int> get acceptedCount =>
      $composableBuilder(column: $table.acceptedCount, builder: (column) => column);

  GeneratedColumn<int> get provisionalCount =>
      $composableBuilder(column: $table.provisionalCount, builder: (column) => column);

  GeneratedColumn<int> get invalidCount => $composableBuilder(column: $table.invalidCount, builder: (column) => column);

  GeneratedColumn<int> get duplicateCount =>
      $composableBuilder(column: $table.duplicateCount, builder: (column) => column);

  GeneratedColumn<int> get basePoints => $composableBuilder(column: $table.basePoints, builder: (column) => column);

  GeneratedColumn<double> get multiplier => $composableBuilder(column: $table.multiplier, builder: (column) => column);

  GeneratedColumn<int> get finalScore => $composableBuilder(column: $table.finalScore, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt => $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt =>
      $composableBuilder(column: $table.completedAt, builder: (column) => column);

  GeneratedColumn<String> get status => $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get elapsedMs => $composableBuilder(column: $table.elapsedMs, builder: (column) => column);

  GeneratedColumn<int> get pausedMs => $composableBuilder(column: $table.pausedMs, builder: (column) => column);

  GeneratedColumn<int> get pauseCount => $composableBuilder(column: $table.pauseCount, builder: (column) => column);

  GeneratedColumn<String> get verification =>
      $composableBuilder(column: $table.verification, builder: (column) => column);

  GeneratedColumn<int> get serverFinalScore =>
      $composableBuilder(column: $table.serverFinalScore, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(column: $table.syncStatus, builder: (column) => column);

  Expression<T> spAnswersRefs<T extends Object>(Expression<T> Function($$SpAnswersTableAnnotationComposer a) f) {
    final $$SpAnswersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.spAnswers,
      getReferencedColumn: (t) => t.sessionId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$SpAnswersTableAnnotationComposer(
            $db: $db,
            $table: $db.spAnswers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SpSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SpSessionsTable,
          SessionRow,
          $$SpSessionsTableFilterComposer,
          $$SpSessionsTableOrderingComposer,
          $$SpSessionsTableAnnotationComposer,
          $$SpSessionsTableCreateCompanionBuilder,
          $$SpSessionsTableUpdateCompanionBuilder,
          (SessionRow, $$SpSessionsTableReferences),
          SessionRow,
          PrefetchHooks Function({bool spAnswersRefs})
        > {
  $$SpSessionsTableTableManager(_$AppDatabase db, $SpSessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$SpSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$SpSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$SpSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> userId = const Value.absent(),
                Value<String> guestId = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<String> categoryMode = const Value.absent(),
                Value<String> categoryIdsJson = const Value.absent(),
                Value<String> letterMode = const Value.absent(),
                Value<int?> miniRoundSeconds = const Value.absent(),
                Value<int> durationSeconds = const Value.absent(),
                Value<String> difficulty = const Value.absent(),
                Value<String> validationPolicy = const Value.absent(),
                Value<bool> pauseEnabled = const Value.absent(),
                Value<String> lettersJson = const Value.absent(),
                Value<int> acceptedCount = const Value.absent(),
                Value<int> provisionalCount = const Value.absent(),
                Value<int> invalidCount = const Value.absent(),
                Value<int> duplicateCount = const Value.absent(),
                Value<int> basePoints = const Value.absent(),
                Value<double> multiplier = const Value.absent(),
                Value<int> finalScore = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> elapsedMs = const Value.absent(),
                Value<int> pausedMs = const Value.absent(),
                Value<int> pauseCount = const Value.absent(),
                Value<String> verification = const Value.absent(),
                Value<int?> serverFinalScore = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SpSessionsCompanion(
                id: id,
                userId: userId,
                guestId: guestId,
                language: language,
                categoryMode: categoryMode,
                categoryIdsJson: categoryIdsJson,
                letterMode: letterMode,
                miniRoundSeconds: miniRoundSeconds,
                durationSeconds: durationSeconds,
                difficulty: difficulty,
                validationPolicy: validationPolicy,
                pauseEnabled: pauseEnabled,
                lettersJson: lettersJson,
                acceptedCount: acceptedCount,
                provisionalCount: provisionalCount,
                invalidCount: invalidCount,
                duplicateCount: duplicateCount,
                basePoints: basePoints,
                multiplier: multiplier,
                finalScore: finalScore,
                startedAt: startedAt,
                completedAt: completedAt,
                status: status,
                elapsedMs: elapsedMs,
                pausedMs: pausedMs,
                pauseCount: pauseCount,
                verification: verification,
                serverFinalScore: serverFinalScore,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> userId = const Value.absent(),
                required String guestId,
                required String language,
                required String categoryMode,
                required String categoryIdsJson,
                required String letterMode,
                Value<int?> miniRoundSeconds = const Value.absent(),
                required int durationSeconds,
                required String difficulty,
                required String validationPolicy,
                Value<bool> pauseEnabled = const Value.absent(),
                Value<String> lettersJson = const Value.absent(),
                Value<int> acceptedCount = const Value.absent(),
                Value<int> provisionalCount = const Value.absent(),
                Value<int> invalidCount = const Value.absent(),
                Value<int> duplicateCount = const Value.absent(),
                Value<int> basePoints = const Value.absent(),
                required double multiplier,
                Value<int> finalScore = const Value.absent(),
                required DateTime startedAt,
                Value<DateTime?> completedAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> elapsedMs = const Value.absent(),
                Value<int> pausedMs = const Value.absent(),
                Value<int> pauseCount = const Value.absent(),
                Value<String> verification = const Value.absent(),
                Value<int?> serverFinalScore = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SpSessionsCompanion.insert(
                id: id,
                userId: userId,
                guestId: guestId,
                language: language,
                categoryMode: categoryMode,
                categoryIdsJson: categoryIdsJson,
                letterMode: letterMode,
                miniRoundSeconds: miniRoundSeconds,
                durationSeconds: durationSeconds,
                difficulty: difficulty,
                validationPolicy: validationPolicy,
                pauseEnabled: pauseEnabled,
                lettersJson: lettersJson,
                acceptedCount: acceptedCount,
                provisionalCount: provisionalCount,
                invalidCount: invalidCount,
                duplicateCount: duplicateCount,
                basePoints: basePoints,
                multiplier: multiplier,
                finalScore: finalScore,
                startedAt: startedAt,
                completedAt: completedAt,
                status: status,
                elapsedMs: elapsedMs,
                pausedMs: pausedMs,
                pauseCount: pauseCount,
                verification: verification,
                serverFinalScore: serverFinalScore,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable<$SpSessionsTable, SessionRow>(table), $$SpSessionsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: ({spAnswersRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (spAnswersRefs) db.spAnswers],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (spAnswersRefs)
                    await $_getPrefetchedDataByColumns<SessionRow, $SpSessionsTable, AnswerRow, $SpAnswersTable>(
                      currentTable: table,
                      referencedTable: $$SpSessionsTableReferences._spAnswersRefsTable(db),
                      managerFromTypedResult: (p0) => $$SpSessionsTableReferences(db, table, p0).spAnswersRefs,
                      currentColumn: 'id',
                      referencedColumn: 'session_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$SpSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SpSessionsTable,
      SessionRow,
      $$SpSessionsTableFilterComposer,
      $$SpSessionsTableOrderingComposer,
      $$SpSessionsTableAnnotationComposer,
      $$SpSessionsTableCreateCompanionBuilder,
      $$SpSessionsTableUpdateCompanionBuilder,
      (SessionRow, $$SpSessionsTableReferences),
      SessionRow,
      PrefetchHooks Function({bool spAnswersRefs})
    >;
typedef $$SpAnswersTableCreateCompanionBuilder = SpAnswersCompanion Function({
  required String id,
  required String sessionId,
  required String rawAnswer,
  required String normalized,
  required String identity,
  required String letter,
  Value<String?> categoryId,
  required String status,
  required int points,
  required int offsetMs,
  Value<int> rowid,
});
typedef $$SpAnswersTableUpdateCompanionBuilder = SpAnswersCompanion Function({
  Value<String> id,
  Value<String> sessionId,
  Value<String> rawAnswer,
  Value<String> normalized,
  Value<String> identity,
  Value<String> letter,
  Value<String?> categoryId,
  Value<String> status,
  Value<int> points,
  Value<int> offsetMs,
  Value<int> rowid,
});

final class $$SpAnswersTableReferences extends BaseReferences<_$AppDatabase, $SpAnswersTable, AnswerRow> {
  $$SpAnswersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SpSessionsTable _sessionIdTable(_$AppDatabase db) =>
      db.spSessions.createAlias('sp_answers__session_id__sp_sessions__id');

  $$SpSessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<String>('session_id')!;

    final manager = $$SpSessionsTableTableManager($_db, $_db.spSessions).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$SpAnswersTableFilterComposer extends Composer<_$AppDatabase, $SpAnswersTable> {
  $$SpAnswersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get rawAnswer =>
      $composableBuilder(column: $table.rawAnswer, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get normalized =>
      $composableBuilder(column: $table.normalized, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get identity =>
      $composableBuilder(column: $table.identity, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get letter =>
      $composableBuilder(column: $table.letter, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get categoryId =>
      $composableBuilder(column: $table.categoryId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get points =>
      $composableBuilder(column: $table.points, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get offsetMs =>
      $composableBuilder(column: $table.offsetMs, builder: (column) => ColumnFilters(column));

  $$SpSessionsTableFilterComposer get sessionId {
    final $$SpSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.spSessions,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$SpSessionsTableFilterComposer(
            $db: $db,
            $table: $db.spSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SpAnswersTableOrderingComposer extends Composer<_$AppDatabase, $SpAnswersTable> {
  $$SpAnswersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get rawAnswer =>
      $composableBuilder(column: $table.rawAnswer, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get normalized =>
      $composableBuilder(column: $table.normalized, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get identity =>
      $composableBuilder(column: $table.identity, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get letter =>
      $composableBuilder(column: $table.letter, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get categoryId =>
      $composableBuilder(column: $table.categoryId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get points =>
      $composableBuilder(column: $table.points, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get offsetMs =>
      $composableBuilder(column: $table.offsetMs, builder: (column) => ColumnOrderings(column));

  $$SpSessionsTableOrderingComposer get sessionId {
    final $$SpSessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.spSessions,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$SpSessionsTableOrderingComposer(
            $db: $db,
            $table: $db.spSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SpAnswersTableAnnotationComposer extends Composer<_$AppDatabase, $SpAnswersTable> {
  $$SpAnswersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get rawAnswer => $composableBuilder(column: $table.rawAnswer, builder: (column) => column);

  GeneratedColumn<String> get normalized => $composableBuilder(column: $table.normalized, builder: (column) => column);

  GeneratedColumn<String> get identity => $composableBuilder(column: $table.identity, builder: (column) => column);

  GeneratedColumn<String> get letter => $composableBuilder(column: $table.letter, builder: (column) => column);

  GeneratedColumn<String> get categoryId => $composableBuilder(column: $table.categoryId, builder: (column) => column);

  GeneratedColumn<String> get status => $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get points => $composableBuilder(column: $table.points, builder: (column) => column);

  GeneratedColumn<int> get offsetMs => $composableBuilder(column: $table.offsetMs, builder: (column) => column);

  $$SpSessionsTableAnnotationComposer get sessionId {
    final $$SpSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.spSessions,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$SpSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.spSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SpAnswersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SpAnswersTable,
          AnswerRow,
          $$SpAnswersTableFilterComposer,
          $$SpAnswersTableOrderingComposer,
          $$SpAnswersTableAnnotationComposer,
          $$SpAnswersTableCreateCompanionBuilder,
          $$SpAnswersTableUpdateCompanionBuilder,
          (AnswerRow, $$SpAnswersTableReferences),
          AnswerRow,
          PrefetchHooks Function({bool sessionId})
        > {
  $$SpAnswersTableTableManager(_$AppDatabase db, $SpAnswersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$SpAnswersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$SpAnswersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$SpAnswersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<String> rawAnswer = const Value.absent(),
                Value<String> normalized = const Value.absent(),
                Value<String> identity = const Value.absent(),
                Value<String> letter = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> points = const Value.absent(),
                Value<int> offsetMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SpAnswersCompanion(
                id: id,
                sessionId: sessionId,
                rawAnswer: rawAnswer,
                normalized: normalized,
                identity: identity,
                letter: letter,
                categoryId: categoryId,
                status: status,
                points: points,
                offsetMs: offsetMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sessionId,
                required String rawAnswer,
                required String normalized,
                required String identity,
                required String letter,
                Value<String?> categoryId = const Value.absent(),
                required String status,
                required int points,
                required int offsetMs,
                Value<int> rowid = const Value.absent(),
              }) => SpAnswersCompanion.insert(
                id: id,
                sessionId: sessionId,
                rawAnswer: rawAnswer,
                normalized: normalized,
                identity: identity,
                letter: letter,
                categoryId: categoryId,
                status: status,
                points: points,
                offsetMs: offsetMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable<$SpAnswersTable, AnswerRow>(table), $$SpAnswersTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: ({sessionId = false}) {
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
                    if (sessionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sessionId,
                        referencedTable: $$SpAnswersTableReferences._sessionIdTable(db),
                        referencedColumn: $$SpAnswersTableReferences._sessionIdTable(db).id,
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

typedef $$SpAnswersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SpAnswersTable,
      AnswerRow,
      $$SpAnswersTableFilterComposer,
      $$SpAnswersTableOrderingComposer,
      $$SpAnswersTableAnnotationComposer,
      $$SpAnswersTableCreateCompanionBuilder,
      $$SpAnswersTableUpdateCompanionBuilder,
      (AnswerRow, $$SpAnswersTableReferences),
      AnswerRow,
      PrefetchHooks Function({bool sessionId})
    >;
typedef $$SyncQueueTableCreateCompanionBuilder = SyncQueueCompanion Function({
  Value<int> id,
  required String entityType,
  required String entityId,
  Value<int> attempts,
  Value<DateTime> nextAttemptAt,
  Value<String?> lastError,
  Value<DateTime> createdAt,
});
typedef $$SyncQueueTableUpdateCompanionBuilder = SyncQueueCompanion Function({
  Value<int> id,
  Value<String> entityType,
  Value<String> entityId,
  Value<int> attempts,
  Value<DateTime> nextAttemptAt,
  Value<String?> lastError,
  Value<DateTime> createdAt,
});

class $$SyncQueueTableFilterComposer extends Composer<_$AppDatabase, $SyncQueueTable> {
  $$SyncQueueTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entityType =>
      $composableBuilder(column: $table.entityType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get nextAttemptAt =>
      $composableBuilder(column: $table.nextAttemptAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$SyncQueueTableOrderingComposer extends Composer<_$AppDatabase, $SyncQueueTable> {
  $$SyncQueueTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityType =>
      $composableBuilder(column: $table.entityType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get nextAttemptAt =>
      $composableBuilder(column: $table.nextAttemptAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$SyncQueueTableAnnotationComposer extends Composer<_$AppDatabase, $SyncQueueTable> {
  $$SyncQueueTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(column: $table.entityType, builder: (column) => column);

  GeneratedColumn<String> get entityId => $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<int> get attempts => $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<DateTime> get nextAttemptAt =>
      $composableBuilder(column: $table.nextAttemptAt, builder: (column) => column);

  GeneratedColumn<String> get lastError => $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$SyncQueueTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncQueueTable,
          SyncQueueRow,
          $$SyncQueueTableFilterComposer,
          $$SyncQueueTableOrderingComposer,
          $$SyncQueueTableAnnotationComposer,
          $$SyncQueueTableCreateCompanionBuilder,
          $$SyncQueueTableUpdateCompanionBuilder,
          (SyncQueueRow, BaseReferences<_$AppDatabase, $SyncQueueTable, SyncQueueRow>),
          SyncQueueRow,
          PrefetchHooks Function()
        > {
  $$SyncQueueTableTableManager(_$AppDatabase db, $SyncQueueTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$SyncQueueTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$SyncQueueTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$SyncQueueTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<DateTime> nextAttemptAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => SyncQueueCompanion(
                id: id,
                entityType: entityType,
                entityId: entityId,
                attempts: attempts,
                nextAttemptAt: nextAttemptAt,
                lastError: lastError,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String entityType,
                required String entityId,
                Value<int> attempts = const Value.absent(),
                Value<DateTime> nextAttemptAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => SyncQueueCompanion.insert(
                id: id,
                entityType: entityType,
                entityId: entityId,
                attempts: attempts,
                nextAttemptAt: nextAttemptAt,
                lastError: lastError,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncQueueTable, SyncQueueRow>(table),
                  BaseReferences<_$AppDatabase, $SyncQueueTable, SyncQueueRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncQueueTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncQueueTable,
      SyncQueueRow,
      $$SyncQueueTableFilterComposer,
      $$SyncQueueTableOrderingComposer,
      $$SyncQueueTableAnnotationComposer,
      $$SyncQueueTableCreateCompanionBuilder,
      $$SyncQueueTableUpdateCompanionBuilder,
      (SyncQueueRow, BaseReferences<_$AppDatabase, $SyncQueueTable, SyncQueueRow>),
      SyncQueueRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$LocalCategoriesTableTableManager get localCategories =>
      $$LocalCategoriesTableTableManager(_db, _db.localCategories);
  $$LocalWordsTableTableManager get localWords => $$LocalWordsTableTableManager(_db, _db.localWords);
  $$DictionaryMetaTableTableManager get dictionaryMeta => $$DictionaryMetaTableTableManager(_db, _db.dictionaryMeta);
  $$SpSessionsTableTableManager get spSessions => $$SpSessionsTableTableManager(_db, _db.spSessions);
  $$SpAnswersTableTableManager get spAnswers => $$SpAnswersTableTableManager(_db, _db.spAnswers);
  $$SyncQueueTableTableManager get syncQueue => $$SyncQueueTableTableManager(_db, _db.syncQueue);
}
