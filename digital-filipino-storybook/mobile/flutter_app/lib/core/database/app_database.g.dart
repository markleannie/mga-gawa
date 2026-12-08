// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $AuthorsTable extends Authors with TableInfo<$AuthorsTable, Author> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AuthorsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _bioMeta = const VerificationMeta('bio');
  @override
  late final GeneratedColumn<String> bio = GeneratedColumn<String>(
      'bio', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  @override
  List<GeneratedColumn> get $columns => [id, name, bio];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'authors';
  @override
  VerificationContext validateIntegrity(Insertable<Author> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('bio')) {
      context.handle(
          _bioMeta, bio.isAcceptableOrUnknown(data['bio']!, _bioMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Author map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Author(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      bio: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bio'])!,
    );
  }

  @override
  $AuthorsTable createAlias(String alias) {
    return $AuthorsTable(attachedDatabase, alias);
  }
}

class Author extends DataClass implements Insertable<Author> {
  final int id;

  /// Unique so a content revision upserts the existing author row instead of
  /// creating a duplicate.
  final String name;
  final String bio;
  const Author({required this.id, required this.name, required this.bio});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['bio'] = Variable<String>(bio);
    return map;
  }

  AuthorsCompanion toCompanion(bool nullToAbsent) {
    return AuthorsCompanion(
      id: Value(id),
      name: Value(name),
      bio: Value(bio),
    );
  }

  factory Author.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Author(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      bio: serializer.fromJson<String>(json['bio']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'bio': serializer.toJson<String>(bio),
    };
  }

  Author copyWith({int? id, String? name, String? bio}) => Author(
        id: id ?? this.id,
        name: name ?? this.name,
        bio: bio ?? this.bio,
      );
  Author copyWithCompanion(AuthorsCompanion data) {
    return Author(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      bio: data.bio.present ? data.bio.value : this.bio,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Author(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('bio: $bio')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, bio);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Author &&
          other.id == this.id &&
          other.name == this.name &&
          other.bio == this.bio);
}

class AuthorsCompanion extends UpdateCompanion<Author> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> bio;
  const AuthorsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.bio = const Value.absent(),
  });
  AuthorsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.bio = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Author> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? bio,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (bio != null) 'bio': bio,
    });
  }

  AuthorsCompanion copyWith(
      {Value<int>? id, Value<String>? name, Value<String>? bio}) {
    return AuthorsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      bio: bio ?? this.bio,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (bio.present) {
      map['bio'] = Variable<String>(bio.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AuthorsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('bio: $bio')
          ..write(')'))
        .toString();
  }
}

class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, Category> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _slugMeta = const VerificationMeta('slug');
  @override
  late final GeneratedColumn<String> slug = GeneratedColumn<String>(
      'slug', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _descriptionMeta =
      const VerificationMeta('description');
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
      'description', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  @override
  List<GeneratedColumn> get $columns => [id, slug, name, description];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(Insertable<Category> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('slug')) {
      context.handle(
          _slugMeta, slug.isAcceptableOrUnknown(data['slug']!, _slugMeta));
    } else if (isInserting) {
      context.missing(_slugMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
          _descriptionMeta,
          description.isAcceptableOrUnknown(
              data['description']!, _descriptionMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Category map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Category(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      slug: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}slug'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      description: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}description'])!,
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }
}

class Category extends DataClass implements Insertable<Category> {
  final int id;
  final String slug;
  final String name;
  final String description;
  const Category(
      {required this.id,
      required this.slug,
      required this.name,
      required this.description});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['slug'] = Variable<String>(slug);
    map['name'] = Variable<String>(name);
    map['description'] = Variable<String>(description);
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      id: Value(id),
      slug: Value(slug),
      name: Value(name),
      description: Value(description),
    );
  }

  factory Category.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Category(
      id: serializer.fromJson<int>(json['id']),
      slug: serializer.fromJson<String>(json['slug']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String>(json['description']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'slug': serializer.toJson<String>(slug),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String>(description),
    };
  }

  Category copyWith(
          {int? id, String? slug, String? name, String? description}) =>
      Category(
        id: id ?? this.id,
        slug: slug ?? this.slug,
        name: name ?? this.name,
        description: description ?? this.description,
      );
  Category copyWithCompanion(CategoriesCompanion data) {
    return Category(
      id: data.id.present ? data.id.value : this.id,
      slug: data.slug.present ? data.slug.value : this.slug,
      name: data.name.present ? data.name.value : this.name,
      description:
          data.description.present ? data.description.value : this.description,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Category(')
          ..write('id: $id, ')
          ..write('slug: $slug, ')
          ..write('name: $name, ')
          ..write('description: $description')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, slug, name, description);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Category &&
          other.id == this.id &&
          other.slug == this.slug &&
          other.name == this.name &&
          other.description == this.description);
}

class CategoriesCompanion extends UpdateCompanion<Category> {
  final Value<int> id;
  final Value<String> slug;
  final Value<String> name;
  final Value<String> description;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.slug = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
  });
  CategoriesCompanion.insert({
    this.id = const Value.absent(),
    required String slug,
    required String name,
    this.description = const Value.absent(),
  })  : slug = Value(slug),
        name = Value(name);
  static Insertable<Category> custom({
    Expression<int>? id,
    Expression<String>? slug,
    Expression<String>? name,
    Expression<String>? description,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (slug != null) 'slug': slug,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
    });
  }

  CategoriesCompanion copyWith(
      {Value<int>? id,
      Value<String>? slug,
      Value<String>? name,
      Value<String>? description}) {
    return CategoriesCompanion(
      id: id ?? this.id,
      slug: slug ?? this.slug,
      name: name ?? this.name,
      description: description ?? this.description,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (slug.present) {
      map['slug'] = Variable<String>(slug.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('slug: $slug, ')
          ..write('name: $name, ')
          ..write('description: $description')
          ..write(')'))
        .toString();
  }
}

class $LanguagesTable extends Languages
    with TableInfo<$LanguagesTable, Language> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LanguagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
      'code', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nativeNameMeta =
      const VerificationMeta('nativeName');
  @override
  late final GeneratedColumn<String> nativeName = GeneratedColumn<String>(
      'native_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _isDefaultMeta =
      const VerificationMeta('isDefault');
  @override
  late final GeneratedColumn<bool> isDefault = GeneratedColumn<bool>(
      'is_default', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_default" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns => [id, code, name, nativeName, isDefault];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'languages';
  @override
  VerificationContext validateIntegrity(Insertable<Language> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('code')) {
      context.handle(
          _codeMeta, code.isAcceptableOrUnknown(data['code']!, _codeMeta));
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('native_name')) {
      context.handle(
          _nativeNameMeta,
          nativeName.isAcceptableOrUnknown(
              data['native_name']!, _nativeNameMeta));
    } else if (isInserting) {
      context.missing(_nativeNameMeta);
    }
    if (data.containsKey('is_default')) {
      context.handle(_isDefaultMeta,
          isDefault.isAcceptableOrUnknown(data['is_default']!, _isDefaultMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Language map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Language(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      code: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}code'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      nativeName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}native_name'])!,
      isDefault: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_default'])!,
    );
  }

  @override
  $LanguagesTable createAlias(String alias) {
    return $LanguagesTable(attachedDatabase, alias);
  }
}

class Language extends DataClass implements Insertable<Language> {
  final int id;
  final String code;
  final String name;
  final String nativeName;
  final bool isDefault;
  const Language(
      {required this.id,
      required this.code,
      required this.name,
      required this.nativeName,
      required this.isDefault});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['code'] = Variable<String>(code);
    map['name'] = Variable<String>(name);
    map['native_name'] = Variable<String>(nativeName);
    map['is_default'] = Variable<bool>(isDefault);
    return map;
  }

  LanguagesCompanion toCompanion(bool nullToAbsent) {
    return LanguagesCompanion(
      id: Value(id),
      code: Value(code),
      name: Value(name),
      nativeName: Value(nativeName),
      isDefault: Value(isDefault),
    );
  }

  factory Language.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Language(
      id: serializer.fromJson<int>(json['id']),
      code: serializer.fromJson<String>(json['code']),
      name: serializer.fromJson<String>(json['name']),
      nativeName: serializer.fromJson<String>(json['nativeName']),
      isDefault: serializer.fromJson<bool>(json['isDefault']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'code': serializer.toJson<String>(code),
      'name': serializer.toJson<String>(name),
      'nativeName': serializer.toJson<String>(nativeName),
      'isDefault': serializer.toJson<bool>(isDefault),
    };
  }

  Language copyWith(
          {int? id,
          String? code,
          String? name,
          String? nativeName,
          bool? isDefault}) =>
      Language(
        id: id ?? this.id,
        code: code ?? this.code,
        name: name ?? this.name,
        nativeName: nativeName ?? this.nativeName,
        isDefault: isDefault ?? this.isDefault,
      );
  Language copyWithCompanion(LanguagesCompanion data) {
    return Language(
      id: data.id.present ? data.id.value : this.id,
      code: data.code.present ? data.code.value : this.code,
      name: data.name.present ? data.name.value : this.name,
      nativeName:
          data.nativeName.present ? data.nativeName.value : this.nativeName,
      isDefault: data.isDefault.present ? data.isDefault.value : this.isDefault,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Language(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('nativeName: $nativeName, ')
          ..write('isDefault: $isDefault')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, code, name, nativeName, isDefault);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Language &&
          other.id == this.id &&
          other.code == this.code &&
          other.name == this.name &&
          other.nativeName == this.nativeName &&
          other.isDefault == this.isDefault);
}

class LanguagesCompanion extends UpdateCompanion<Language> {
  final Value<int> id;
  final Value<String> code;
  final Value<String> name;
  final Value<String> nativeName;
  final Value<bool> isDefault;
  const LanguagesCompanion({
    this.id = const Value.absent(),
    this.code = const Value.absent(),
    this.name = const Value.absent(),
    this.nativeName = const Value.absent(),
    this.isDefault = const Value.absent(),
  });
  LanguagesCompanion.insert({
    this.id = const Value.absent(),
    required String code,
    required String name,
    required String nativeName,
    this.isDefault = const Value.absent(),
  })  : code = Value(code),
        name = Value(name),
        nativeName = Value(nativeName);
  static Insertable<Language> custom({
    Expression<int>? id,
    Expression<String>? code,
    Expression<String>? name,
    Expression<String>? nativeName,
    Expression<bool>? isDefault,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (code != null) 'code': code,
      if (name != null) 'name': name,
      if (nativeName != null) 'native_name': nativeName,
      if (isDefault != null) 'is_default': isDefault,
    });
  }

  LanguagesCompanion copyWith(
      {Value<int>? id,
      Value<String>? code,
      Value<String>? name,
      Value<String>? nativeName,
      Value<bool>? isDefault}) {
    return LanguagesCompanion(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      nativeName: nativeName ?? this.nativeName,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (nativeName.present) {
      map['native_name'] = Variable<String>(nativeName.value);
    }
    if (isDefault.present) {
      map['is_default'] = Variable<bool>(isDefault.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LanguagesCompanion(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('nativeName: $nativeName, ')
          ..write('isDefault: $isDefault')
          ..write(')'))
        .toString();
  }
}

class $StoriesTable extends Stories with TableInfo<$StoriesTable, Story> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _slugMeta = const VerificationMeta('slug');
  @override
  late final GeneratedColumn<String> slug = GeneratedColumn<String>(
      'slug', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _descriptionMeta =
      const VerificationMeta('description');
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
      'description', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _authorIdMeta =
      const VerificationMeta('authorId');
  @override
  late final GeneratedColumn<int> authorId = GeneratedColumn<int>(
      'author_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES authors (id)'));
  static const VerificationMeta _categoryIdMeta =
      const VerificationMeta('categoryId');
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
      'category_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES categories (id)'));
  static const VerificationMeta _languageIdMeta =
      const VerificationMeta('languageId');
  @override
  late final GeneratedColumn<int> languageId = GeneratedColumn<int>(
      'language_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES languages (id)'));
  static const VerificationMeta _coverAssetMeta =
      const VerificationMeta('coverAsset');
  @override
  late final GeneratedColumn<String> coverAsset = GeneratedColumn<String>(
      'cover_asset', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _minAgeMeta = const VerificationMeta('minAge');
  @override
  late final GeneratedColumn<int> minAge = GeneratedColumn<int>(
      'min_age', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(4));
  static const VerificationMeta _maxAgeMeta = const VerificationMeta('maxAge');
  @override
  late final GeneratedColumn<int> maxAge = GeneratedColumn<int>(
      'max_age', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(8));
  static const VerificationMeta _readingMinutesMeta =
      const VerificationMeta('readingMinutes');
  @override
  late final GeneratedColumn<int> readingMinutes = GeneratedColumn<int>(
      'reading_minutes', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(5));
  static const VerificationMeta _difficultyMeta =
      const VerificationMeta('difficulty');
  @override
  late final GeneratedColumn<String> difficulty = GeneratedColumn<String>(
      'difficulty', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('easy'));
  static const VerificationMeta _isFeaturedMeta =
      const VerificationMeta('isFeatured');
  @override
  late final GeneratedColumn<bool> isFeatured = GeneratedColumn<bool>(
      'is_featured', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_featured" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _popularityMeta =
      const VerificationMeta('popularity');
  @override
  late final GeneratedColumn<int> popularity = GeneratedColumn<int>(
      'popularity', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _averageRatingMeta =
      const VerificationMeta('averageRating');
  @override
  late final GeneratedColumn<double> averageRating = GeneratedColumn<double>(
      'average_rating', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        slug,
        title,
        description,
        authorId,
        categoryId,
        languageId,
        coverAsset,
        minAge,
        maxAge,
        readingMinutes,
        difficulty,
        isFeatured,
        popularity,
        averageRating,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stories';
  @override
  VerificationContext validateIntegrity(Insertable<Story> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('slug')) {
      context.handle(
          _slugMeta, slug.isAcceptableOrUnknown(data['slug']!, _slugMeta));
    } else if (isInserting) {
      context.missing(_slugMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
          _descriptionMeta,
          description.isAcceptableOrUnknown(
              data['description']!, _descriptionMeta));
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('author_id')) {
      context.handle(_authorIdMeta,
          authorId.isAcceptableOrUnknown(data['author_id']!, _authorIdMeta));
    } else if (isInserting) {
      context.missing(_authorIdMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
          _categoryIdMeta,
          categoryId.isAcceptableOrUnknown(
              data['category_id']!, _categoryIdMeta));
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('language_id')) {
      context.handle(
          _languageIdMeta,
          languageId.isAcceptableOrUnknown(
              data['language_id']!, _languageIdMeta));
    } else if (isInserting) {
      context.missing(_languageIdMeta);
    }
    if (data.containsKey('cover_asset')) {
      context.handle(
          _coverAssetMeta,
          coverAsset.isAcceptableOrUnknown(
              data['cover_asset']!, _coverAssetMeta));
    }
    if (data.containsKey('min_age')) {
      context.handle(_minAgeMeta,
          minAge.isAcceptableOrUnknown(data['min_age']!, _minAgeMeta));
    }
    if (data.containsKey('max_age')) {
      context.handle(_maxAgeMeta,
          maxAge.isAcceptableOrUnknown(data['max_age']!, _maxAgeMeta));
    }
    if (data.containsKey('reading_minutes')) {
      context.handle(
          _readingMinutesMeta,
          readingMinutes.isAcceptableOrUnknown(
              data['reading_minutes']!, _readingMinutesMeta));
    }
    if (data.containsKey('difficulty')) {
      context.handle(
          _difficultyMeta,
          difficulty.isAcceptableOrUnknown(
              data['difficulty']!, _difficultyMeta));
    }
    if (data.containsKey('is_featured')) {
      context.handle(
          _isFeaturedMeta,
          isFeatured.isAcceptableOrUnknown(
              data['is_featured']!, _isFeaturedMeta));
    }
    if (data.containsKey('popularity')) {
      context.handle(
          _popularityMeta,
          popularity.isAcceptableOrUnknown(
              data['popularity']!, _popularityMeta));
    }
    if (data.containsKey('average_rating')) {
      context.handle(
          _averageRatingMeta,
          averageRating.isAcceptableOrUnknown(
              data['average_rating']!, _averageRatingMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Story map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Story(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      slug: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}slug'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      description: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}description'])!,
      authorId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}author_id'])!,
      categoryId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}category_id'])!,
      languageId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}language_id'])!,
      coverAsset: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}cover_asset']),
      minAge: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}min_age'])!,
      maxAge: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}max_age'])!,
      readingMinutes: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}reading_minutes'])!,
      difficulty: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}difficulty'])!,
      isFeatured: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_featured'])!,
      popularity: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}popularity'])!,
      averageRating: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}average_rating'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $StoriesTable createAlias(String alias) {
    return $StoriesTable(attachedDatabase, alias);
  }
}

class Story extends DataClass implements Insertable<Story> {
  final int id;
  final String slug;
  final String title;
  final String description;
  final int authorId;
  final int categoryId;
  final int languageId;

  /// Asset path (for example `assets/stories/story_001/cover.webp`).
  final String? coverAsset;
  final int minAge;
  final int maxAge;
  final int readingMinutes;
  final String difficulty;
  final bool isFeatured;
  final int popularity;
  final double averageRating;
  final DateTime createdAt;
  const Story(
      {required this.id,
      required this.slug,
      required this.title,
      required this.description,
      required this.authorId,
      required this.categoryId,
      required this.languageId,
      this.coverAsset,
      required this.minAge,
      required this.maxAge,
      required this.readingMinutes,
      required this.difficulty,
      required this.isFeatured,
      required this.popularity,
      required this.averageRating,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['slug'] = Variable<String>(slug);
    map['title'] = Variable<String>(title);
    map['description'] = Variable<String>(description);
    map['author_id'] = Variable<int>(authorId);
    map['category_id'] = Variable<int>(categoryId);
    map['language_id'] = Variable<int>(languageId);
    if (!nullToAbsent || coverAsset != null) {
      map['cover_asset'] = Variable<String>(coverAsset);
    }
    map['min_age'] = Variable<int>(minAge);
    map['max_age'] = Variable<int>(maxAge);
    map['reading_minutes'] = Variable<int>(readingMinutes);
    map['difficulty'] = Variable<String>(difficulty);
    map['is_featured'] = Variable<bool>(isFeatured);
    map['popularity'] = Variable<int>(popularity);
    map['average_rating'] = Variable<double>(averageRating);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  StoriesCompanion toCompanion(bool nullToAbsent) {
    return StoriesCompanion(
      id: Value(id),
      slug: Value(slug),
      title: Value(title),
      description: Value(description),
      authorId: Value(authorId),
      categoryId: Value(categoryId),
      languageId: Value(languageId),
      coverAsset: coverAsset == null && nullToAbsent
          ? const Value.absent()
          : Value(coverAsset),
      minAge: Value(minAge),
      maxAge: Value(maxAge),
      readingMinutes: Value(readingMinutes),
      difficulty: Value(difficulty),
      isFeatured: Value(isFeatured),
      popularity: Value(popularity),
      averageRating: Value(averageRating),
      createdAt: Value(createdAt),
    );
  }

  factory Story.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Story(
      id: serializer.fromJson<int>(json['id']),
      slug: serializer.fromJson<String>(json['slug']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String>(json['description']),
      authorId: serializer.fromJson<int>(json['authorId']),
      categoryId: serializer.fromJson<int>(json['categoryId']),
      languageId: serializer.fromJson<int>(json['languageId']),
      coverAsset: serializer.fromJson<String?>(json['coverAsset']),
      minAge: serializer.fromJson<int>(json['minAge']),
      maxAge: serializer.fromJson<int>(json['maxAge']),
      readingMinutes: serializer.fromJson<int>(json['readingMinutes']),
      difficulty: serializer.fromJson<String>(json['difficulty']),
      isFeatured: serializer.fromJson<bool>(json['isFeatured']),
      popularity: serializer.fromJson<int>(json['popularity']),
      averageRating: serializer.fromJson<double>(json['averageRating']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'slug': serializer.toJson<String>(slug),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String>(description),
      'authorId': serializer.toJson<int>(authorId),
      'categoryId': serializer.toJson<int>(categoryId),
      'languageId': serializer.toJson<int>(languageId),
      'coverAsset': serializer.toJson<String?>(coverAsset),
      'minAge': serializer.toJson<int>(minAge),
      'maxAge': serializer.toJson<int>(maxAge),
      'readingMinutes': serializer.toJson<int>(readingMinutes),
      'difficulty': serializer.toJson<String>(difficulty),
      'isFeatured': serializer.toJson<bool>(isFeatured),
      'popularity': serializer.toJson<int>(popularity),
      'averageRating': serializer.toJson<double>(averageRating),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Story copyWith(
          {int? id,
          String? slug,
          String? title,
          String? description,
          int? authorId,
          int? categoryId,
          int? languageId,
          Value<String?> coverAsset = const Value.absent(),
          int? minAge,
          int? maxAge,
          int? readingMinutes,
          String? difficulty,
          bool? isFeatured,
          int? popularity,
          double? averageRating,
          DateTime? createdAt}) =>
      Story(
        id: id ?? this.id,
        slug: slug ?? this.slug,
        title: title ?? this.title,
        description: description ?? this.description,
        authorId: authorId ?? this.authorId,
        categoryId: categoryId ?? this.categoryId,
        languageId: languageId ?? this.languageId,
        coverAsset: coverAsset.present ? coverAsset.value : this.coverAsset,
        minAge: minAge ?? this.minAge,
        maxAge: maxAge ?? this.maxAge,
        readingMinutes: readingMinutes ?? this.readingMinutes,
        difficulty: difficulty ?? this.difficulty,
        isFeatured: isFeatured ?? this.isFeatured,
        popularity: popularity ?? this.popularity,
        averageRating: averageRating ?? this.averageRating,
        createdAt: createdAt ?? this.createdAt,
      );
  Story copyWithCompanion(StoriesCompanion data) {
    return Story(
      id: data.id.present ? data.id.value : this.id,
      slug: data.slug.present ? data.slug.value : this.slug,
      title: data.title.present ? data.title.value : this.title,
      description:
          data.description.present ? data.description.value : this.description,
      authorId: data.authorId.present ? data.authorId.value : this.authorId,
      categoryId:
          data.categoryId.present ? data.categoryId.value : this.categoryId,
      languageId:
          data.languageId.present ? data.languageId.value : this.languageId,
      coverAsset:
          data.coverAsset.present ? data.coverAsset.value : this.coverAsset,
      minAge: data.minAge.present ? data.minAge.value : this.minAge,
      maxAge: data.maxAge.present ? data.maxAge.value : this.maxAge,
      readingMinutes: data.readingMinutes.present
          ? data.readingMinutes.value
          : this.readingMinutes,
      difficulty:
          data.difficulty.present ? data.difficulty.value : this.difficulty,
      isFeatured:
          data.isFeatured.present ? data.isFeatured.value : this.isFeatured,
      popularity:
          data.popularity.present ? data.popularity.value : this.popularity,
      averageRating: data.averageRating.present
          ? data.averageRating.value
          : this.averageRating,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Story(')
          ..write('id: $id, ')
          ..write('slug: $slug, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('authorId: $authorId, ')
          ..write('categoryId: $categoryId, ')
          ..write('languageId: $languageId, ')
          ..write('coverAsset: $coverAsset, ')
          ..write('minAge: $minAge, ')
          ..write('maxAge: $maxAge, ')
          ..write('readingMinutes: $readingMinutes, ')
          ..write('difficulty: $difficulty, ')
          ..write('isFeatured: $isFeatured, ')
          ..write('popularity: $popularity, ')
          ..write('averageRating: $averageRating, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      slug,
      title,
      description,
      authorId,
      categoryId,
      languageId,
      coverAsset,
      minAge,
      maxAge,
      readingMinutes,
      difficulty,
      isFeatured,
      popularity,
      averageRating,
      createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Story &&
          other.id == this.id &&
          other.slug == this.slug &&
          other.title == this.title &&
          other.description == this.description &&
          other.authorId == this.authorId &&
          other.categoryId == this.categoryId &&
          other.languageId == this.languageId &&
          other.coverAsset == this.coverAsset &&
          other.minAge == this.minAge &&
          other.maxAge == this.maxAge &&
          other.readingMinutes == this.readingMinutes &&
          other.difficulty == this.difficulty &&
          other.isFeatured == this.isFeatured &&
          other.popularity == this.popularity &&
          other.averageRating == this.averageRating &&
          other.createdAt == this.createdAt);
}

class StoriesCompanion extends UpdateCompanion<Story> {
  final Value<int> id;
  final Value<String> slug;
  final Value<String> title;
  final Value<String> description;
  final Value<int> authorId;
  final Value<int> categoryId;
  final Value<int> languageId;
  final Value<String?> coverAsset;
  final Value<int> minAge;
  final Value<int> maxAge;
  final Value<int> readingMinutes;
  final Value<String> difficulty;
  final Value<bool> isFeatured;
  final Value<int> popularity;
  final Value<double> averageRating;
  final Value<DateTime> createdAt;
  const StoriesCompanion({
    this.id = const Value.absent(),
    this.slug = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.authorId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.languageId = const Value.absent(),
    this.coverAsset = const Value.absent(),
    this.minAge = const Value.absent(),
    this.maxAge = const Value.absent(),
    this.readingMinutes = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.isFeatured = const Value.absent(),
    this.popularity = const Value.absent(),
    this.averageRating = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  StoriesCompanion.insert({
    this.id = const Value.absent(),
    required String slug,
    required String title,
    required String description,
    required int authorId,
    required int categoryId,
    required int languageId,
    this.coverAsset = const Value.absent(),
    this.minAge = const Value.absent(),
    this.maxAge = const Value.absent(),
    this.readingMinutes = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.isFeatured = const Value.absent(),
    this.popularity = const Value.absent(),
    this.averageRating = const Value.absent(),
    this.createdAt = const Value.absent(),
  })  : slug = Value(slug),
        title = Value(title),
        description = Value(description),
        authorId = Value(authorId),
        categoryId = Value(categoryId),
        languageId = Value(languageId);
  static Insertable<Story> custom({
    Expression<int>? id,
    Expression<String>? slug,
    Expression<String>? title,
    Expression<String>? description,
    Expression<int>? authorId,
    Expression<int>? categoryId,
    Expression<int>? languageId,
    Expression<String>? coverAsset,
    Expression<int>? minAge,
    Expression<int>? maxAge,
    Expression<int>? readingMinutes,
    Expression<String>? difficulty,
    Expression<bool>? isFeatured,
    Expression<int>? popularity,
    Expression<double>? averageRating,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (slug != null) 'slug': slug,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (authorId != null) 'author_id': authorId,
      if (categoryId != null) 'category_id': categoryId,
      if (languageId != null) 'language_id': languageId,
      if (coverAsset != null) 'cover_asset': coverAsset,
      if (minAge != null) 'min_age': minAge,
      if (maxAge != null) 'max_age': maxAge,
      if (readingMinutes != null) 'reading_minutes': readingMinutes,
      if (difficulty != null) 'difficulty': difficulty,
      if (isFeatured != null) 'is_featured': isFeatured,
      if (popularity != null) 'popularity': popularity,
      if (averageRating != null) 'average_rating': averageRating,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  StoriesCompanion copyWith(
      {Value<int>? id,
      Value<String>? slug,
      Value<String>? title,
      Value<String>? description,
      Value<int>? authorId,
      Value<int>? categoryId,
      Value<int>? languageId,
      Value<String?>? coverAsset,
      Value<int>? minAge,
      Value<int>? maxAge,
      Value<int>? readingMinutes,
      Value<String>? difficulty,
      Value<bool>? isFeatured,
      Value<int>? popularity,
      Value<double>? averageRating,
      Value<DateTime>? createdAt}) {
    return StoriesCompanion(
      id: id ?? this.id,
      slug: slug ?? this.slug,
      title: title ?? this.title,
      description: description ?? this.description,
      authorId: authorId ?? this.authorId,
      categoryId: categoryId ?? this.categoryId,
      languageId: languageId ?? this.languageId,
      coverAsset: coverAsset ?? this.coverAsset,
      minAge: minAge ?? this.minAge,
      maxAge: maxAge ?? this.maxAge,
      readingMinutes: readingMinutes ?? this.readingMinutes,
      difficulty: difficulty ?? this.difficulty,
      isFeatured: isFeatured ?? this.isFeatured,
      popularity: popularity ?? this.popularity,
      averageRating: averageRating ?? this.averageRating,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (slug.present) {
      map['slug'] = Variable<String>(slug.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (authorId.present) {
      map['author_id'] = Variable<int>(authorId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (languageId.present) {
      map['language_id'] = Variable<int>(languageId.value);
    }
    if (coverAsset.present) {
      map['cover_asset'] = Variable<String>(coverAsset.value);
    }
    if (minAge.present) {
      map['min_age'] = Variable<int>(minAge.value);
    }
    if (maxAge.present) {
      map['max_age'] = Variable<int>(maxAge.value);
    }
    if (readingMinutes.present) {
      map['reading_minutes'] = Variable<int>(readingMinutes.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<String>(difficulty.value);
    }
    if (isFeatured.present) {
      map['is_featured'] = Variable<bool>(isFeatured.value);
    }
    if (popularity.present) {
      map['popularity'] = Variable<int>(popularity.value);
    }
    if (averageRating.present) {
      map['average_rating'] = Variable<double>(averageRating.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoriesCompanion(')
          ..write('id: $id, ')
          ..write('slug: $slug, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('authorId: $authorId, ')
          ..write('categoryId: $categoryId, ')
          ..write('languageId: $languageId, ')
          ..write('coverAsset: $coverAsset, ')
          ..write('minAge: $minAge, ')
          ..write('maxAge: $maxAge, ')
          ..write('readingMinutes: $readingMinutes, ')
          ..write('difficulty: $difficulty, ')
          ..write('isFeatured: $isFeatured, ')
          ..write('popularity: $popularity, ')
          ..write('averageRating: $averageRating, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $StoryPagesTable extends StoryPages
    with TableInfo<$StoryPagesTable, StoryPage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoryPagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _storyIdMeta =
      const VerificationMeta('storyId');
  @override
  late final GeneratedColumn<int> storyId = GeneratedColumn<int>(
      'story_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES stories (id) ON DELETE CASCADE'));
  static const VerificationMeta _pageNumberMeta =
      const VerificationMeta('pageNumber');
  @override
  late final GeneratedColumn<int> pageNumber = GeneratedColumn<int>(
      'page_number', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _contentMeta =
      const VerificationMeta('content');
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
      'content', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _illustrationAssetMeta =
      const VerificationMeta('illustrationAsset');
  @override
  late final GeneratedColumn<String> illustrationAsset =
      GeneratedColumn<String>('illustration_asset', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _narrationAssetMeta =
      const VerificationMeta('narrationAsset');
  @override
  late final GeneratedColumn<String> narrationAsset = GeneratedColumn<String>(
      'narration_asset', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        storyId,
        pageNumber,
        title,
        content,
        illustrationAsset,
        narrationAsset
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'story_pages';
  @override
  VerificationContext validateIntegrity(Insertable<StoryPage> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('story_id')) {
      context.handle(_storyIdMeta,
          storyId.isAcceptableOrUnknown(data['story_id']!, _storyIdMeta));
    } else if (isInserting) {
      context.missing(_storyIdMeta);
    }
    if (data.containsKey('page_number')) {
      context.handle(
          _pageNumberMeta,
          pageNumber.isAcceptableOrUnknown(
              data['page_number']!, _pageNumberMeta));
    } else if (isInserting) {
      context.missing(_pageNumberMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    }
    if (data.containsKey('content')) {
      context.handle(_contentMeta,
          content.isAcceptableOrUnknown(data['content']!, _contentMeta));
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('illustration_asset')) {
      context.handle(
          _illustrationAssetMeta,
          illustrationAsset.isAcceptableOrUnknown(
              data['illustration_asset']!, _illustrationAssetMeta));
    }
    if (data.containsKey('narration_asset')) {
      context.handle(
          _narrationAssetMeta,
          narrationAsset.isAcceptableOrUnknown(
              data['narration_asset']!, _narrationAssetMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {storyId, pageNumber},
      ];
  @override
  StoryPage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoryPage(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      storyId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}story_id'])!,
      pageNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}page_number'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      content: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}content'])!,
      illustrationAsset: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}illustration_asset']),
      narrationAsset: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}narration_asset']),
    );
  }

  @override
  $StoryPagesTable createAlias(String alias) {
    return $StoryPagesTable(attachedDatabase, alias);
  }
}

class StoryPage extends DataClass implements Insertable<StoryPage> {
  final int id;
  final int storyId;
  final int pageNumber;
  final String title;
  final String content;
  final String? illustrationAsset;
  final String? narrationAsset;
  const StoryPage(
      {required this.id,
      required this.storyId,
      required this.pageNumber,
      required this.title,
      required this.content,
      this.illustrationAsset,
      this.narrationAsset});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['story_id'] = Variable<int>(storyId);
    map['page_number'] = Variable<int>(pageNumber);
    map['title'] = Variable<String>(title);
    map['content'] = Variable<String>(content);
    if (!nullToAbsent || illustrationAsset != null) {
      map['illustration_asset'] = Variable<String>(illustrationAsset);
    }
    if (!nullToAbsent || narrationAsset != null) {
      map['narration_asset'] = Variable<String>(narrationAsset);
    }
    return map;
  }

  StoryPagesCompanion toCompanion(bool nullToAbsent) {
    return StoryPagesCompanion(
      id: Value(id),
      storyId: Value(storyId),
      pageNumber: Value(pageNumber),
      title: Value(title),
      content: Value(content),
      illustrationAsset: illustrationAsset == null && nullToAbsent
          ? const Value.absent()
          : Value(illustrationAsset),
      narrationAsset: narrationAsset == null && nullToAbsent
          ? const Value.absent()
          : Value(narrationAsset),
    );
  }

  factory StoryPage.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoryPage(
      id: serializer.fromJson<int>(json['id']),
      storyId: serializer.fromJson<int>(json['storyId']),
      pageNumber: serializer.fromJson<int>(json['pageNumber']),
      title: serializer.fromJson<String>(json['title']),
      content: serializer.fromJson<String>(json['content']),
      illustrationAsset:
          serializer.fromJson<String?>(json['illustrationAsset']),
      narrationAsset: serializer.fromJson<String?>(json['narrationAsset']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'storyId': serializer.toJson<int>(storyId),
      'pageNumber': serializer.toJson<int>(pageNumber),
      'title': serializer.toJson<String>(title),
      'content': serializer.toJson<String>(content),
      'illustrationAsset': serializer.toJson<String?>(illustrationAsset),
      'narrationAsset': serializer.toJson<String?>(narrationAsset),
    };
  }

  StoryPage copyWith(
          {int? id,
          int? storyId,
          int? pageNumber,
          String? title,
          String? content,
          Value<String?> illustrationAsset = const Value.absent(),
          Value<String?> narrationAsset = const Value.absent()}) =>
      StoryPage(
        id: id ?? this.id,
        storyId: storyId ?? this.storyId,
        pageNumber: pageNumber ?? this.pageNumber,
        title: title ?? this.title,
        content: content ?? this.content,
        illustrationAsset: illustrationAsset.present
            ? illustrationAsset.value
            : this.illustrationAsset,
        narrationAsset:
            narrationAsset.present ? narrationAsset.value : this.narrationAsset,
      );
  StoryPage copyWithCompanion(StoryPagesCompanion data) {
    return StoryPage(
      id: data.id.present ? data.id.value : this.id,
      storyId: data.storyId.present ? data.storyId.value : this.storyId,
      pageNumber:
          data.pageNumber.present ? data.pageNumber.value : this.pageNumber,
      title: data.title.present ? data.title.value : this.title,
      content: data.content.present ? data.content.value : this.content,
      illustrationAsset: data.illustrationAsset.present
          ? data.illustrationAsset.value
          : this.illustrationAsset,
      narrationAsset: data.narrationAsset.present
          ? data.narrationAsset.value
          : this.narrationAsset,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoryPage(')
          ..write('id: $id, ')
          ..write('storyId: $storyId, ')
          ..write('pageNumber: $pageNumber, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('illustrationAsset: $illustrationAsset, ')
          ..write('narrationAsset: $narrationAsset')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, storyId, pageNumber, title, content,
      illustrationAsset, narrationAsset);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoryPage &&
          other.id == this.id &&
          other.storyId == this.storyId &&
          other.pageNumber == this.pageNumber &&
          other.title == this.title &&
          other.content == this.content &&
          other.illustrationAsset == this.illustrationAsset &&
          other.narrationAsset == this.narrationAsset);
}

class StoryPagesCompanion extends UpdateCompanion<StoryPage> {
  final Value<int> id;
  final Value<int> storyId;
  final Value<int> pageNumber;
  final Value<String> title;
  final Value<String> content;
  final Value<String?> illustrationAsset;
  final Value<String?> narrationAsset;
  const StoryPagesCompanion({
    this.id = const Value.absent(),
    this.storyId = const Value.absent(),
    this.pageNumber = const Value.absent(),
    this.title = const Value.absent(),
    this.content = const Value.absent(),
    this.illustrationAsset = const Value.absent(),
    this.narrationAsset = const Value.absent(),
  });
  StoryPagesCompanion.insert({
    this.id = const Value.absent(),
    required int storyId,
    required int pageNumber,
    this.title = const Value.absent(),
    required String content,
    this.illustrationAsset = const Value.absent(),
    this.narrationAsset = const Value.absent(),
  })  : storyId = Value(storyId),
        pageNumber = Value(pageNumber),
        content = Value(content);
  static Insertable<StoryPage> custom({
    Expression<int>? id,
    Expression<int>? storyId,
    Expression<int>? pageNumber,
    Expression<String>? title,
    Expression<String>? content,
    Expression<String>? illustrationAsset,
    Expression<String>? narrationAsset,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storyId != null) 'story_id': storyId,
      if (pageNumber != null) 'page_number': pageNumber,
      if (title != null) 'title': title,
      if (content != null) 'content': content,
      if (illustrationAsset != null) 'illustration_asset': illustrationAsset,
      if (narrationAsset != null) 'narration_asset': narrationAsset,
    });
  }

  StoryPagesCompanion copyWith(
      {Value<int>? id,
      Value<int>? storyId,
      Value<int>? pageNumber,
      Value<String>? title,
      Value<String>? content,
      Value<String?>? illustrationAsset,
      Value<String?>? narrationAsset}) {
    return StoryPagesCompanion(
      id: id ?? this.id,
      storyId: storyId ?? this.storyId,
      pageNumber: pageNumber ?? this.pageNumber,
      title: title ?? this.title,
      content: content ?? this.content,
      illustrationAsset: illustrationAsset ?? this.illustrationAsset,
      narrationAsset: narrationAsset ?? this.narrationAsset,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (storyId.present) {
      map['story_id'] = Variable<int>(storyId.value);
    }
    if (pageNumber.present) {
      map['page_number'] = Variable<int>(pageNumber.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (illustrationAsset.present) {
      map['illustration_asset'] = Variable<String>(illustrationAsset.value);
    }
    if (narrationAsset.present) {
      map['narration_asset'] = Variable<String>(narrationAsset.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoryPagesCompanion(')
          ..write('id: $id, ')
          ..write('storyId: $storyId, ')
          ..write('pageNumber: $pageNumber, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('illustrationAsset: $illustrationAsset, ')
          ..write('narrationAsset: $narrationAsset')
          ..write(')'))
        .toString();
  }
}

class $StoryKeywordsTable extends StoryKeywords
    with TableInfo<$StoryKeywordsTable, StoryKeyword> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoryKeywordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _storyIdMeta =
      const VerificationMeta('storyId');
  @override
  late final GeneratedColumn<int> storyId = GeneratedColumn<int>(
      'story_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES stories (id) ON DELETE CASCADE'));
  static const VerificationMeta _keywordMeta =
      const VerificationMeta('keyword');
  @override
  late final GeneratedColumn<String> keyword = GeneratedColumn<String>(
      'keyword', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [id, storyId, keyword];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'story_keywords';
  @override
  VerificationContext validateIntegrity(Insertable<StoryKeyword> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('story_id')) {
      context.handle(_storyIdMeta,
          storyId.isAcceptableOrUnknown(data['story_id']!, _storyIdMeta));
    } else if (isInserting) {
      context.missing(_storyIdMeta);
    }
    if (data.containsKey('keyword')) {
      context.handle(_keywordMeta,
          keyword.isAcceptableOrUnknown(data['keyword']!, _keywordMeta));
    } else if (isInserting) {
      context.missing(_keywordMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StoryKeyword map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoryKeyword(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      storyId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}story_id'])!,
      keyword: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}keyword'])!,
    );
  }

  @override
  $StoryKeywordsTable createAlias(String alias) {
    return $StoryKeywordsTable(attachedDatabase, alias);
  }
}

class StoryKeyword extends DataClass implements Insertable<StoryKeyword> {
  final int id;
  final int storyId;
  final String keyword;
  const StoryKeyword(
      {required this.id, required this.storyId, required this.keyword});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['story_id'] = Variable<int>(storyId);
    map['keyword'] = Variable<String>(keyword);
    return map;
  }

  StoryKeywordsCompanion toCompanion(bool nullToAbsent) {
    return StoryKeywordsCompanion(
      id: Value(id),
      storyId: Value(storyId),
      keyword: Value(keyword),
    );
  }

  factory StoryKeyword.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoryKeyword(
      id: serializer.fromJson<int>(json['id']),
      storyId: serializer.fromJson<int>(json['storyId']),
      keyword: serializer.fromJson<String>(json['keyword']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'storyId': serializer.toJson<int>(storyId),
      'keyword': serializer.toJson<String>(keyword),
    };
  }

  StoryKeyword copyWith({int? id, int? storyId, String? keyword}) =>
      StoryKeyword(
        id: id ?? this.id,
        storyId: storyId ?? this.storyId,
        keyword: keyword ?? this.keyword,
      );
  StoryKeyword copyWithCompanion(StoryKeywordsCompanion data) {
    return StoryKeyword(
      id: data.id.present ? data.id.value : this.id,
      storyId: data.storyId.present ? data.storyId.value : this.storyId,
      keyword: data.keyword.present ? data.keyword.value : this.keyword,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoryKeyword(')
          ..write('id: $id, ')
          ..write('storyId: $storyId, ')
          ..write('keyword: $keyword')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, storyId, keyword);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoryKeyword &&
          other.id == this.id &&
          other.storyId == this.storyId &&
          other.keyword == this.keyword);
}

class StoryKeywordsCompanion extends UpdateCompanion<StoryKeyword> {
  final Value<int> id;
  final Value<int> storyId;
  final Value<String> keyword;
  const StoryKeywordsCompanion({
    this.id = const Value.absent(),
    this.storyId = const Value.absent(),
    this.keyword = const Value.absent(),
  });
  StoryKeywordsCompanion.insert({
    this.id = const Value.absent(),
    required int storyId,
    required String keyword,
  })  : storyId = Value(storyId),
        keyword = Value(keyword);
  static Insertable<StoryKeyword> custom({
    Expression<int>? id,
    Expression<int>? storyId,
    Expression<String>? keyword,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storyId != null) 'story_id': storyId,
      if (keyword != null) 'keyword': keyword,
    });
  }

  StoryKeywordsCompanion copyWith(
      {Value<int>? id, Value<int>? storyId, Value<String>? keyword}) {
    return StoryKeywordsCompanion(
      id: id ?? this.id,
      storyId: storyId ?? this.storyId,
      keyword: keyword ?? this.keyword,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (storyId.present) {
      map['story_id'] = Variable<int>(storyId.value);
    }
    if (keyword.present) {
      map['keyword'] = Variable<String>(keyword.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoryKeywordsCompanion(')
          ..write('id: $id, ')
          ..write('storyId: $storyId, ')
          ..write('keyword: $keyword')
          ..write(')'))
        .toString();
  }
}

class $VocabularyWordsTable extends VocabularyWords
    with TableInfo<$VocabularyWordsTable, VocabularyWord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VocabularyWordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _wordMeta = const VerificationMeta('word');
  @override
  late final GeneratedColumn<String> word = GeneratedColumn<String>(
      'word', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _translationMeta =
      const VerificationMeta('translation');
  @override
  late final GeneratedColumn<String> translation = GeneratedColumn<String>(
      'translation', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _definitionMeta =
      const VerificationMeta('definition');
  @override
  late final GeneratedColumn<String> definition = GeneratedColumn<String>(
      'definition', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _exampleSentenceMeta =
      const VerificationMeta('exampleSentence');
  @override
  late final GeneratedColumn<String> exampleSentence = GeneratedColumn<String>(
      'example_sentence', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _hasNarrationMeta =
      const VerificationMeta('hasNarration');
  @override
  late final GeneratedColumn<bool> hasNarration = GeneratedColumn<bool>(
      'has_narration', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("has_narration" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns =>
      [id, word, translation, definition, exampleSentence, hasNarration];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vocabulary_words';
  @override
  VerificationContext validateIntegrity(Insertable<VocabularyWord> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('word')) {
      context.handle(
          _wordMeta, word.isAcceptableOrUnknown(data['word']!, _wordMeta));
    } else if (isInserting) {
      context.missing(_wordMeta);
    }
    if (data.containsKey('translation')) {
      context.handle(
          _translationMeta,
          translation.isAcceptableOrUnknown(
              data['translation']!, _translationMeta));
    } else if (isInserting) {
      context.missing(_translationMeta);
    }
    if (data.containsKey('definition')) {
      context.handle(
          _definitionMeta,
          definition.isAcceptableOrUnknown(
              data['definition']!, _definitionMeta));
    }
    if (data.containsKey('example_sentence')) {
      context.handle(
          _exampleSentenceMeta,
          exampleSentence.isAcceptableOrUnknown(
              data['example_sentence']!, _exampleSentenceMeta));
    }
    if (data.containsKey('has_narration')) {
      context.handle(
          _hasNarrationMeta,
          hasNarration.isAcceptableOrUnknown(
              data['has_narration']!, _hasNarrationMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VocabularyWord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VocabularyWord(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      word: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}word'])!,
      translation: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}translation'])!,
      definition: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}definition'])!,
      exampleSentence: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}example_sentence'])!,
      hasNarration: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}has_narration'])!,
    );
  }

  @override
  $VocabularyWordsTable createAlias(String alias) {
    return $VocabularyWordsTable(attachedDatabase, alias);
  }
}

class VocabularyWord extends DataClass implements Insertable<VocabularyWord> {
  final int id;

  /// Shared across stories, so the same word resolves to one row.
  final String word;
  final String translation;
  final String definition;
  final String exampleSentence;
  final bool hasNarration;
  const VocabularyWord(
      {required this.id,
      required this.word,
      required this.translation,
      required this.definition,
      required this.exampleSentence,
      required this.hasNarration});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['word'] = Variable<String>(word);
    map['translation'] = Variable<String>(translation);
    map['definition'] = Variable<String>(definition);
    map['example_sentence'] = Variable<String>(exampleSentence);
    map['has_narration'] = Variable<bool>(hasNarration);
    return map;
  }

  VocabularyWordsCompanion toCompanion(bool nullToAbsent) {
    return VocabularyWordsCompanion(
      id: Value(id),
      word: Value(word),
      translation: Value(translation),
      definition: Value(definition),
      exampleSentence: Value(exampleSentence),
      hasNarration: Value(hasNarration),
    );
  }

  factory VocabularyWord.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VocabularyWord(
      id: serializer.fromJson<int>(json['id']),
      word: serializer.fromJson<String>(json['word']),
      translation: serializer.fromJson<String>(json['translation']),
      definition: serializer.fromJson<String>(json['definition']),
      exampleSentence: serializer.fromJson<String>(json['exampleSentence']),
      hasNarration: serializer.fromJson<bool>(json['hasNarration']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'word': serializer.toJson<String>(word),
      'translation': serializer.toJson<String>(translation),
      'definition': serializer.toJson<String>(definition),
      'exampleSentence': serializer.toJson<String>(exampleSentence),
      'hasNarration': serializer.toJson<bool>(hasNarration),
    };
  }

  VocabularyWord copyWith(
          {int? id,
          String? word,
          String? translation,
          String? definition,
          String? exampleSentence,
          bool? hasNarration}) =>
      VocabularyWord(
        id: id ?? this.id,
        word: word ?? this.word,
        translation: translation ?? this.translation,
        definition: definition ?? this.definition,
        exampleSentence: exampleSentence ?? this.exampleSentence,
        hasNarration: hasNarration ?? this.hasNarration,
      );
  VocabularyWord copyWithCompanion(VocabularyWordsCompanion data) {
    return VocabularyWord(
      id: data.id.present ? data.id.value : this.id,
      word: data.word.present ? data.word.value : this.word,
      translation:
          data.translation.present ? data.translation.value : this.translation,
      definition:
          data.definition.present ? data.definition.value : this.definition,
      exampleSentence: data.exampleSentence.present
          ? data.exampleSentence.value
          : this.exampleSentence,
      hasNarration: data.hasNarration.present
          ? data.hasNarration.value
          : this.hasNarration,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VocabularyWord(')
          ..write('id: $id, ')
          ..write('word: $word, ')
          ..write('translation: $translation, ')
          ..write('definition: $definition, ')
          ..write('exampleSentence: $exampleSentence, ')
          ..write('hasNarration: $hasNarration')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, word, translation, definition, exampleSentence, hasNarration);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VocabularyWord &&
          other.id == this.id &&
          other.word == this.word &&
          other.translation == this.translation &&
          other.definition == this.definition &&
          other.exampleSentence == this.exampleSentence &&
          other.hasNarration == this.hasNarration);
}

class VocabularyWordsCompanion extends UpdateCompanion<VocabularyWord> {
  final Value<int> id;
  final Value<String> word;
  final Value<String> translation;
  final Value<String> definition;
  final Value<String> exampleSentence;
  final Value<bool> hasNarration;
  const VocabularyWordsCompanion({
    this.id = const Value.absent(),
    this.word = const Value.absent(),
    this.translation = const Value.absent(),
    this.definition = const Value.absent(),
    this.exampleSentence = const Value.absent(),
    this.hasNarration = const Value.absent(),
  });
  VocabularyWordsCompanion.insert({
    this.id = const Value.absent(),
    required String word,
    required String translation,
    this.definition = const Value.absent(),
    this.exampleSentence = const Value.absent(),
    this.hasNarration = const Value.absent(),
  })  : word = Value(word),
        translation = Value(translation);
  static Insertable<VocabularyWord> custom({
    Expression<int>? id,
    Expression<String>? word,
    Expression<String>? translation,
    Expression<String>? definition,
    Expression<String>? exampleSentence,
    Expression<bool>? hasNarration,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (word != null) 'word': word,
      if (translation != null) 'translation': translation,
      if (definition != null) 'definition': definition,
      if (exampleSentence != null) 'example_sentence': exampleSentence,
      if (hasNarration != null) 'has_narration': hasNarration,
    });
  }

  VocabularyWordsCompanion copyWith(
      {Value<int>? id,
      Value<String>? word,
      Value<String>? translation,
      Value<String>? definition,
      Value<String>? exampleSentence,
      Value<bool>? hasNarration}) {
    return VocabularyWordsCompanion(
      id: id ?? this.id,
      word: word ?? this.word,
      translation: translation ?? this.translation,
      definition: definition ?? this.definition,
      exampleSentence: exampleSentence ?? this.exampleSentence,
      hasNarration: hasNarration ?? this.hasNarration,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (word.present) {
      map['word'] = Variable<String>(word.value);
    }
    if (translation.present) {
      map['translation'] = Variable<String>(translation.value);
    }
    if (definition.present) {
      map['definition'] = Variable<String>(definition.value);
    }
    if (exampleSentence.present) {
      map['example_sentence'] = Variable<String>(exampleSentence.value);
    }
    if (hasNarration.present) {
      map['has_narration'] = Variable<bool>(hasNarration.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VocabularyWordsCompanion(')
          ..write('id: $id, ')
          ..write('word: $word, ')
          ..write('translation: $translation, ')
          ..write('definition: $definition, ')
          ..write('exampleSentence: $exampleSentence, ')
          ..write('hasNarration: $hasNarration')
          ..write(')'))
        .toString();
  }
}

class $StoryVocabularyTable extends StoryVocabulary
    with TableInfo<$StoryVocabularyTable, StoryVocabularyData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoryVocabularyTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _storyIdMeta =
      const VerificationMeta('storyId');
  @override
  late final GeneratedColumn<int> storyId = GeneratedColumn<int>(
      'story_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES stories (id) ON DELETE CASCADE'));
  static const VerificationMeta _wordIdMeta = const VerificationMeta('wordId');
  @override
  late final GeneratedColumn<int> wordId = GeneratedColumn<int>(
      'word_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES vocabulary_words (id) ON DELETE CASCADE'));
  static const VerificationMeta _pageNumberMeta =
      const VerificationMeta('pageNumber');
  @override
  late final GeneratedColumn<int> pageNumber = GeneratedColumn<int>(
      'page_number', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [id, storyId, wordId, pageNumber];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'story_vocabulary';
  @override
  VerificationContext validateIntegrity(
      Insertable<StoryVocabularyData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('story_id')) {
      context.handle(_storyIdMeta,
          storyId.isAcceptableOrUnknown(data['story_id']!, _storyIdMeta));
    } else if (isInserting) {
      context.missing(_storyIdMeta);
    }
    if (data.containsKey('word_id')) {
      context.handle(_wordIdMeta,
          wordId.isAcceptableOrUnknown(data['word_id']!, _wordIdMeta));
    } else if (isInserting) {
      context.missing(_wordIdMeta);
    }
    if (data.containsKey('page_number')) {
      context.handle(
          _pageNumberMeta,
          pageNumber.isAcceptableOrUnknown(
              data['page_number']!, _pageNumberMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {storyId, wordId},
      ];
  @override
  StoryVocabularyData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoryVocabularyData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      storyId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}story_id'])!,
      wordId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}word_id'])!,
      pageNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}page_number']),
    );
  }

  @override
  $StoryVocabularyTable createAlias(String alias) {
    return $StoryVocabularyTable(attachedDatabase, alias);
  }
}

class StoryVocabularyData extends DataClass
    implements Insertable<StoryVocabularyData> {
  final int id;
  final int storyId;
  final int wordId;
  final int? pageNumber;
  const StoryVocabularyData(
      {required this.id,
      required this.storyId,
      required this.wordId,
      this.pageNumber});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['story_id'] = Variable<int>(storyId);
    map['word_id'] = Variable<int>(wordId);
    if (!nullToAbsent || pageNumber != null) {
      map['page_number'] = Variable<int>(pageNumber);
    }
    return map;
  }

  StoryVocabularyCompanion toCompanion(bool nullToAbsent) {
    return StoryVocabularyCompanion(
      id: Value(id),
      storyId: Value(storyId),
      wordId: Value(wordId),
      pageNumber: pageNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(pageNumber),
    );
  }

  factory StoryVocabularyData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoryVocabularyData(
      id: serializer.fromJson<int>(json['id']),
      storyId: serializer.fromJson<int>(json['storyId']),
      wordId: serializer.fromJson<int>(json['wordId']),
      pageNumber: serializer.fromJson<int?>(json['pageNumber']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'storyId': serializer.toJson<int>(storyId),
      'wordId': serializer.toJson<int>(wordId),
      'pageNumber': serializer.toJson<int?>(pageNumber),
    };
  }

  StoryVocabularyData copyWith(
          {int? id,
          int? storyId,
          int? wordId,
          Value<int?> pageNumber = const Value.absent()}) =>
      StoryVocabularyData(
        id: id ?? this.id,
        storyId: storyId ?? this.storyId,
        wordId: wordId ?? this.wordId,
        pageNumber: pageNumber.present ? pageNumber.value : this.pageNumber,
      );
  StoryVocabularyData copyWithCompanion(StoryVocabularyCompanion data) {
    return StoryVocabularyData(
      id: data.id.present ? data.id.value : this.id,
      storyId: data.storyId.present ? data.storyId.value : this.storyId,
      wordId: data.wordId.present ? data.wordId.value : this.wordId,
      pageNumber:
          data.pageNumber.present ? data.pageNumber.value : this.pageNumber,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoryVocabularyData(')
          ..write('id: $id, ')
          ..write('storyId: $storyId, ')
          ..write('wordId: $wordId, ')
          ..write('pageNumber: $pageNumber')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, storyId, wordId, pageNumber);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoryVocabularyData &&
          other.id == this.id &&
          other.storyId == this.storyId &&
          other.wordId == this.wordId &&
          other.pageNumber == this.pageNumber);
}

class StoryVocabularyCompanion extends UpdateCompanion<StoryVocabularyData> {
  final Value<int> id;
  final Value<int> storyId;
  final Value<int> wordId;
  final Value<int?> pageNumber;
  const StoryVocabularyCompanion({
    this.id = const Value.absent(),
    this.storyId = const Value.absent(),
    this.wordId = const Value.absent(),
    this.pageNumber = const Value.absent(),
  });
  StoryVocabularyCompanion.insert({
    this.id = const Value.absent(),
    required int storyId,
    required int wordId,
    this.pageNumber = const Value.absent(),
  })  : storyId = Value(storyId),
        wordId = Value(wordId);
  static Insertable<StoryVocabularyData> custom({
    Expression<int>? id,
    Expression<int>? storyId,
    Expression<int>? wordId,
    Expression<int>? pageNumber,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storyId != null) 'story_id': storyId,
      if (wordId != null) 'word_id': wordId,
      if (pageNumber != null) 'page_number': pageNumber,
    });
  }

  StoryVocabularyCompanion copyWith(
      {Value<int>? id,
      Value<int>? storyId,
      Value<int>? wordId,
      Value<int?>? pageNumber}) {
    return StoryVocabularyCompanion(
      id: id ?? this.id,
      storyId: storyId ?? this.storyId,
      wordId: wordId ?? this.wordId,
      pageNumber: pageNumber ?? this.pageNumber,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (storyId.present) {
      map['story_id'] = Variable<int>(storyId.value);
    }
    if (wordId.present) {
      map['word_id'] = Variable<int>(wordId.value);
    }
    if (pageNumber.present) {
      map['page_number'] = Variable<int>(pageNumber.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoryVocabularyCompanion(')
          ..write('id: $id, ')
          ..write('storyId: $storyId, ')
          ..write('wordId: $wordId, ')
          ..write('pageNumber: $pageNumber')
          ..write(')'))
        .toString();
  }
}

class $QuizzesTable extends Quizzes with TableInfo<$QuizzesTable, Quizze> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuizzesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _storyIdMeta =
      const VerificationMeta('storyId');
  @override
  late final GeneratedColumn<int> storyId = GeneratedColumn<int>(
      'story_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES stories (id) ON DELETE CASCADE'));
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _passingScoreMeta =
      const VerificationMeta('passingScore');
  @override
  late final GeneratedColumn<int> passingScore = GeneratedColumn<int>(
      'passing_score', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(60));
  @override
  List<GeneratedColumn> get $columns => [id, storyId, title, passingScore];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'quizzes';
  @override
  VerificationContext validateIntegrity(Insertable<Quizze> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('story_id')) {
      context.handle(_storyIdMeta,
          storyId.isAcceptableOrUnknown(data['story_id']!, _storyIdMeta));
    } else if (isInserting) {
      context.missing(_storyIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('passing_score')) {
      context.handle(
          _passingScoreMeta,
          passingScore.isAcceptableOrUnknown(
              data['passing_score']!, _passingScoreMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Quizze map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Quizze(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      storyId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}story_id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      passingScore: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}passing_score'])!,
    );
  }

  @override
  $QuizzesTable createAlias(String alias) {
    return $QuizzesTable(attachedDatabase, alias);
  }
}

class Quizze extends DataClass implements Insertable<Quizze> {
  final int id;
  final int storyId;
  final String title;
  final int passingScore;
  const Quizze(
      {required this.id,
      required this.storyId,
      required this.title,
      required this.passingScore});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['story_id'] = Variable<int>(storyId);
    map['title'] = Variable<String>(title);
    map['passing_score'] = Variable<int>(passingScore);
    return map;
  }

  QuizzesCompanion toCompanion(bool nullToAbsent) {
    return QuizzesCompanion(
      id: Value(id),
      storyId: Value(storyId),
      title: Value(title),
      passingScore: Value(passingScore),
    );
  }

  factory Quizze.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Quizze(
      id: serializer.fromJson<int>(json['id']),
      storyId: serializer.fromJson<int>(json['storyId']),
      title: serializer.fromJson<String>(json['title']),
      passingScore: serializer.fromJson<int>(json['passingScore']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'storyId': serializer.toJson<int>(storyId),
      'title': serializer.toJson<String>(title),
      'passingScore': serializer.toJson<int>(passingScore),
    };
  }

  Quizze copyWith({int? id, int? storyId, String? title, int? passingScore}) =>
      Quizze(
        id: id ?? this.id,
        storyId: storyId ?? this.storyId,
        title: title ?? this.title,
        passingScore: passingScore ?? this.passingScore,
      );
  Quizze copyWithCompanion(QuizzesCompanion data) {
    return Quizze(
      id: data.id.present ? data.id.value : this.id,
      storyId: data.storyId.present ? data.storyId.value : this.storyId,
      title: data.title.present ? data.title.value : this.title,
      passingScore: data.passingScore.present
          ? data.passingScore.value
          : this.passingScore,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Quizze(')
          ..write('id: $id, ')
          ..write('storyId: $storyId, ')
          ..write('title: $title, ')
          ..write('passingScore: $passingScore')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, storyId, title, passingScore);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Quizze &&
          other.id == this.id &&
          other.storyId == this.storyId &&
          other.title == this.title &&
          other.passingScore == this.passingScore);
}

class QuizzesCompanion extends UpdateCompanion<Quizze> {
  final Value<int> id;
  final Value<int> storyId;
  final Value<String> title;
  final Value<int> passingScore;
  const QuizzesCompanion({
    this.id = const Value.absent(),
    this.storyId = const Value.absent(),
    this.title = const Value.absent(),
    this.passingScore = const Value.absent(),
  });
  QuizzesCompanion.insert({
    this.id = const Value.absent(),
    required int storyId,
    required String title,
    this.passingScore = const Value.absent(),
  })  : storyId = Value(storyId),
        title = Value(title);
  static Insertable<Quizze> custom({
    Expression<int>? id,
    Expression<int>? storyId,
    Expression<String>? title,
    Expression<int>? passingScore,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storyId != null) 'story_id': storyId,
      if (title != null) 'title': title,
      if (passingScore != null) 'passing_score': passingScore,
    });
  }

  QuizzesCompanion copyWith(
      {Value<int>? id,
      Value<int>? storyId,
      Value<String>? title,
      Value<int>? passingScore}) {
    return QuizzesCompanion(
      id: id ?? this.id,
      storyId: storyId ?? this.storyId,
      title: title ?? this.title,
      passingScore: passingScore ?? this.passingScore,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (storyId.present) {
      map['story_id'] = Variable<int>(storyId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (passingScore.present) {
      map['passing_score'] = Variable<int>(passingScore.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuizzesCompanion(')
          ..write('id: $id, ')
          ..write('storyId: $storyId, ')
          ..write('title: $title, ')
          ..write('passingScore: $passingScore')
          ..write(')'))
        .toString();
  }
}

class $QuizQuestionsTable extends QuizQuestions
    with TableInfo<$QuizQuestionsTable, QuizQuestion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuizQuestionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _quizIdMeta = const VerificationMeta('quizId');
  @override
  late final GeneratedColumn<int> quizId = GeneratedColumn<int>(
      'quiz_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES quizzes (id) ON DELETE CASCADE'));
  static const VerificationMeta _sortOrderMeta =
      const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
      'sort_order', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _promptMeta = const VerificationMeta('prompt');
  @override
  late final GeneratedColumn<String> prompt = GeneratedColumn<String>(
      'prompt', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _explanationMeta =
      const VerificationMeta('explanation');
  @override
  late final GeneratedColumn<String> explanation = GeneratedColumn<String>(
      'explanation', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  @override
  List<GeneratedColumn> get $columns =>
      [id, quizId, sortOrder, prompt, explanation];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'quiz_questions';
  @override
  VerificationContext validateIntegrity(Insertable<QuizQuestion> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('quiz_id')) {
      context.handle(_quizIdMeta,
          quizId.isAcceptableOrUnknown(data['quiz_id']!, _quizIdMeta));
    } else if (isInserting) {
      context.missing(_quizIdMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta,
          sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('prompt')) {
      context.handle(_promptMeta,
          prompt.isAcceptableOrUnknown(data['prompt']!, _promptMeta));
    } else if (isInserting) {
      context.missing(_promptMeta);
    }
    if (data.containsKey('explanation')) {
      context.handle(
          _explanationMeta,
          explanation.isAcceptableOrUnknown(
              data['explanation']!, _explanationMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  QuizQuestion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuizQuestion(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      quizId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}quiz_id'])!,
      sortOrder: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sort_order'])!,
      prompt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}prompt'])!,
      explanation: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}explanation'])!,
    );
  }

  @override
  $QuizQuestionsTable createAlias(String alias) {
    return $QuizQuestionsTable(attachedDatabase, alias);
  }
}

class QuizQuestion extends DataClass implements Insertable<QuizQuestion> {
  final int id;
  final int quizId;
  final int sortOrder;
  final String prompt;
  final String explanation;
  const QuizQuestion(
      {required this.id,
      required this.quizId,
      required this.sortOrder,
      required this.prompt,
      required this.explanation});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['quiz_id'] = Variable<int>(quizId);
    map['sort_order'] = Variable<int>(sortOrder);
    map['prompt'] = Variable<String>(prompt);
    map['explanation'] = Variable<String>(explanation);
    return map;
  }

  QuizQuestionsCompanion toCompanion(bool nullToAbsent) {
    return QuizQuestionsCompanion(
      id: Value(id),
      quizId: Value(quizId),
      sortOrder: Value(sortOrder),
      prompt: Value(prompt),
      explanation: Value(explanation),
    );
  }

  factory QuizQuestion.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuizQuestion(
      id: serializer.fromJson<int>(json['id']),
      quizId: serializer.fromJson<int>(json['quizId']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      prompt: serializer.fromJson<String>(json['prompt']),
      explanation: serializer.fromJson<String>(json['explanation']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'quizId': serializer.toJson<int>(quizId),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'prompt': serializer.toJson<String>(prompt),
      'explanation': serializer.toJson<String>(explanation),
    };
  }

  QuizQuestion copyWith(
          {int? id,
          int? quizId,
          int? sortOrder,
          String? prompt,
          String? explanation}) =>
      QuizQuestion(
        id: id ?? this.id,
        quizId: quizId ?? this.quizId,
        sortOrder: sortOrder ?? this.sortOrder,
        prompt: prompt ?? this.prompt,
        explanation: explanation ?? this.explanation,
      );
  QuizQuestion copyWithCompanion(QuizQuestionsCompanion data) {
    return QuizQuestion(
      id: data.id.present ? data.id.value : this.id,
      quizId: data.quizId.present ? data.quizId.value : this.quizId,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      prompt: data.prompt.present ? data.prompt.value : this.prompt,
      explanation:
          data.explanation.present ? data.explanation.value : this.explanation,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuizQuestion(')
          ..write('id: $id, ')
          ..write('quizId: $quizId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('prompt: $prompt, ')
          ..write('explanation: $explanation')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, quizId, sortOrder, prompt, explanation);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuizQuestion &&
          other.id == this.id &&
          other.quizId == this.quizId &&
          other.sortOrder == this.sortOrder &&
          other.prompt == this.prompt &&
          other.explanation == this.explanation);
}

class QuizQuestionsCompanion extends UpdateCompanion<QuizQuestion> {
  final Value<int> id;
  final Value<int> quizId;
  final Value<int> sortOrder;
  final Value<String> prompt;
  final Value<String> explanation;
  const QuizQuestionsCompanion({
    this.id = const Value.absent(),
    this.quizId = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.prompt = const Value.absent(),
    this.explanation = const Value.absent(),
  });
  QuizQuestionsCompanion.insert({
    this.id = const Value.absent(),
    required int quizId,
    required int sortOrder,
    required String prompt,
    this.explanation = const Value.absent(),
  })  : quizId = Value(quizId),
        sortOrder = Value(sortOrder),
        prompt = Value(prompt);
  static Insertable<QuizQuestion> custom({
    Expression<int>? id,
    Expression<int>? quizId,
    Expression<int>? sortOrder,
    Expression<String>? prompt,
    Expression<String>? explanation,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (quizId != null) 'quiz_id': quizId,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (prompt != null) 'prompt': prompt,
      if (explanation != null) 'explanation': explanation,
    });
  }

  QuizQuestionsCompanion copyWith(
      {Value<int>? id,
      Value<int>? quizId,
      Value<int>? sortOrder,
      Value<String>? prompt,
      Value<String>? explanation}) {
    return QuizQuestionsCompanion(
      id: id ?? this.id,
      quizId: quizId ?? this.quizId,
      sortOrder: sortOrder ?? this.sortOrder,
      prompt: prompt ?? this.prompt,
      explanation: explanation ?? this.explanation,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (quizId.present) {
      map['quiz_id'] = Variable<int>(quizId.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (prompt.present) {
      map['prompt'] = Variable<String>(prompt.value);
    }
    if (explanation.present) {
      map['explanation'] = Variable<String>(explanation.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuizQuestionsCompanion(')
          ..write('id: $id, ')
          ..write('quizId: $quizId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('prompt: $prompt, ')
          ..write('explanation: $explanation')
          ..write(')'))
        .toString();
  }
}

class $QuizOptionsTable extends QuizOptions
    with TableInfo<$QuizOptionsTable, QuizOption> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuizOptionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _questionIdMeta =
      const VerificationMeta('questionId');
  @override
  late final GeneratedColumn<int> questionId = GeneratedColumn<int>(
      'question_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES quiz_questions (id) ON DELETE CASCADE'));
  static const VerificationMeta _sortOrderMeta =
      const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
      'sort_order', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
      'label', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _isCorrectMeta =
      const VerificationMeta('isCorrect');
  @override
  late final GeneratedColumn<bool> isCorrect = GeneratedColumn<bool>(
      'is_correct', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_correct" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns =>
      [id, questionId, sortOrder, label, isCorrect];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'quiz_options';
  @override
  VerificationContext validateIntegrity(Insertable<QuizOption> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('question_id')) {
      context.handle(
          _questionIdMeta,
          questionId.isAcceptableOrUnknown(
              data['question_id']!, _questionIdMeta));
    } else if (isInserting) {
      context.missing(_questionIdMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta,
          sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
          _labelMeta, label.isAcceptableOrUnknown(data['label']!, _labelMeta));
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('is_correct')) {
      context.handle(_isCorrectMeta,
          isCorrect.isAcceptableOrUnknown(data['is_correct']!, _isCorrectMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  QuizOption map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuizOption(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      questionId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}question_id'])!,
      sortOrder: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sort_order'])!,
      label: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}label'])!,
      isCorrect: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_correct'])!,
    );
  }

  @override
  $QuizOptionsTable createAlias(String alias) {
    return $QuizOptionsTable(attachedDatabase, alias);
  }
}

class QuizOption extends DataClass implements Insertable<QuizOption> {
  final int id;
  final int questionId;
  final int sortOrder;

  /// Named `label` rather than `text`: `text` collides with the SQL type
  /// helper drift_dev resolves columns against, which makes code generation
  /// fail for this table.
  final String label;
  final bool isCorrect;
  const QuizOption(
      {required this.id,
      required this.questionId,
      required this.sortOrder,
      required this.label,
      required this.isCorrect});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['question_id'] = Variable<int>(questionId);
    map['sort_order'] = Variable<int>(sortOrder);
    map['label'] = Variable<String>(label);
    map['is_correct'] = Variable<bool>(isCorrect);
    return map;
  }

  QuizOptionsCompanion toCompanion(bool nullToAbsent) {
    return QuizOptionsCompanion(
      id: Value(id),
      questionId: Value(questionId),
      sortOrder: Value(sortOrder),
      label: Value(label),
      isCorrect: Value(isCorrect),
    );
  }

  factory QuizOption.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuizOption(
      id: serializer.fromJson<int>(json['id']),
      questionId: serializer.fromJson<int>(json['questionId']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      label: serializer.fromJson<String>(json['label']),
      isCorrect: serializer.fromJson<bool>(json['isCorrect']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'questionId': serializer.toJson<int>(questionId),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'label': serializer.toJson<String>(label),
      'isCorrect': serializer.toJson<bool>(isCorrect),
    };
  }

  QuizOption copyWith(
          {int? id,
          int? questionId,
          int? sortOrder,
          String? label,
          bool? isCorrect}) =>
      QuizOption(
        id: id ?? this.id,
        questionId: questionId ?? this.questionId,
        sortOrder: sortOrder ?? this.sortOrder,
        label: label ?? this.label,
        isCorrect: isCorrect ?? this.isCorrect,
      );
  QuizOption copyWithCompanion(QuizOptionsCompanion data) {
    return QuizOption(
      id: data.id.present ? data.id.value : this.id,
      questionId:
          data.questionId.present ? data.questionId.value : this.questionId,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      label: data.label.present ? data.label.value : this.label,
      isCorrect: data.isCorrect.present ? data.isCorrect.value : this.isCorrect,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuizOption(')
          ..write('id: $id, ')
          ..write('questionId: $questionId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('label: $label, ')
          ..write('isCorrect: $isCorrect')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, questionId, sortOrder, label, isCorrect);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuizOption &&
          other.id == this.id &&
          other.questionId == this.questionId &&
          other.sortOrder == this.sortOrder &&
          other.label == this.label &&
          other.isCorrect == this.isCorrect);
}

class QuizOptionsCompanion extends UpdateCompanion<QuizOption> {
  final Value<int> id;
  final Value<int> questionId;
  final Value<int> sortOrder;
  final Value<String> label;
  final Value<bool> isCorrect;
  const QuizOptionsCompanion({
    this.id = const Value.absent(),
    this.questionId = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.label = const Value.absent(),
    this.isCorrect = const Value.absent(),
  });
  QuizOptionsCompanion.insert({
    this.id = const Value.absent(),
    required int questionId,
    required int sortOrder,
    required String label,
    this.isCorrect = const Value.absent(),
  })  : questionId = Value(questionId),
        sortOrder = Value(sortOrder),
        label = Value(label);
  static Insertable<QuizOption> custom({
    Expression<int>? id,
    Expression<int>? questionId,
    Expression<int>? sortOrder,
    Expression<String>? label,
    Expression<bool>? isCorrect,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (questionId != null) 'question_id': questionId,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (label != null) 'label': label,
      if (isCorrect != null) 'is_correct': isCorrect,
    });
  }

  QuizOptionsCompanion copyWith(
      {Value<int>? id,
      Value<int>? questionId,
      Value<int>? sortOrder,
      Value<String>? label,
      Value<bool>? isCorrect}) {
    return QuizOptionsCompanion(
      id: id ?? this.id,
      questionId: questionId ?? this.questionId,
      sortOrder: sortOrder ?? this.sortOrder,
      label: label ?? this.label,
      isCorrect: isCorrect ?? this.isCorrect,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (questionId.present) {
      map['question_id'] = Variable<int>(questionId.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (isCorrect.present) {
      map['is_correct'] = Variable<bool>(isCorrect.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuizOptionsCompanion(')
          ..write('id: $id, ')
          ..write('questionId: $questionId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('label: $label, ')
          ..write('isCorrect: $isCorrect')
          ..write(')'))
        .toString();
  }
}

class $StoryProgressTable extends StoryProgress
    with TableInfo<$StoryProgressTable, StoryProgressData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoryProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _storyIdMeta =
      const VerificationMeta('storyId');
  @override
  late final GeneratedColumn<int> storyId = GeneratedColumn<int>(
      'story_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES stories (id) ON DELETE CASCADE'));
  static const VerificationMeta _currentPageMeta =
      const VerificationMeta('currentPage');
  @override
  late final GeneratedColumn<int> currentPage = GeneratedColumn<int>(
      'current_page', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _totalPagesMeta =
      const VerificationMeta('totalPages');
  @override
  late final GeneratedColumn<int> totalPages = GeneratedColumn<int>(
      'total_pages', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _percentageMeta =
      const VerificationMeta('percentage');
  @override
  late final GeneratedColumn<double> percentage = GeneratedColumn<double>(
      'percentage', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _totalReadingSecondsMeta =
      const VerificationMeta('totalReadingSeconds');
  @override
  late final GeneratedColumn<int> totalReadingSeconds = GeneratedColumn<int>(
      'total_reading_seconds', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _startedAtMillisMeta =
      const VerificationMeta('startedAtMillis');
  @override
  late final GeneratedColumn<int> startedAtMillis = GeneratedColumn<int>(
      'started_at_millis', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _lastReadAtMillisMeta =
      const VerificationMeta('lastReadAtMillis');
  @override
  late final GeneratedColumn<int> lastReadAtMillis = GeneratedColumn<int>(
      'last_read_at_millis', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _completedAtMillisMeta =
      const VerificationMeta('completedAtMillis');
  @override
  late final GeneratedColumn<int> completedAtMillis = GeneratedColumn<int>(
      'completed_at_millis', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        storyId,
        currentPage,
        totalPages,
        percentage,
        totalReadingSeconds,
        startedAtMillis,
        lastReadAtMillis,
        completedAtMillis
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'story_progress';
  @override
  VerificationContext validateIntegrity(Insertable<StoryProgressData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('story_id')) {
      context.handle(_storyIdMeta,
          storyId.isAcceptableOrUnknown(data['story_id']!, _storyIdMeta));
    } else if (isInserting) {
      context.missing(_storyIdMeta);
    }
    if (data.containsKey('current_page')) {
      context.handle(
          _currentPageMeta,
          currentPage.isAcceptableOrUnknown(
              data['current_page']!, _currentPageMeta));
    }
    if (data.containsKey('total_pages')) {
      context.handle(
          _totalPagesMeta,
          totalPages.isAcceptableOrUnknown(
              data['total_pages']!, _totalPagesMeta));
    }
    if (data.containsKey('percentage')) {
      context.handle(
          _percentageMeta,
          percentage.isAcceptableOrUnknown(
              data['percentage']!, _percentageMeta));
    }
    if (data.containsKey('total_reading_seconds')) {
      context.handle(
          _totalReadingSecondsMeta,
          totalReadingSeconds.isAcceptableOrUnknown(
              data['total_reading_seconds']!, _totalReadingSecondsMeta));
    }
    if (data.containsKey('started_at_millis')) {
      context.handle(
          _startedAtMillisMeta,
          startedAtMillis.isAcceptableOrUnknown(
              data['started_at_millis']!, _startedAtMillisMeta));
    }
    if (data.containsKey('last_read_at_millis')) {
      context.handle(
          _lastReadAtMillisMeta,
          lastReadAtMillis.isAcceptableOrUnknown(
              data['last_read_at_millis']!, _lastReadAtMillisMeta));
    }
    if (data.containsKey('completed_at_millis')) {
      context.handle(
          _completedAtMillisMeta,
          completedAtMillis.isAcceptableOrUnknown(
              data['completed_at_millis']!, _completedAtMillisMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {storyId},
      ];
  @override
  StoryProgressData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoryProgressData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      storyId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}story_id'])!,
      currentPage: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}current_page'])!,
      totalPages: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}total_pages'])!,
      percentage: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}percentage'])!,
      totalReadingSeconds: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}total_reading_seconds'])!,
      startedAtMillis: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}started_at_millis']),
      lastReadAtMillis: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}last_read_at_millis']),
      completedAtMillis: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}completed_at_millis']),
    );
  }

  @override
  $StoryProgressTable createAlias(String alias) {
    return $StoryProgressTable(attachedDatabase, alias);
  }
}

class StoryProgressData extends DataClass
    implements Insertable<StoryProgressData> {
  final int id;
  final int storyId;
  final int currentPage;
  final int totalPages;
  final double percentage;
  final int totalReadingSeconds;
  final int? startedAtMillis;
  final int? lastReadAtMillis;
  final int? completedAtMillis;
  const StoryProgressData(
      {required this.id,
      required this.storyId,
      required this.currentPage,
      required this.totalPages,
      required this.percentage,
      required this.totalReadingSeconds,
      this.startedAtMillis,
      this.lastReadAtMillis,
      this.completedAtMillis});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['story_id'] = Variable<int>(storyId);
    map['current_page'] = Variable<int>(currentPage);
    map['total_pages'] = Variable<int>(totalPages);
    map['percentage'] = Variable<double>(percentage);
    map['total_reading_seconds'] = Variable<int>(totalReadingSeconds);
    if (!nullToAbsent || startedAtMillis != null) {
      map['started_at_millis'] = Variable<int>(startedAtMillis);
    }
    if (!nullToAbsent || lastReadAtMillis != null) {
      map['last_read_at_millis'] = Variable<int>(lastReadAtMillis);
    }
    if (!nullToAbsent || completedAtMillis != null) {
      map['completed_at_millis'] = Variable<int>(completedAtMillis);
    }
    return map;
  }

  StoryProgressCompanion toCompanion(bool nullToAbsent) {
    return StoryProgressCompanion(
      id: Value(id),
      storyId: Value(storyId),
      currentPage: Value(currentPage),
      totalPages: Value(totalPages),
      percentage: Value(percentage),
      totalReadingSeconds: Value(totalReadingSeconds),
      startedAtMillis: startedAtMillis == null && nullToAbsent
          ? const Value.absent()
          : Value(startedAtMillis),
      lastReadAtMillis: lastReadAtMillis == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReadAtMillis),
      completedAtMillis: completedAtMillis == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAtMillis),
    );
  }

  factory StoryProgressData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoryProgressData(
      id: serializer.fromJson<int>(json['id']),
      storyId: serializer.fromJson<int>(json['storyId']),
      currentPage: serializer.fromJson<int>(json['currentPage']),
      totalPages: serializer.fromJson<int>(json['totalPages']),
      percentage: serializer.fromJson<double>(json['percentage']),
      totalReadingSeconds:
          serializer.fromJson<int>(json['totalReadingSeconds']),
      startedAtMillis: serializer.fromJson<int?>(json['startedAtMillis']),
      lastReadAtMillis: serializer.fromJson<int?>(json['lastReadAtMillis']),
      completedAtMillis: serializer.fromJson<int?>(json['completedAtMillis']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'storyId': serializer.toJson<int>(storyId),
      'currentPage': serializer.toJson<int>(currentPage),
      'totalPages': serializer.toJson<int>(totalPages),
      'percentage': serializer.toJson<double>(percentage),
      'totalReadingSeconds': serializer.toJson<int>(totalReadingSeconds),
      'startedAtMillis': serializer.toJson<int?>(startedAtMillis),
      'lastReadAtMillis': serializer.toJson<int?>(lastReadAtMillis),
      'completedAtMillis': serializer.toJson<int?>(completedAtMillis),
    };
  }

  StoryProgressData copyWith(
          {int? id,
          int? storyId,
          int? currentPage,
          int? totalPages,
          double? percentage,
          int? totalReadingSeconds,
          Value<int?> startedAtMillis = const Value.absent(),
          Value<int?> lastReadAtMillis = const Value.absent(),
          Value<int?> completedAtMillis = const Value.absent()}) =>
      StoryProgressData(
        id: id ?? this.id,
        storyId: storyId ?? this.storyId,
        currentPage: currentPage ?? this.currentPage,
        totalPages: totalPages ?? this.totalPages,
        percentage: percentage ?? this.percentage,
        totalReadingSeconds: totalReadingSeconds ?? this.totalReadingSeconds,
        startedAtMillis: startedAtMillis.present
            ? startedAtMillis.value
            : this.startedAtMillis,
        lastReadAtMillis: lastReadAtMillis.present
            ? lastReadAtMillis.value
            : this.lastReadAtMillis,
        completedAtMillis: completedAtMillis.present
            ? completedAtMillis.value
            : this.completedAtMillis,
      );
  StoryProgressData copyWithCompanion(StoryProgressCompanion data) {
    return StoryProgressData(
      id: data.id.present ? data.id.value : this.id,
      storyId: data.storyId.present ? data.storyId.value : this.storyId,
      currentPage:
          data.currentPage.present ? data.currentPage.value : this.currentPage,
      totalPages:
          data.totalPages.present ? data.totalPages.value : this.totalPages,
      percentage:
          data.percentage.present ? data.percentage.value : this.percentage,
      totalReadingSeconds: data.totalReadingSeconds.present
          ? data.totalReadingSeconds.value
          : this.totalReadingSeconds,
      startedAtMillis: data.startedAtMillis.present
          ? data.startedAtMillis.value
          : this.startedAtMillis,
      lastReadAtMillis: data.lastReadAtMillis.present
          ? data.lastReadAtMillis.value
          : this.lastReadAtMillis,
      completedAtMillis: data.completedAtMillis.present
          ? data.completedAtMillis.value
          : this.completedAtMillis,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoryProgressData(')
          ..write('id: $id, ')
          ..write('storyId: $storyId, ')
          ..write('currentPage: $currentPage, ')
          ..write('totalPages: $totalPages, ')
          ..write('percentage: $percentage, ')
          ..write('totalReadingSeconds: $totalReadingSeconds, ')
          ..write('startedAtMillis: $startedAtMillis, ')
          ..write('lastReadAtMillis: $lastReadAtMillis, ')
          ..write('completedAtMillis: $completedAtMillis')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      storyId,
      currentPage,
      totalPages,
      percentage,
      totalReadingSeconds,
      startedAtMillis,
      lastReadAtMillis,
      completedAtMillis);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoryProgressData &&
          other.id == this.id &&
          other.storyId == this.storyId &&
          other.currentPage == this.currentPage &&
          other.totalPages == this.totalPages &&
          other.percentage == this.percentage &&
          other.totalReadingSeconds == this.totalReadingSeconds &&
          other.startedAtMillis == this.startedAtMillis &&
          other.lastReadAtMillis == this.lastReadAtMillis &&
          other.completedAtMillis == this.completedAtMillis);
}

class StoryProgressCompanion extends UpdateCompanion<StoryProgressData> {
  final Value<int> id;
  final Value<int> storyId;
  final Value<int> currentPage;
  final Value<int> totalPages;
  final Value<double> percentage;
  final Value<int> totalReadingSeconds;
  final Value<int?> startedAtMillis;
  final Value<int?> lastReadAtMillis;
  final Value<int?> completedAtMillis;
  const StoryProgressCompanion({
    this.id = const Value.absent(),
    this.storyId = const Value.absent(),
    this.currentPage = const Value.absent(),
    this.totalPages = const Value.absent(),
    this.percentage = const Value.absent(),
    this.totalReadingSeconds = const Value.absent(),
    this.startedAtMillis = const Value.absent(),
    this.lastReadAtMillis = const Value.absent(),
    this.completedAtMillis = const Value.absent(),
  });
  StoryProgressCompanion.insert({
    this.id = const Value.absent(),
    required int storyId,
    this.currentPage = const Value.absent(),
    this.totalPages = const Value.absent(),
    this.percentage = const Value.absent(),
    this.totalReadingSeconds = const Value.absent(),
    this.startedAtMillis = const Value.absent(),
    this.lastReadAtMillis = const Value.absent(),
    this.completedAtMillis = const Value.absent(),
  }) : storyId = Value(storyId);
  static Insertable<StoryProgressData> custom({
    Expression<int>? id,
    Expression<int>? storyId,
    Expression<int>? currentPage,
    Expression<int>? totalPages,
    Expression<double>? percentage,
    Expression<int>? totalReadingSeconds,
    Expression<int>? startedAtMillis,
    Expression<int>? lastReadAtMillis,
    Expression<int>? completedAtMillis,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storyId != null) 'story_id': storyId,
      if (currentPage != null) 'current_page': currentPage,
      if (totalPages != null) 'total_pages': totalPages,
      if (percentage != null) 'percentage': percentage,
      if (totalReadingSeconds != null)
        'total_reading_seconds': totalReadingSeconds,
      if (startedAtMillis != null) 'started_at_millis': startedAtMillis,
      if (lastReadAtMillis != null) 'last_read_at_millis': lastReadAtMillis,
      if (completedAtMillis != null) 'completed_at_millis': completedAtMillis,
    });
  }

  StoryProgressCompanion copyWith(
      {Value<int>? id,
      Value<int>? storyId,
      Value<int>? currentPage,
      Value<int>? totalPages,
      Value<double>? percentage,
      Value<int>? totalReadingSeconds,
      Value<int?>? startedAtMillis,
      Value<int?>? lastReadAtMillis,
      Value<int?>? completedAtMillis}) {
    return StoryProgressCompanion(
      id: id ?? this.id,
      storyId: storyId ?? this.storyId,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      percentage: percentage ?? this.percentage,
      totalReadingSeconds: totalReadingSeconds ?? this.totalReadingSeconds,
      startedAtMillis: startedAtMillis ?? this.startedAtMillis,
      lastReadAtMillis: lastReadAtMillis ?? this.lastReadAtMillis,
      completedAtMillis: completedAtMillis ?? this.completedAtMillis,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (storyId.present) {
      map['story_id'] = Variable<int>(storyId.value);
    }
    if (currentPage.present) {
      map['current_page'] = Variable<int>(currentPage.value);
    }
    if (totalPages.present) {
      map['total_pages'] = Variable<int>(totalPages.value);
    }
    if (percentage.present) {
      map['percentage'] = Variable<double>(percentage.value);
    }
    if (totalReadingSeconds.present) {
      map['total_reading_seconds'] = Variable<int>(totalReadingSeconds.value);
    }
    if (startedAtMillis.present) {
      map['started_at_millis'] = Variable<int>(startedAtMillis.value);
    }
    if (lastReadAtMillis.present) {
      map['last_read_at_millis'] = Variable<int>(lastReadAtMillis.value);
    }
    if (completedAtMillis.present) {
      map['completed_at_millis'] = Variable<int>(completedAtMillis.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoryProgressCompanion(')
          ..write('id: $id, ')
          ..write('storyId: $storyId, ')
          ..write('currentPage: $currentPage, ')
          ..write('totalPages: $totalPages, ')
          ..write('percentage: $percentage, ')
          ..write('totalReadingSeconds: $totalReadingSeconds, ')
          ..write('startedAtMillis: $startedAtMillis, ')
          ..write('lastReadAtMillis: $lastReadAtMillis, ')
          ..write('completedAtMillis: $completedAtMillis')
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
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _storyIdMeta =
      const VerificationMeta('storyId');
  @override
  late final GeneratedColumn<int> storyId = GeneratedColumn<int>(
      'story_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES stories (id) ON DELETE CASCADE'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [id, storyId, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bookmarks';
  @override
  VerificationContext validateIntegrity(Insertable<Bookmark> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('story_id')) {
      context.handle(_storyIdMeta,
          storyId.isAcceptableOrUnknown(data['story_id']!, _storyIdMeta));
    } else if (isInserting) {
      context.missing(_storyIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {storyId},
      ];
  @override
  Bookmark map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Bookmark(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      storyId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}story_id'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $BookmarksTable createAlias(String alias) {
    return $BookmarksTable(attachedDatabase, alias);
  }
}

class Bookmark extends DataClass implements Insertable<Bookmark> {
  final int id;
  final int storyId;
  final DateTime createdAt;
  const Bookmark(
      {required this.id, required this.storyId, required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['story_id'] = Variable<int>(storyId);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  BookmarksCompanion toCompanion(bool nullToAbsent) {
    return BookmarksCompanion(
      id: Value(id),
      storyId: Value(storyId),
      createdAt: Value(createdAt),
    );
  }

  factory Bookmark.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Bookmark(
      id: serializer.fromJson<int>(json['id']),
      storyId: serializer.fromJson<int>(json['storyId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'storyId': serializer.toJson<int>(storyId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Bookmark copyWith({int? id, int? storyId, DateTime? createdAt}) => Bookmark(
        id: id ?? this.id,
        storyId: storyId ?? this.storyId,
        createdAt: createdAt ?? this.createdAt,
      );
  Bookmark copyWithCompanion(BookmarksCompanion data) {
    return Bookmark(
      id: data.id.present ? data.id.value : this.id,
      storyId: data.storyId.present ? data.storyId.value : this.storyId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Bookmark(')
          ..write('id: $id, ')
          ..write('storyId: $storyId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, storyId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Bookmark &&
          other.id == this.id &&
          other.storyId == this.storyId &&
          other.createdAt == this.createdAt);
}

class BookmarksCompanion extends UpdateCompanion<Bookmark> {
  final Value<int> id;
  final Value<int> storyId;
  final Value<DateTime> createdAt;
  const BookmarksCompanion({
    this.id = const Value.absent(),
    this.storyId = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  BookmarksCompanion.insert({
    this.id = const Value.absent(),
    required int storyId,
    this.createdAt = const Value.absent(),
  }) : storyId = Value(storyId);
  static Insertable<Bookmark> custom({
    Expression<int>? id,
    Expression<int>? storyId,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storyId != null) 'story_id': storyId,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  BookmarksCompanion copyWith(
      {Value<int>? id, Value<int>? storyId, Value<DateTime>? createdAt}) {
    return BookmarksCompanion(
      id: id ?? this.id,
      storyId: storyId ?? this.storyId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (storyId.present) {
      map['story_id'] = Variable<int>(storyId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookmarksCompanion(')
          ..write('id: $id, ')
          ..write('storyId: $storyId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $CollectionsTable extends Collections
    with TableInfo<$CollectionsTable, Collection> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CollectionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _descriptionMeta =
      const VerificationMeta('description');
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
      'description', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _emojiMeta = const VerificationMeta('emoji');
  @override
  late final GeneratedColumn<String> emoji = GeneratedColumn<String>(
      'emoji', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('📚'));
  static const VerificationMeta _isSystemMeta =
      const VerificationMeta('isSystem');
  @override
  late final GeneratedColumn<bool> isSystem = GeneratedColumn<bool>(
      'is_system', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_system" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [id, name, description, emoji, isSystem, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'collections';
  @override
  VerificationContext validateIntegrity(Insertable<Collection> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
          _descriptionMeta,
          description.isAcceptableOrUnknown(
              data['description']!, _descriptionMeta));
    }
    if (data.containsKey('emoji')) {
      context.handle(
          _emojiMeta, emoji.isAcceptableOrUnknown(data['emoji']!, _emojiMeta));
    }
    if (data.containsKey('is_system')) {
      context.handle(_isSystemMeta,
          isSystem.isAcceptableOrUnknown(data['is_system']!, _isSystemMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Collection map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Collection(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      description: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}description'])!,
      emoji: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}emoji'])!,
      isSystem: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_system'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $CollectionsTable createAlias(String alias) {
    return $CollectionsTable(attachedDatabase, alias);
  }
}

class Collection extends DataClass implements Insertable<Collection> {
  final int id;
  final String name;
  final String description;
  final String emoji;

  /// Default collections (Favorites, Completed, Bookmarked, Currently Reading)
  /// are driven by app state rather than user-curated rows, so they cannot be
  /// renamed or deleted.
  final bool isSystem;
  final DateTime createdAt;
  const Collection(
      {required this.id,
      required this.name,
      required this.description,
      required this.emoji,
      required this.isSystem,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['description'] = Variable<String>(description);
    map['emoji'] = Variable<String>(emoji);
    map['is_system'] = Variable<bool>(isSystem);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CollectionsCompanion toCompanion(bool nullToAbsent) {
    return CollectionsCompanion(
      id: Value(id),
      name: Value(name),
      description: Value(description),
      emoji: Value(emoji),
      isSystem: Value(isSystem),
      createdAt: Value(createdAt),
    );
  }

  factory Collection.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Collection(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String>(json['description']),
      emoji: serializer.fromJson<String>(json['emoji']),
      isSystem: serializer.fromJson<bool>(json['isSystem']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String>(description),
      'emoji': serializer.toJson<String>(emoji),
      'isSystem': serializer.toJson<bool>(isSystem),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Collection copyWith(
          {int? id,
          String? name,
          String? description,
          String? emoji,
          bool? isSystem,
          DateTime? createdAt}) =>
      Collection(
        id: id ?? this.id,
        name: name ?? this.name,
        description: description ?? this.description,
        emoji: emoji ?? this.emoji,
        isSystem: isSystem ?? this.isSystem,
        createdAt: createdAt ?? this.createdAt,
      );
  Collection copyWithCompanion(CollectionsCompanion data) {
    return Collection(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description:
          data.description.present ? data.description.value : this.description,
      emoji: data.emoji.present ? data.emoji.value : this.emoji,
      isSystem: data.isSystem.present ? data.isSystem.value : this.isSystem,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Collection(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('emoji: $emoji, ')
          ..write('isSystem: $isSystem, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, description, emoji, isSystem, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Collection &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.emoji == this.emoji &&
          other.isSystem == this.isSystem &&
          other.createdAt == this.createdAt);
}

class CollectionsCompanion extends UpdateCompanion<Collection> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> description;
  final Value<String> emoji;
  final Value<bool> isSystem;
  final Value<DateTime> createdAt;
  const CollectionsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.emoji = const Value.absent(),
    this.isSystem = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  CollectionsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.description = const Value.absent(),
    this.emoji = const Value.absent(),
    this.isSystem = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Collection> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? emoji,
    Expression<bool>? isSystem,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (emoji != null) 'emoji': emoji,
      if (isSystem != null) 'is_system': isSystem,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  CollectionsCompanion copyWith(
      {Value<int>? id,
      Value<String>? name,
      Value<String>? description,
      Value<String>? emoji,
      Value<bool>? isSystem,
      Value<DateTime>? createdAt}) {
    return CollectionsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      emoji: emoji ?? this.emoji,
      isSystem: isSystem ?? this.isSystem,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (emoji.present) {
      map['emoji'] = Variable<String>(emoji.value);
    }
    if (isSystem.present) {
      map['is_system'] = Variable<bool>(isSystem.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CollectionsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('emoji: $emoji, ')
          ..write('isSystem: $isSystem, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $CollectionStoriesTable extends CollectionStories
    with TableInfo<$CollectionStoriesTable, CollectionStory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CollectionStoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _collectionIdMeta =
      const VerificationMeta('collectionId');
  @override
  late final GeneratedColumn<int> collectionId = GeneratedColumn<int>(
      'collection_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES collections (id) ON DELETE CASCADE'));
  static const VerificationMeta _storyIdMeta =
      const VerificationMeta('storyId');
  @override
  late final GeneratedColumn<int> storyId = GeneratedColumn<int>(
      'story_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES stories (id) ON DELETE CASCADE'));
  static const VerificationMeta _sortOrderMeta =
      const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
      'sort_order', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _addedAtMeta =
      const VerificationMeta('addedAt');
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
      'added_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [id, collectionId, storyId, sortOrder, addedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'collection_stories';
  @override
  VerificationContext validateIntegrity(Insertable<CollectionStory> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('collection_id')) {
      context.handle(
          _collectionIdMeta,
          collectionId.isAcceptableOrUnknown(
              data['collection_id']!, _collectionIdMeta));
    } else if (isInserting) {
      context.missing(_collectionIdMeta);
    }
    if (data.containsKey('story_id')) {
      context.handle(_storyIdMeta,
          storyId.isAcceptableOrUnknown(data['story_id']!, _storyIdMeta));
    } else if (isInserting) {
      context.missing(_storyIdMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta,
          sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    }
    if (data.containsKey('added_at')) {
      context.handle(_addedAtMeta,
          addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {collectionId, storyId},
      ];
  @override
  CollectionStory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CollectionStory(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      collectionId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}collection_id'])!,
      storyId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}story_id'])!,
      sortOrder: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sort_order'])!,
      addedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}added_at'])!,
    );
  }

  @override
  $CollectionStoriesTable createAlias(String alias) {
    return $CollectionStoriesTable(attachedDatabase, alias);
  }
}

class CollectionStory extends DataClass implements Insertable<CollectionStory> {
  final int id;
  final int collectionId;
  final int storyId;
  final int sortOrder;
  final DateTime addedAt;
  const CollectionStory(
      {required this.id,
      required this.collectionId,
      required this.storyId,
      required this.sortOrder,
      required this.addedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['collection_id'] = Variable<int>(collectionId);
    map['story_id'] = Variable<int>(storyId);
    map['sort_order'] = Variable<int>(sortOrder);
    map['added_at'] = Variable<DateTime>(addedAt);
    return map;
  }

  CollectionStoriesCompanion toCompanion(bool nullToAbsent) {
    return CollectionStoriesCompanion(
      id: Value(id),
      collectionId: Value(collectionId),
      storyId: Value(storyId),
      sortOrder: Value(sortOrder),
      addedAt: Value(addedAt),
    );
  }

  factory CollectionStory.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CollectionStory(
      id: serializer.fromJson<int>(json['id']),
      collectionId: serializer.fromJson<int>(json['collectionId']),
      storyId: serializer.fromJson<int>(json['storyId']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'collectionId': serializer.toJson<int>(collectionId),
      'storyId': serializer.toJson<int>(storyId),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'addedAt': serializer.toJson<DateTime>(addedAt),
    };
  }

  CollectionStory copyWith(
          {int? id,
          int? collectionId,
          int? storyId,
          int? sortOrder,
          DateTime? addedAt}) =>
      CollectionStory(
        id: id ?? this.id,
        collectionId: collectionId ?? this.collectionId,
        storyId: storyId ?? this.storyId,
        sortOrder: sortOrder ?? this.sortOrder,
        addedAt: addedAt ?? this.addedAt,
      );
  CollectionStory copyWithCompanion(CollectionStoriesCompanion data) {
    return CollectionStory(
      id: data.id.present ? data.id.value : this.id,
      collectionId: data.collectionId.present
          ? data.collectionId.value
          : this.collectionId,
      storyId: data.storyId.present ? data.storyId.value : this.storyId,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CollectionStory(')
          ..write('id: $id, ')
          ..write('collectionId: $collectionId, ')
          ..write('storyId: $storyId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, collectionId, storyId, sortOrder, addedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CollectionStory &&
          other.id == this.id &&
          other.collectionId == this.collectionId &&
          other.storyId == this.storyId &&
          other.sortOrder == this.sortOrder &&
          other.addedAt == this.addedAt);
}

class CollectionStoriesCompanion extends UpdateCompanion<CollectionStory> {
  final Value<int> id;
  final Value<int> collectionId;
  final Value<int> storyId;
  final Value<int> sortOrder;
  final Value<DateTime> addedAt;
  const CollectionStoriesCompanion({
    this.id = const Value.absent(),
    this.collectionId = const Value.absent(),
    this.storyId = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.addedAt = const Value.absent(),
  });
  CollectionStoriesCompanion.insert({
    this.id = const Value.absent(),
    required int collectionId,
    required int storyId,
    this.sortOrder = const Value.absent(),
    this.addedAt = const Value.absent(),
  })  : collectionId = Value(collectionId),
        storyId = Value(storyId);
  static Insertable<CollectionStory> custom({
    Expression<int>? id,
    Expression<int>? collectionId,
    Expression<int>? storyId,
    Expression<int>? sortOrder,
    Expression<DateTime>? addedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (collectionId != null) 'collection_id': collectionId,
      if (storyId != null) 'story_id': storyId,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (addedAt != null) 'added_at': addedAt,
    });
  }

  CollectionStoriesCompanion copyWith(
      {Value<int>? id,
      Value<int>? collectionId,
      Value<int>? storyId,
      Value<int>? sortOrder,
      Value<DateTime>? addedAt}) {
    return CollectionStoriesCompanion(
      id: id ?? this.id,
      collectionId: collectionId ?? this.collectionId,
      storyId: storyId ?? this.storyId,
      sortOrder: sortOrder ?? this.sortOrder,
      addedAt: addedAt ?? this.addedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (collectionId.present) {
      map['collection_id'] = Variable<int>(collectionId.value);
    }
    if (storyId.present) {
      map['story_id'] = Variable<int>(storyId.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CollectionStoriesCompanion(')
          ..write('id: $id, ')
          ..write('collectionId: $collectionId, ')
          ..write('storyId: $storyId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }
}

class $AchievementsTable extends Achievements
    with TableInfo<$AchievementsTable, Achievement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AchievementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
      'code', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _descriptionMeta =
      const VerificationMeta('description');
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
      'description', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _emojiMeta = const VerificationMeta('emoji');
  @override
  late final GeneratedColumn<String> emoji = GeneratedColumn<String>(
      'emoji', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _thresholdMeta =
      const VerificationMeta('threshold');
  @override
  late final GeneratedColumn<int> threshold = GeneratedColumn<int>(
      'threshold', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  @override
  List<GeneratedColumn> get $columns =>
      [id, code, name, description, emoji, threshold];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'achievements';
  @override
  VerificationContext validateIntegrity(Insertable<Achievement> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('code')) {
      context.handle(
          _codeMeta, code.isAcceptableOrUnknown(data['code']!, _codeMeta));
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
          _descriptionMeta,
          description.isAcceptableOrUnknown(
              data['description']!, _descriptionMeta));
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('emoji')) {
      context.handle(
          _emojiMeta, emoji.isAcceptableOrUnknown(data['emoji']!, _emojiMeta));
    } else if (isInserting) {
      context.missing(_emojiMeta);
    }
    if (data.containsKey('threshold')) {
      context.handle(_thresholdMeta,
          threshold.isAcceptableOrUnknown(data['threshold']!, _thresholdMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Achievement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Achievement(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      code: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}code'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      description: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}description'])!,
      emoji: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}emoji'])!,
      threshold: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}threshold'])!,
    );
  }

  @override
  $AchievementsTable createAlias(String alias) {
    return $AchievementsTable(attachedDatabase, alias);
  }
}

class Achievement extends DataClass implements Insertable<Achievement> {
  final int id;
  final String code;
  final String name;
  final String description;
  final String emoji;
  final int threshold;
  const Achievement(
      {required this.id,
      required this.code,
      required this.name,
      required this.description,
      required this.emoji,
      required this.threshold});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['code'] = Variable<String>(code);
    map['name'] = Variable<String>(name);
    map['description'] = Variable<String>(description);
    map['emoji'] = Variable<String>(emoji);
    map['threshold'] = Variable<int>(threshold);
    return map;
  }

  AchievementsCompanion toCompanion(bool nullToAbsent) {
    return AchievementsCompanion(
      id: Value(id),
      code: Value(code),
      name: Value(name),
      description: Value(description),
      emoji: Value(emoji),
      threshold: Value(threshold),
    );
  }

  factory Achievement.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Achievement(
      id: serializer.fromJson<int>(json['id']),
      code: serializer.fromJson<String>(json['code']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String>(json['description']),
      emoji: serializer.fromJson<String>(json['emoji']),
      threshold: serializer.fromJson<int>(json['threshold']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'code': serializer.toJson<String>(code),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String>(description),
      'emoji': serializer.toJson<String>(emoji),
      'threshold': serializer.toJson<int>(threshold),
    };
  }

  Achievement copyWith(
          {int? id,
          String? code,
          String? name,
          String? description,
          String? emoji,
          int? threshold}) =>
      Achievement(
        id: id ?? this.id,
        code: code ?? this.code,
        name: name ?? this.name,
        description: description ?? this.description,
        emoji: emoji ?? this.emoji,
        threshold: threshold ?? this.threshold,
      );
  Achievement copyWithCompanion(AchievementsCompanion data) {
    return Achievement(
      id: data.id.present ? data.id.value : this.id,
      code: data.code.present ? data.code.value : this.code,
      name: data.name.present ? data.name.value : this.name,
      description:
          data.description.present ? data.description.value : this.description,
      emoji: data.emoji.present ? data.emoji.value : this.emoji,
      threshold: data.threshold.present ? data.threshold.value : this.threshold,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Achievement(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('emoji: $emoji, ')
          ..write('threshold: $threshold')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, code, name, description, emoji, threshold);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Achievement &&
          other.id == this.id &&
          other.code == this.code &&
          other.name == this.name &&
          other.description == this.description &&
          other.emoji == this.emoji &&
          other.threshold == this.threshold);
}

class AchievementsCompanion extends UpdateCompanion<Achievement> {
  final Value<int> id;
  final Value<String> code;
  final Value<String> name;
  final Value<String> description;
  final Value<String> emoji;
  final Value<int> threshold;
  const AchievementsCompanion({
    this.id = const Value.absent(),
    this.code = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.emoji = const Value.absent(),
    this.threshold = const Value.absent(),
  });
  AchievementsCompanion.insert({
    this.id = const Value.absent(),
    required String code,
    required String name,
    required String description,
    required String emoji,
    this.threshold = const Value.absent(),
  })  : code = Value(code),
        name = Value(name),
        description = Value(description),
        emoji = Value(emoji);
  static Insertable<Achievement> custom({
    Expression<int>? id,
    Expression<String>? code,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? emoji,
    Expression<int>? threshold,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (code != null) 'code': code,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (emoji != null) 'emoji': emoji,
      if (threshold != null) 'threshold': threshold,
    });
  }

  AchievementsCompanion copyWith(
      {Value<int>? id,
      Value<String>? code,
      Value<String>? name,
      Value<String>? description,
      Value<String>? emoji,
      Value<int>? threshold}) {
    return AchievementsCompanion(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      description: description ?? this.description,
      emoji: emoji ?? this.emoji,
      threshold: threshold ?? this.threshold,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (emoji.present) {
      map['emoji'] = Variable<String>(emoji.value);
    }
    if (threshold.present) {
      map['threshold'] = Variable<int>(threshold.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AchievementsCompanion(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('emoji: $emoji, ')
          ..write('threshold: $threshold')
          ..write(')'))
        .toString();
  }
}

class $UserAchievementsTable extends UserAchievements
    with TableInfo<$UserAchievementsTable, UserAchievement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserAchievementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _achievementIdMeta =
      const VerificationMeta('achievementId');
  @override
  late final GeneratedColumn<int> achievementId = GeneratedColumn<int>(
      'achievement_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES achievements (id) ON DELETE CASCADE'));
  static const VerificationMeta _unlockedAtMeta =
      const VerificationMeta('unlockedAt');
  @override
  late final GeneratedColumn<DateTime> unlockedAt = GeneratedColumn<DateTime>(
      'unlocked_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [id, achievementId, unlockedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_achievements';
  @override
  VerificationContext validateIntegrity(Insertable<UserAchievement> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('achievement_id')) {
      context.handle(
          _achievementIdMeta,
          achievementId.isAcceptableOrUnknown(
              data['achievement_id']!, _achievementIdMeta));
    } else if (isInserting) {
      context.missing(_achievementIdMeta);
    }
    if (data.containsKey('unlocked_at')) {
      context.handle(
          _unlockedAtMeta,
          unlockedAt.isAcceptableOrUnknown(
              data['unlocked_at']!, _unlockedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {achievementId},
      ];
  @override
  UserAchievement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserAchievement(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      achievementId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}achievement_id'])!,
      unlockedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}unlocked_at']),
    );
  }

  @override
  $UserAchievementsTable createAlias(String alias) {
    return $UserAchievementsTable(attachedDatabase, alias);
  }
}

class UserAchievement extends DataClass implements Insertable<UserAchievement> {
  final int id;
  final int achievementId;
  final DateTime? unlockedAt;
  const UserAchievement(
      {required this.id, required this.achievementId, this.unlockedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['achievement_id'] = Variable<int>(achievementId);
    if (!nullToAbsent || unlockedAt != null) {
      map['unlocked_at'] = Variable<DateTime>(unlockedAt);
    }
    return map;
  }

  UserAchievementsCompanion toCompanion(bool nullToAbsent) {
    return UserAchievementsCompanion(
      id: Value(id),
      achievementId: Value(achievementId),
      unlockedAt: unlockedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(unlockedAt),
    );
  }

  factory UserAchievement.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserAchievement(
      id: serializer.fromJson<int>(json['id']),
      achievementId: serializer.fromJson<int>(json['achievementId']),
      unlockedAt: serializer.fromJson<DateTime?>(json['unlockedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'achievementId': serializer.toJson<int>(achievementId),
      'unlockedAt': serializer.toJson<DateTime?>(unlockedAt),
    };
  }

  UserAchievement copyWith(
          {int? id,
          int? achievementId,
          Value<DateTime?> unlockedAt = const Value.absent()}) =>
      UserAchievement(
        id: id ?? this.id,
        achievementId: achievementId ?? this.achievementId,
        unlockedAt: unlockedAt.present ? unlockedAt.value : this.unlockedAt,
      );
  UserAchievement copyWithCompanion(UserAchievementsCompanion data) {
    return UserAchievement(
      id: data.id.present ? data.id.value : this.id,
      achievementId: data.achievementId.present
          ? data.achievementId.value
          : this.achievementId,
      unlockedAt:
          data.unlockedAt.present ? data.unlockedAt.value : this.unlockedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserAchievement(')
          ..write('id: $id, ')
          ..write('achievementId: $achievementId, ')
          ..write('unlockedAt: $unlockedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, achievementId, unlockedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserAchievement &&
          other.id == this.id &&
          other.achievementId == this.achievementId &&
          other.unlockedAt == this.unlockedAt);
}

class UserAchievementsCompanion extends UpdateCompanion<UserAchievement> {
  final Value<int> id;
  final Value<int> achievementId;
  final Value<DateTime?> unlockedAt;
  const UserAchievementsCompanion({
    this.id = const Value.absent(),
    this.achievementId = const Value.absent(),
    this.unlockedAt = const Value.absent(),
  });
  UserAchievementsCompanion.insert({
    this.id = const Value.absent(),
    required int achievementId,
    this.unlockedAt = const Value.absent(),
  }) : achievementId = Value(achievementId);
  static Insertable<UserAchievement> custom({
    Expression<int>? id,
    Expression<int>? achievementId,
    Expression<DateTime>? unlockedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (achievementId != null) 'achievement_id': achievementId,
      if (unlockedAt != null) 'unlocked_at': unlockedAt,
    });
  }

  UserAchievementsCompanion copyWith(
      {Value<int>? id,
      Value<int>? achievementId,
      Value<DateTime?>? unlockedAt}) {
    return UserAchievementsCompanion(
      id: id ?? this.id,
      achievementId: achievementId ?? this.achievementId,
      unlockedAt: unlockedAt ?? this.unlockedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (achievementId.present) {
      map['achievement_id'] = Variable<int>(achievementId.value);
    }
    if (unlockedAt.present) {
      map['unlocked_at'] = Variable<DateTime>(unlockedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserAchievementsCompanion(')
          ..write('id: $id, ')
          ..write('achievementId: $achievementId, ')
          ..write('unlockedAt: $unlockedAt')
          ..write(')'))
        .toString();
  }
}

class $QuizAttemptsTable extends QuizAttempts
    with TableInfo<$QuizAttemptsTable, QuizAttempt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuizAttemptsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _storyIdMeta =
      const VerificationMeta('storyId');
  @override
  late final GeneratedColumn<int> storyId = GeneratedColumn<int>(
      'story_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES stories (id) ON DELETE CASCADE'));
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<int> score = GeneratedColumn<int>(
      'score', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _totalQuestionsMeta =
      const VerificationMeta('totalQuestions');
  @override
  late final GeneratedColumn<int> totalQuestions = GeneratedColumn<int>(
      'total_questions', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _attemptedAtMeta =
      const VerificationMeta('attemptedAt');
  @override
  late final GeneratedColumn<DateTime> attemptedAt = GeneratedColumn<DateTime>(
      'attempted_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [id, storyId, score, totalQuestions, attemptedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'quiz_attempts';
  @override
  VerificationContext validateIntegrity(Insertable<QuizAttempt> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('story_id')) {
      context.handle(_storyIdMeta,
          storyId.isAcceptableOrUnknown(data['story_id']!, _storyIdMeta));
    } else if (isInserting) {
      context.missing(_storyIdMeta);
    }
    if (data.containsKey('score')) {
      context.handle(
          _scoreMeta, score.isAcceptableOrUnknown(data['score']!, _scoreMeta));
    } else if (isInserting) {
      context.missing(_scoreMeta);
    }
    if (data.containsKey('total_questions')) {
      context.handle(
          _totalQuestionsMeta,
          totalQuestions.isAcceptableOrUnknown(
              data['total_questions']!, _totalQuestionsMeta));
    } else if (isInserting) {
      context.missing(_totalQuestionsMeta);
    }
    if (data.containsKey('attempted_at')) {
      context.handle(
          _attemptedAtMeta,
          attemptedAt.isAcceptableOrUnknown(
              data['attempted_at']!, _attemptedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  QuizAttempt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuizAttempt(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      storyId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}story_id'])!,
      score: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}score'])!,
      totalQuestions: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}total_questions'])!,
      attemptedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}attempted_at'])!,
    );
  }

  @override
  $QuizAttemptsTable createAlias(String alias) {
    return $QuizAttemptsTable(attachedDatabase, alias);
  }
}

class QuizAttempt extends DataClass implements Insertable<QuizAttempt> {
  final int id;
  final int storyId;
  final int score;
  final int totalQuestions;
  final DateTime attemptedAt;
  const QuizAttempt(
      {required this.id,
      required this.storyId,
      required this.score,
      required this.totalQuestions,
      required this.attemptedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['story_id'] = Variable<int>(storyId);
    map['score'] = Variable<int>(score);
    map['total_questions'] = Variable<int>(totalQuestions);
    map['attempted_at'] = Variable<DateTime>(attemptedAt);
    return map;
  }

  QuizAttemptsCompanion toCompanion(bool nullToAbsent) {
    return QuizAttemptsCompanion(
      id: Value(id),
      storyId: Value(storyId),
      score: Value(score),
      totalQuestions: Value(totalQuestions),
      attemptedAt: Value(attemptedAt),
    );
  }

  factory QuizAttempt.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuizAttempt(
      id: serializer.fromJson<int>(json['id']),
      storyId: serializer.fromJson<int>(json['storyId']),
      score: serializer.fromJson<int>(json['score']),
      totalQuestions: serializer.fromJson<int>(json['totalQuestions']),
      attemptedAt: serializer.fromJson<DateTime>(json['attemptedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'storyId': serializer.toJson<int>(storyId),
      'score': serializer.toJson<int>(score),
      'totalQuestions': serializer.toJson<int>(totalQuestions),
      'attemptedAt': serializer.toJson<DateTime>(attemptedAt),
    };
  }

  QuizAttempt copyWith(
          {int? id,
          int? storyId,
          int? score,
          int? totalQuestions,
          DateTime? attemptedAt}) =>
      QuizAttempt(
        id: id ?? this.id,
        storyId: storyId ?? this.storyId,
        score: score ?? this.score,
        totalQuestions: totalQuestions ?? this.totalQuestions,
        attemptedAt: attemptedAt ?? this.attemptedAt,
      );
  QuizAttempt copyWithCompanion(QuizAttemptsCompanion data) {
    return QuizAttempt(
      id: data.id.present ? data.id.value : this.id,
      storyId: data.storyId.present ? data.storyId.value : this.storyId,
      score: data.score.present ? data.score.value : this.score,
      totalQuestions: data.totalQuestions.present
          ? data.totalQuestions.value
          : this.totalQuestions,
      attemptedAt:
          data.attemptedAt.present ? data.attemptedAt.value : this.attemptedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuizAttempt(')
          ..write('id: $id, ')
          ..write('storyId: $storyId, ')
          ..write('score: $score, ')
          ..write('totalQuestions: $totalQuestions, ')
          ..write('attemptedAt: $attemptedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, storyId, score, totalQuestions, attemptedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuizAttempt &&
          other.id == this.id &&
          other.storyId == this.storyId &&
          other.score == this.score &&
          other.totalQuestions == this.totalQuestions &&
          other.attemptedAt == this.attemptedAt);
}

class QuizAttemptsCompanion extends UpdateCompanion<QuizAttempt> {
  final Value<int> id;
  final Value<int> storyId;
  final Value<int> score;
  final Value<int> totalQuestions;
  final Value<DateTime> attemptedAt;
  const QuizAttemptsCompanion({
    this.id = const Value.absent(),
    this.storyId = const Value.absent(),
    this.score = const Value.absent(),
    this.totalQuestions = const Value.absent(),
    this.attemptedAt = const Value.absent(),
  });
  QuizAttemptsCompanion.insert({
    this.id = const Value.absent(),
    required int storyId,
    required int score,
    required int totalQuestions,
    this.attemptedAt = const Value.absent(),
  })  : storyId = Value(storyId),
        score = Value(score),
        totalQuestions = Value(totalQuestions);
  static Insertable<QuizAttempt> custom({
    Expression<int>? id,
    Expression<int>? storyId,
    Expression<int>? score,
    Expression<int>? totalQuestions,
    Expression<DateTime>? attemptedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storyId != null) 'story_id': storyId,
      if (score != null) 'score': score,
      if (totalQuestions != null) 'total_questions': totalQuestions,
      if (attemptedAt != null) 'attempted_at': attemptedAt,
    });
  }

  QuizAttemptsCompanion copyWith(
      {Value<int>? id,
      Value<int>? storyId,
      Value<int>? score,
      Value<int>? totalQuestions,
      Value<DateTime>? attemptedAt}) {
    return QuizAttemptsCompanion(
      id: id ?? this.id,
      storyId: storyId ?? this.storyId,
      score: score ?? this.score,
      totalQuestions: totalQuestions ?? this.totalQuestions,
      attemptedAt: attemptedAt ?? this.attemptedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (storyId.present) {
      map['story_id'] = Variable<int>(storyId.value);
    }
    if (score.present) {
      map['score'] = Variable<int>(score.value);
    }
    if (totalQuestions.present) {
      map['total_questions'] = Variable<int>(totalQuestions.value);
    }
    if (attemptedAt.present) {
      map['attempted_at'] = Variable<DateTime>(attemptedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuizAttemptsCompanion(')
          ..write('id: $id, ')
          ..write('storyId: $storyId, ')
          ..write('score: $score, ')
          ..write('totalQuestions: $totalQuestions, ')
          ..write('attemptedAt: $attemptedAt')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
      'key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
      'value', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(Insertable<AppSetting> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
          _keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
          _valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSetting(
      key: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      value: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}value'])!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSetting extends DataClass implements Insertable<AppSetting> {
  final String key;
  final String value;
  const AppSetting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      key: Value(key),
      value: Value(value),
    );
  }

  factory AppSetting.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSetting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppSetting copyWith({String? key, String? value}) => AppSetting(
        key: key ?? this.key,
        value: value ?? this.value,
      );
  AppSetting copyWithCompanion(AppSettingsCompanion data) {
    return AppSetting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSetting(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSetting &&
          other.key == this.key &&
          other.value == this.value);
}

class AppSettingsCompanion extends UpdateCompanion<AppSetting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  })  : key = Value(key),
        value = Value(value);
  static Insertable<AppSetting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsCompanion copyWith(
      {Value<String>? key, Value<String>? value, Value<int>? rowid}) {
    return AppSettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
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
    return (StringBuffer('AppSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AuthorsTable authors = $AuthorsTable(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $LanguagesTable languages = $LanguagesTable(this);
  late final $StoriesTable stories = $StoriesTable(this);
  late final $StoryPagesTable storyPages = $StoryPagesTable(this);
  late final $StoryKeywordsTable storyKeywords = $StoryKeywordsTable(this);
  late final $VocabularyWordsTable vocabularyWords =
      $VocabularyWordsTable(this);
  late final $StoryVocabularyTable storyVocabulary =
      $StoryVocabularyTable(this);
  late final $QuizzesTable quizzes = $QuizzesTable(this);
  late final $QuizQuestionsTable quizQuestions = $QuizQuestionsTable(this);
  late final $QuizOptionsTable quizOptions = $QuizOptionsTable(this);
  late final $StoryProgressTable storyProgress = $StoryProgressTable(this);
  late final $BookmarksTable bookmarks = $BookmarksTable(this);
  late final $CollectionsTable collections = $CollectionsTable(this);
  late final $CollectionStoriesTable collectionStories =
      $CollectionStoriesTable(this);
  late final $AchievementsTable achievements = $AchievementsTable(this);
  late final $UserAchievementsTable userAchievements =
      $UserAchievementsTable(this);
  late final $QuizAttemptsTable quizAttempts = $QuizAttemptsTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        authors,
        categories,
        languages,
        stories,
        storyPages,
        storyKeywords,
        vocabularyWords,
        storyVocabulary,
        quizzes,
        quizQuestions,
        quizOptions,
        storyProgress,
        bookmarks,
        collections,
        collectionStories,
        achievements,
        userAchievements,
        quizAttempts,
        appSettings
      ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules(
        [
          WritePropagation(
            on: TableUpdateQuery.onTableName('stories',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('story_pages', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('stories',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('story_keywords', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('stories',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('story_vocabulary', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('vocabulary_words',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('story_vocabulary', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('stories',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('quizzes', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('quizzes',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('quiz_questions', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('quiz_questions',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('quiz_options', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('stories',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('story_progress', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('stories',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('bookmarks', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('collections',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('collection_stories', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('stories',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('collection_stories', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('achievements',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('user_achievements', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('stories',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('quiz_attempts', kind: UpdateKind.delete),
            ],
          ),
        ],
      );
}

typedef $$AuthorsTableCreateCompanionBuilder = AuthorsCompanion Function({
  Value<int> id,
  required String name,
  Value<String> bio,
});
typedef $$AuthorsTableUpdateCompanionBuilder = AuthorsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> bio,
});

final class $$AuthorsTableReferences
    extends BaseReferences<_$AppDatabase, $AuthorsTable, Author> {
  $$AuthorsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$StoriesTable, List<Story>> _storiesRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.stories,
          aliasName: $_aliasNameGenerator(db.authors.id, db.stories.authorId));

  $$StoriesTableProcessedTableManager get storiesRefs {
    final manager = $$StoriesTableTableManager($_db, $_db.stories)
        .filter((f) => f.authorId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_storiesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$AuthorsTableFilterComposer
    extends Composer<_$AppDatabase, $AuthorsTable> {
  $$AuthorsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bio => $composableBuilder(
      column: $table.bio, builder: (column) => ColumnFilters(column));

  Expression<bool> storiesRefs(
      Expression<bool> Function($$StoriesTableFilterComposer f) f) {
    final $$StoriesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.stories,
        getReferencedColumn: (t) => t.authorId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StoriesTableFilterComposer(
              $db: $db,
              $table: $db.stories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$AuthorsTableOrderingComposer
    extends Composer<_$AppDatabase, $AuthorsTable> {
  $$AuthorsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bio => $composableBuilder(
      column: $table.bio, builder: (column) => ColumnOrderings(column));
}

class $$AuthorsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AuthorsTable> {
  $$AuthorsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get bio =>
      $composableBuilder(column: $table.bio, builder: (column) => column);

  Expression<T> storiesRefs<T extends Object>(
      Expression<T> Function($$StoriesTableAnnotationComposer a) f) {
    final $$StoriesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.stories,
        getReferencedColumn: (t) => t.authorId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StoriesTableAnnotationComposer(
              $db: $db,
              $table: $db.stories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$AuthorsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AuthorsTable,
    Author,
    $$AuthorsTableFilterComposer,
    $$AuthorsTableOrderingComposer,
    $$AuthorsTableAnnotationComposer,
    $$AuthorsTableCreateCompanionBuilder,
    $$AuthorsTableUpdateCompanionBuilder,
    (Author, $$AuthorsTableReferences),
    Author,
    PrefetchHooks Function({bool storiesRefs})> {
  $$AuthorsTableTableManager(_$AppDatabase db, $AuthorsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AuthorsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AuthorsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AuthorsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> bio = const Value.absent(),
          }) =>
              AuthorsCompanion(
            id: id,
            name: name,
            bio: bio,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
            Value<String> bio = const Value.absent(),
          }) =>
              AuthorsCompanion.insert(
            id: id,
            name: name,
            bio: bio,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$AuthorsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: ({storiesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (storiesRefs) db.stories],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (storiesRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$AuthorsTableReferences._storiesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$AuthorsTableReferences(db, table, p0).storiesRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.authorId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$AuthorsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AuthorsTable,
    Author,
    $$AuthorsTableFilterComposer,
    $$AuthorsTableOrderingComposer,
    $$AuthorsTableAnnotationComposer,
    $$AuthorsTableCreateCompanionBuilder,
    $$AuthorsTableUpdateCompanionBuilder,
    (Author, $$AuthorsTableReferences),
    Author,
    PrefetchHooks Function({bool storiesRefs})>;
typedef $$CategoriesTableCreateCompanionBuilder = CategoriesCompanion Function({
  Value<int> id,
  required String slug,
  required String name,
  Value<String> description,
});
typedef $$CategoriesTableUpdateCompanionBuilder = CategoriesCompanion Function({
  Value<int> id,
  Value<String> slug,
  Value<String> name,
  Value<String> description,
});

final class $$CategoriesTableReferences
    extends BaseReferences<_$AppDatabase, $CategoriesTable, Category> {
  $$CategoriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$StoriesTable, List<Story>> _storiesRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.stories,
          aliasName:
              $_aliasNameGenerator(db.categories.id, db.stories.categoryId));

  $$StoriesTableProcessedTableManager get storiesRefs {
    final manager = $$StoriesTableTableManager($_db, $_db.stories)
        .filter((f) => f.categoryId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_storiesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$CategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get slug => $composableBuilder(
      column: $table.slug, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnFilters(column));

  Expression<bool> storiesRefs(
      Expression<bool> Function($$StoriesTableFilterComposer f) f) {
    final $$StoriesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.stories,
        getReferencedColumn: (t) => t.categoryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StoriesTableFilterComposer(
              $db: $db,
              $table: $db.stories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$CategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get slug => $composableBuilder(
      column: $table.slug, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnOrderings(column));
}

class $$CategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get slug =>
      $composableBuilder(column: $table.slug, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => column);

  Expression<T> storiesRefs<T extends Object>(
      Expression<T> Function($$StoriesTableAnnotationComposer a) f) {
    final $$StoriesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.stories,
        getReferencedColumn: (t) => t.categoryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StoriesTableAnnotationComposer(
              $db: $db,
              $table: $db.stories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$CategoriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CategoriesTable,
    Category,
    $$CategoriesTableFilterComposer,
    $$CategoriesTableOrderingComposer,
    $$CategoriesTableAnnotationComposer,
    $$CategoriesTableCreateCompanionBuilder,
    $$CategoriesTableUpdateCompanionBuilder,
    (Category, $$CategoriesTableReferences),
    Category,
    PrefetchHooks Function({bool storiesRefs})> {
  $$CategoriesTableTableManager(_$AppDatabase db, $CategoriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> slug = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> description = const Value.absent(),
          }) =>
              CategoriesCompanion(
            id: id,
            slug: slug,
            name: name,
            description: description,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String slug,
            required String name,
            Value<String> description = const Value.absent(),
          }) =>
              CategoriesCompanion.insert(
            id: id,
            slug: slug,
            name: name,
            description: description,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$CategoriesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({storiesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (storiesRefs) db.stories],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (storiesRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$CategoriesTableReferences._storiesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$CategoriesTableReferences(db, table, p0)
                                .storiesRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.categoryId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$CategoriesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CategoriesTable,
    Category,
    $$CategoriesTableFilterComposer,
    $$CategoriesTableOrderingComposer,
    $$CategoriesTableAnnotationComposer,
    $$CategoriesTableCreateCompanionBuilder,
    $$CategoriesTableUpdateCompanionBuilder,
    (Category, $$CategoriesTableReferences),
    Category,
    PrefetchHooks Function({bool storiesRefs})>;
typedef $$LanguagesTableCreateCompanionBuilder = LanguagesCompanion Function({
  Value<int> id,
  required String code,
  required String name,
  required String nativeName,
  Value<bool> isDefault,
});
typedef $$LanguagesTableUpdateCompanionBuilder = LanguagesCompanion Function({
  Value<int> id,
  Value<String> code,
  Value<String> name,
  Value<String> nativeName,
  Value<bool> isDefault,
});

final class $$LanguagesTableReferences
    extends BaseReferences<_$AppDatabase, $LanguagesTable, Language> {
  $$LanguagesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$StoriesTable, List<Story>> _storiesRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.stories,
          aliasName:
              $_aliasNameGenerator(db.languages.id, db.stories.languageId));

  $$StoriesTableProcessedTableManager get storiesRefs {
    final manager = $$StoriesTableTableManager($_db, $_db.stories)
        .filter((f) => f.languageId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_storiesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$LanguagesTableFilterComposer
    extends Composer<_$AppDatabase, $LanguagesTable> {
  $$LanguagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get code => $composableBuilder(
      column: $table.code, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nativeName => $composableBuilder(
      column: $table.nativeName, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDefault => $composableBuilder(
      column: $table.isDefault, builder: (column) => ColumnFilters(column));

  Expression<bool> storiesRefs(
      Expression<bool> Function($$StoriesTableFilterComposer f) f) {
    final $$StoriesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.stories,
        getReferencedColumn: (t) => t.languageId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StoriesTableFilterComposer(
              $db: $db,
              $table: $db.stories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$LanguagesTableOrderingComposer
    extends Composer<_$AppDatabase, $LanguagesTable> {
  $$LanguagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get code => $composableBuilder(
      column: $table.code, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nativeName => $composableBuilder(
      column: $table.nativeName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDefault => $composableBuilder(
      column: $table.isDefault, builder: (column) => ColumnOrderings(column));
}

class $$LanguagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LanguagesTable> {
  $$LanguagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get nativeName => $composableBuilder(
      column: $table.nativeName, builder: (column) => column);

  GeneratedColumn<bool> get isDefault =>
      $composableBuilder(column: $table.isDefault, builder: (column) => column);

  Expression<T> storiesRefs<T extends Object>(
      Expression<T> Function($$StoriesTableAnnotationComposer a) f) {
    final $$StoriesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.stories,
        getReferencedColumn: (t) => t.languageId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StoriesTableAnnotationComposer(
              $db: $db,
              $table: $db.stories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$LanguagesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LanguagesTable,
    Language,
    $$LanguagesTableFilterComposer,
    $$LanguagesTableOrderingComposer,
    $$LanguagesTableAnnotationComposer,
    $$LanguagesTableCreateCompanionBuilder,
    $$LanguagesTableUpdateCompanionBuilder,
    (Language, $$LanguagesTableReferences),
    Language,
    PrefetchHooks Function({bool storiesRefs})> {
  $$LanguagesTableTableManager(_$AppDatabase db, $LanguagesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LanguagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LanguagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LanguagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> code = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> nativeName = const Value.absent(),
            Value<bool> isDefault = const Value.absent(),
          }) =>
              LanguagesCompanion(
            id: id,
            code: code,
            name: name,
            nativeName: nativeName,
            isDefault: isDefault,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String code,
            required String name,
            required String nativeName,
            Value<bool> isDefault = const Value.absent(),
          }) =>
              LanguagesCompanion.insert(
            id: id,
            code: code,
            name: name,
            nativeName: nativeName,
            isDefault: isDefault,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$LanguagesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({storiesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (storiesRefs) db.stories],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (storiesRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$LanguagesTableReferences._storiesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$LanguagesTableReferences(db, table, p0)
                                .storiesRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.languageId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$LanguagesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LanguagesTable,
    Language,
    $$LanguagesTableFilterComposer,
    $$LanguagesTableOrderingComposer,
    $$LanguagesTableAnnotationComposer,
    $$LanguagesTableCreateCompanionBuilder,
    $$LanguagesTableUpdateCompanionBuilder,
    (Language, $$LanguagesTableReferences),
    Language,
    PrefetchHooks Function({bool storiesRefs})>;
typedef $$StoriesTableCreateCompanionBuilder = StoriesCompanion Function({
  Value<int> id,
  required String slug,
  required String title,
  required String description,
  required int authorId,
  required int categoryId,
  required int languageId,
  Value<String?> coverAsset,
  Value<int> minAge,
  Value<int> maxAge,
  Value<int> readingMinutes,
  Value<String> difficulty,
  Value<bool> isFeatured,
  Value<int> popularity,
  Value<double> averageRating,
  Value<DateTime> createdAt,
});
typedef $$StoriesTableUpdateCompanionBuilder = StoriesCompanion Function({
  Value<int> id,
  Value<String> slug,
  Value<String> title,
  Value<String> description,
  Value<int> authorId,
  Value<int> categoryId,
  Value<int> languageId,
  Value<String?> coverAsset,
  Value<int> minAge,
  Value<int> maxAge,
  Value<int> readingMinutes,
  Value<String> difficulty,
  Value<bool> isFeatured,
  Value<int> popularity,
  Value<double> averageRating,
  Value<DateTime> createdAt,
});

final class $$StoriesTableReferences
    extends BaseReferences<_$AppDatabase, $StoriesTable, Story> {
  $$StoriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AuthorsTable _authorIdTable(_$AppDatabase db) => db.authors
      .createAlias($_aliasNameGenerator(db.stories.authorId, db.authors.id));

  $$AuthorsTableProcessedTableManager get authorId {
    final manager = $$AuthorsTableTableManager($_db, $_db.authors)
        .filter((f) => f.id($_item.authorId));
    final item = $_typedResult.readTableOrNull(_authorIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $CategoriesTable _categoryIdTable(_$AppDatabase db) =>
      db.categories.createAlias(
          $_aliasNameGenerator(db.stories.categoryId, db.categories.id));

  $$CategoriesTableProcessedTableManager get categoryId {
    final manager = $$CategoriesTableTableManager($_db, $_db.categories)
        .filter((f) => f.id($_item.categoryId));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $LanguagesTable _languageIdTable(_$AppDatabase db) =>
      db.languages.createAlias(
          $_aliasNameGenerator(db.stories.languageId, db.languages.id));

  $$LanguagesTableProcessedTableManager get languageId {
    final manager = $$LanguagesTableTableManager($_db, $_db.languages)
        .filter((f) => f.id($_item.languageId));
    final item = $_typedResult.readTableOrNull(_languageIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$StoryPagesTable, List<StoryPage>>
      _storyPagesRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.storyPages,
              aliasName:
                  $_aliasNameGenerator(db.stories.id, db.storyPages.storyId));

  $$StoryPagesTableProcessedTableManager get storyPagesRefs {
    final manager = $$StoryPagesTableTableManager($_db, $_db.storyPages)
        .filter((f) => f.storyId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_storyPagesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$StoryKeywordsTable, List<StoryKeyword>>
      _storyKeywordsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.storyKeywords,
              aliasName: $_aliasNameGenerator(
                  db.stories.id, db.storyKeywords.storyId));

  $$StoryKeywordsTableProcessedTableManager get storyKeywordsRefs {
    final manager = $$StoryKeywordsTableTableManager($_db, $_db.storyKeywords)
        .filter((f) => f.storyId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_storyKeywordsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$StoryVocabularyTable, List<StoryVocabularyData>>
      _storyVocabularyRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.storyVocabulary,
              aliasName: $_aliasNameGenerator(
                  db.stories.id, db.storyVocabulary.storyId));

  $$StoryVocabularyTableProcessedTableManager get storyVocabularyRefs {
    final manager =
        $$StoryVocabularyTableTableManager($_db, $_db.storyVocabulary)
            .filter((f) => f.storyId.id($_item.id));

    final cache =
        $_typedResult.readTableOrNull(_storyVocabularyRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$QuizzesTable, List<Quizze>> _quizzesRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.quizzes,
          aliasName: $_aliasNameGenerator(db.stories.id, db.quizzes.storyId));

  $$QuizzesTableProcessedTableManager get quizzesRefs {
    final manager = $$QuizzesTableTableManager($_db, $_db.quizzes)
        .filter((f) => f.storyId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_quizzesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$StoryProgressTable, List<StoryProgressData>>
      _storyProgressRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.storyProgress,
              aliasName: $_aliasNameGenerator(
                  db.stories.id, db.storyProgress.storyId));

  $$StoryProgressTableProcessedTableManager get storyProgressRefs {
    final manager = $$StoryProgressTableTableManager($_db, $_db.storyProgress)
        .filter((f) => f.storyId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_storyProgressRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$BookmarksTable, List<Bookmark>>
      _bookmarksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
          db.bookmarks,
          aliasName: $_aliasNameGenerator(db.stories.id, db.bookmarks.storyId));

  $$BookmarksTableProcessedTableManager get bookmarksRefs {
    final manager = $$BookmarksTableTableManager($_db, $_db.bookmarks)
        .filter((f) => f.storyId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_bookmarksRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$CollectionStoriesTable, List<CollectionStory>>
      _collectionStoriesRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.collectionStories,
              aliasName: $_aliasNameGenerator(
                  db.stories.id, db.collectionStories.storyId));

  $$CollectionStoriesTableProcessedTableManager get collectionStoriesRefs {
    final manager =
        $$CollectionStoriesTableTableManager($_db, $_db.collectionStories)
            .filter((f) => f.storyId.id($_item.id));

    final cache =
        $_typedResult.readTableOrNull(_collectionStoriesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$QuizAttemptsTable, List<QuizAttempt>>
      _quizAttemptsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.quizAttempts,
              aliasName:
                  $_aliasNameGenerator(db.stories.id, db.quizAttempts.storyId));

  $$QuizAttemptsTableProcessedTableManager get quizAttemptsRefs {
    final manager = $$QuizAttemptsTableTableManager($_db, $_db.quizAttempts)
        .filter((f) => f.storyId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_quizAttemptsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$StoriesTableFilterComposer
    extends Composer<_$AppDatabase, $StoriesTable> {
  $$StoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get slug => $composableBuilder(
      column: $table.slug, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get coverAsset => $composableBuilder(
      column: $table.coverAsset, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get minAge => $composableBuilder(
      column: $table.minAge, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get maxAge => $composableBuilder(
      column: $table.maxAge, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get readingMinutes => $composableBuilder(
      column: $table.readingMinutes,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get difficulty => $composableBuilder(
      column: $table.difficulty, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isFeatured => $composableBuilder(
      column: $table.isFeatured, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get popularity => $composableBuilder(
      column: $table.popularity, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get averageRating => $composableBuilder(
      column: $table.averageRating, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  $$AuthorsTableFilterComposer get authorId {
    final $$AuthorsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.authorId,
        referencedTable: $db.authors,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AuthorsTableFilterComposer(
              $db: $db,
              $table: $db.authors,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$CategoriesTableFilterComposer get categoryId {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryId,
        referencedTable: $db.categories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableFilterComposer(
              $db: $db,
              $table: $db.categories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$LanguagesTableFilterComposer get languageId {
    final $$LanguagesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.languageId,
        referencedTable: $db.languages,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$LanguagesTableFilterComposer(
              $db: $db,
              $table: $db.languages,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> storyPagesRefs(
      Expression<bool> Function($$StoryPagesTableFilterComposer f) f) {
    final $$StoryPagesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.storyPages,
        getReferencedColumn: (t) => t.storyId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StoryPagesTableFilterComposer(
              $db: $db,
              $table: $db.storyPages,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> storyKeywordsRefs(
      Expression<bool> Function($$StoryKeywordsTableFilterComposer f) f) {
    final $$StoryKeywordsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.storyKeywords,
        getReferencedColumn: (t) => t.storyId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StoryKeywordsTableFilterComposer(
              $db: $db,
              $table: $db.storyKeywords,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> storyVocabularyRefs(
      Expression<bool> Function($$StoryVocabularyTableFilterComposer f) f) {
    final $$StoryVocabularyTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.storyVocabulary,
        getReferencedColumn: (t) => t.storyId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StoryVocabularyTableFilterComposer(
              $db: $db,
              $table: $db.storyVocabulary,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> quizzesRefs(
      Expression<bool> Function($$QuizzesTableFilterComposer f) f) {
    final $$QuizzesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.quizzes,
        getReferencedColumn: (t) => t.storyId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$QuizzesTableFilterComposer(
              $db: $db,
              $table: $db.quizzes,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> storyProgressRefs(
      Expression<bool> Function($$StoryProgressTableFilterComposer f) f) {
    final $$StoryProgressTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.storyProgress,
        getReferencedColumn: (t) => t.storyId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StoryProgressTableFilterComposer(
              $db: $db,
              $table: $db.storyProgress,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> bookmarksRefs(
      Expression<bool> Function($$BookmarksTableFilterComposer f) f) {
    final $$BookmarksTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.bookmarks,
        getReferencedColumn: (t) => t.storyId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BookmarksTableFilterComposer(
              $db: $db,
              $table: $db.bookmarks,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> collectionStoriesRefs(
      Expression<bool> Function($$CollectionStoriesTableFilterComposer f) f) {
    final $$CollectionStoriesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.collectionStories,
        getReferencedColumn: (t) => t.storyId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CollectionStoriesTableFilterComposer(
              $db: $db,
              $table: $db.collectionStories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> quizAttemptsRefs(
      Expression<bool> Function($$QuizAttemptsTableFilterComposer f) f) {
    final $$QuizAttemptsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.quizAttempts,
        getReferencedColumn: (t) => t.storyId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$QuizAttemptsTableFilterComposer(
              $db: $db,
              $table: $db.quizAttempts,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$StoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $StoriesTable> {
  $$StoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get slug => $composableBuilder(
      column: $table.slug, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get coverAsset => $composableBuilder(
      column: $table.coverAsset, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get minAge => $composableBuilder(
      column: $table.minAge, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get maxAge => $composableBuilder(
      column: $table.maxAge, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get readingMinutes => $composableBuilder(
      column: $table.readingMinutes,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get difficulty => $composableBuilder(
      column: $table.difficulty, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isFeatured => $composableBuilder(
      column: $table.isFeatured, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get popularity => $composableBuilder(
      column: $table.popularity, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get averageRating => $composableBuilder(
      column: $table.averageRating,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  $$AuthorsTableOrderingComposer get authorId {
    final $$AuthorsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.authorId,
        referencedTable: $db.authors,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AuthorsTableOrderingComposer(
              $db: $db,
              $table: $db.authors,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$CategoriesTableOrderingComposer get categoryId {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryId,
        referencedTable: $db.categories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableOrderingComposer(
              $db: $db,
              $table: $db.categories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$LanguagesTableOrderingComposer get languageId {
    final $$LanguagesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.languageId,
        referencedTable: $db.languages,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$LanguagesTableOrderingComposer(
              $db: $db,
              $table: $db.languages,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$StoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $StoriesTable> {
  $$StoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get slug =>
      $composableBuilder(column: $table.slug, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => column);

  GeneratedColumn<String> get coverAsset => $composableBuilder(
      column: $table.coverAsset, builder: (column) => column);

  GeneratedColumn<int> get minAge =>
      $composableBuilder(column: $table.minAge, builder: (column) => column);

  GeneratedColumn<int> get maxAge =>
      $composableBuilder(column: $table.maxAge, builder: (column) => column);

  GeneratedColumn<int> get readingMinutes => $composableBuilder(
      column: $table.readingMinutes, builder: (column) => column);

  GeneratedColumn<String> get difficulty => $composableBuilder(
      column: $table.difficulty, builder: (column) => column);

  GeneratedColumn<bool> get isFeatured => $composableBuilder(
      column: $table.isFeatured, builder: (column) => column);

  GeneratedColumn<int> get popularity => $composableBuilder(
      column: $table.popularity, builder: (column) => column);

  GeneratedColumn<double> get averageRating => $composableBuilder(
      column: $table.averageRating, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$AuthorsTableAnnotationComposer get authorId {
    final $$AuthorsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.authorId,
        referencedTable: $db.authors,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AuthorsTableAnnotationComposer(
              $db: $db,
              $table: $db.authors,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$CategoriesTableAnnotationComposer get categoryId {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryId,
        referencedTable: $db.categories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableAnnotationComposer(
              $db: $db,
              $table: $db.categories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$LanguagesTableAnnotationComposer get languageId {
    final $$LanguagesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.languageId,
        referencedTable: $db.languages,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$LanguagesTableAnnotationComposer(
              $db: $db,
              $table: $db.languages,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> storyPagesRefs<T extends Object>(
      Expression<T> Function($$StoryPagesTableAnnotationComposer a) f) {
    final $$StoryPagesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.storyPages,
        getReferencedColumn: (t) => t.storyId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StoryPagesTableAnnotationComposer(
              $db: $db,
              $table: $db.storyPages,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> storyKeywordsRefs<T extends Object>(
      Expression<T> Function($$StoryKeywordsTableAnnotationComposer a) f) {
    final $$StoryKeywordsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.storyKeywords,
        getReferencedColumn: (t) => t.storyId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StoryKeywordsTableAnnotationComposer(
              $db: $db,
              $table: $db.storyKeywords,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> storyVocabularyRefs<T extends Object>(
      Expression<T> Function($$StoryVocabularyTableAnnotationComposer a) f) {
    final $$StoryVocabularyTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.storyVocabulary,
        getReferencedColumn: (t) => t.storyId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StoryVocabularyTableAnnotationComposer(
              $db: $db,
              $table: $db.storyVocabulary,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> quizzesRefs<T extends Object>(
      Expression<T> Function($$QuizzesTableAnnotationComposer a) f) {
    final $$QuizzesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.quizzes,
        getReferencedColumn: (t) => t.storyId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$QuizzesTableAnnotationComposer(
              $db: $db,
              $table: $db.quizzes,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> storyProgressRefs<T extends Object>(
      Expression<T> Function($$StoryProgressTableAnnotationComposer a) f) {
    final $$StoryProgressTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.storyProgress,
        getReferencedColumn: (t) => t.storyId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StoryProgressTableAnnotationComposer(
              $db: $db,
              $table: $db.storyProgress,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> bookmarksRefs<T extends Object>(
      Expression<T> Function($$BookmarksTableAnnotationComposer a) f) {
    final $$BookmarksTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.bookmarks,
        getReferencedColumn: (t) => t.storyId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BookmarksTableAnnotationComposer(
              $db: $db,
              $table: $db.bookmarks,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> collectionStoriesRefs<T extends Object>(
      Expression<T> Function($$CollectionStoriesTableAnnotationComposer a) f) {
    final $$CollectionStoriesTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.collectionStories,
            getReferencedColumn: (t) => t.storyId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$CollectionStoriesTableAnnotationComposer(
                  $db: $db,
                  $table: $db.collectionStories,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }

  Expression<T> quizAttemptsRefs<T extends Object>(
      Expression<T> Function($$QuizAttemptsTableAnnotationComposer a) f) {
    final $$QuizAttemptsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.quizAttempts,
        getReferencedColumn: (t) => t.storyId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$QuizAttemptsTableAnnotationComposer(
              $db: $db,
              $table: $db.quizAttempts,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$StoriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $StoriesTable,
    Story,
    $$StoriesTableFilterComposer,
    $$StoriesTableOrderingComposer,
    $$StoriesTableAnnotationComposer,
    $$StoriesTableCreateCompanionBuilder,
    $$StoriesTableUpdateCompanionBuilder,
    (Story, $$StoriesTableReferences),
    Story,
    PrefetchHooks Function(
        {bool authorId,
        bool categoryId,
        bool languageId,
        bool storyPagesRefs,
        bool storyKeywordsRefs,
        bool storyVocabularyRefs,
        bool quizzesRefs,
        bool storyProgressRefs,
        bool bookmarksRefs,
        bool collectionStoriesRefs,
        bool quizAttemptsRefs})> {
  $$StoriesTableTableManager(_$AppDatabase db, $StoriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> slug = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> description = const Value.absent(),
            Value<int> authorId = const Value.absent(),
            Value<int> categoryId = const Value.absent(),
            Value<int> languageId = const Value.absent(),
            Value<String?> coverAsset = const Value.absent(),
            Value<int> minAge = const Value.absent(),
            Value<int> maxAge = const Value.absent(),
            Value<int> readingMinutes = const Value.absent(),
            Value<String> difficulty = const Value.absent(),
            Value<bool> isFeatured = const Value.absent(),
            Value<int> popularity = const Value.absent(),
            Value<double> averageRating = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              StoriesCompanion(
            id: id,
            slug: slug,
            title: title,
            description: description,
            authorId: authorId,
            categoryId: categoryId,
            languageId: languageId,
            coverAsset: coverAsset,
            minAge: minAge,
            maxAge: maxAge,
            readingMinutes: readingMinutes,
            difficulty: difficulty,
            isFeatured: isFeatured,
            popularity: popularity,
            averageRating: averageRating,
            createdAt: createdAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String slug,
            required String title,
            required String description,
            required int authorId,
            required int categoryId,
            required int languageId,
            Value<String?> coverAsset = const Value.absent(),
            Value<int> minAge = const Value.absent(),
            Value<int> maxAge = const Value.absent(),
            Value<int> readingMinutes = const Value.absent(),
            Value<String> difficulty = const Value.absent(),
            Value<bool> isFeatured = const Value.absent(),
            Value<int> popularity = const Value.absent(),
            Value<double> averageRating = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              StoriesCompanion.insert(
            id: id,
            slug: slug,
            title: title,
            description: description,
            authorId: authorId,
            categoryId: categoryId,
            languageId: languageId,
            coverAsset: coverAsset,
            minAge: minAge,
            maxAge: maxAge,
            readingMinutes: readingMinutes,
            difficulty: difficulty,
            isFeatured: isFeatured,
            popularity: popularity,
            averageRating: averageRating,
            createdAt: createdAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$StoriesTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: (
              {authorId = false,
              categoryId = false,
              languageId = false,
              storyPagesRefs = false,
              storyKeywordsRefs = false,
              storyVocabularyRefs = false,
              quizzesRefs = false,
              storyProgressRefs = false,
              bookmarksRefs = false,
              collectionStoriesRefs = false,
              quizAttemptsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (storyPagesRefs) db.storyPages,
                if (storyKeywordsRefs) db.storyKeywords,
                if (storyVocabularyRefs) db.storyVocabulary,
                if (quizzesRefs) db.quizzes,
                if (storyProgressRefs) db.storyProgress,
                if (bookmarksRefs) db.bookmarks,
                if (collectionStoriesRefs) db.collectionStories,
                if (quizAttemptsRefs) db.quizAttempts
              ],
              addJoins: <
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
                      dynamic>>(state) {
                if (authorId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.authorId,
                    referencedTable:
                        $$StoriesTableReferences._authorIdTable(db),
                    referencedColumn:
                        $$StoriesTableReferences._authorIdTable(db).id,
                  ) as T;
                }
                if (categoryId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.categoryId,
                    referencedTable:
                        $$StoriesTableReferences._categoryIdTable(db),
                    referencedColumn:
                        $$StoriesTableReferences._categoryIdTable(db).id,
                  ) as T;
                }
                if (languageId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.languageId,
                    referencedTable:
                        $$StoriesTableReferences._languageIdTable(db),
                    referencedColumn:
                        $$StoriesTableReferences._languageIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (storyPagesRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$StoriesTableReferences._storyPagesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$StoriesTableReferences(db, table, p0)
                                .storyPagesRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.storyId == item.id),
                        typedResults: items),
                  if (storyKeywordsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$StoriesTableReferences
                            ._storyKeywordsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$StoriesTableReferences(db, table, p0)
                                .storyKeywordsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.storyId == item.id),
                        typedResults: items),
                  if (storyVocabularyRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$StoriesTableReferences
                            ._storyVocabularyRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$StoriesTableReferences(db, table, p0)
                                .storyVocabularyRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.storyId == item.id),
                        typedResults: items),
                  if (quizzesRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$StoriesTableReferences._quizzesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$StoriesTableReferences(db, table, p0).quizzesRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.storyId == item.id),
                        typedResults: items),
                  if (storyProgressRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$StoriesTableReferences
                            ._storyProgressRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$StoriesTableReferences(db, table, p0)
                                .storyProgressRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.storyId == item.id),
                        typedResults: items),
                  if (bookmarksRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$StoriesTableReferences._bookmarksRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$StoriesTableReferences(db, table, p0)
                                .bookmarksRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.storyId == item.id),
                        typedResults: items),
                  if (collectionStoriesRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$StoriesTableReferences
                            ._collectionStoriesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$StoriesTableReferences(db, table, p0)
                                .collectionStoriesRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.storyId == item.id),
                        typedResults: items),
                  if (quizAttemptsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$StoriesTableReferences._quizAttemptsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$StoriesTableReferences(db, table, p0)
                                .quizAttemptsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.storyId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$StoriesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $StoriesTable,
    Story,
    $$StoriesTableFilterComposer,
    $$StoriesTableOrderingComposer,
    $$StoriesTableAnnotationComposer,
    $$StoriesTableCreateCompanionBuilder,
    $$StoriesTableUpdateCompanionBuilder,
    (Story, $$StoriesTableReferences),
    Story,
    PrefetchHooks Function(
        {bool authorId,
        bool categoryId,
        bool languageId,
        bool storyPagesRefs,
        bool storyKeywordsRefs,
        bool storyVocabularyRefs,
        bool quizzesRefs,
        bool storyProgressRefs,
        bool bookmarksRefs,
        bool collectionStoriesRefs,
        bool quizAttemptsRefs})>;
typedef $$StoryPagesTableCreateCompanionBuilder = StoryPagesCompanion Function({
  Value<int> id,
  required int storyId,
  required int pageNumber,
  Value<String> title,
  required String content,
  Value<String?> illustrationAsset,
  Value<String?> narrationAsset,
});
typedef $$StoryPagesTableUpdateCompanionBuilder = StoryPagesCompanion Function({
  Value<int> id,
  Value<int> storyId,
  Value<int> pageNumber,
  Value<String> title,
  Value<String> content,
  Value<String?> illustrationAsset,
  Value<String?> narrationAsset,
});

final class $$StoryPagesTableReferences
    extends BaseReferences<_$AppDatabase, $StoryPagesTable, StoryPage> {
  $$StoryPagesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $StoriesTable _storyIdTable(_$AppDatabase db) => db.stories
      .createAlias($_aliasNameGenerator(db.storyPages.storyId, db.stories.id));

  $$StoriesTableProcessedTableManager get storyId {
    final manager = $$StoriesTableTableManager($_db, $_db.stories)
        .filter((f) => f.id($_item.storyId));
    final item = $_typedResult.readTableOrNull(_storyIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$StoryPagesTableFilterComposer
    extends Composer<_$AppDatabase, $StoryPagesTable> {
  $$StoryPagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get pageNumber => $composableBuilder(
      column: $table.pageNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get illustrationAsset => $composableBuilder(
      column: $table.illustrationAsset,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get narrationAsset => $composableBuilder(
      column: $table.narrationAsset,
      builder: (column) => ColumnFilters(column));

  $$StoriesTableFilterComposer get storyId {
    final $$StoriesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.storyId,
        referencedTable: $db.stories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StoriesTableFilterComposer(
              $db: $db,
              $table: $db.stories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$StoryPagesTableOrderingComposer
    extends Composer<_$AppDatabase, $StoryPagesTable> {
  $$StoryPagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get pageNumber => $composableBuilder(
      column: $table.pageNumber, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get illustrationAsset => $composableBuilder(
      column: $table.illustrationAsset,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get narrationAsset => $composableBuilder(
      column: $table.narrationAsset,
      builder: (column) => ColumnOrderings(column));

  $$StoriesTableOrderingComposer get storyId {
    final $$StoriesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.storyId,
        referencedTable: $db.stories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StoriesTableOrderingComposer(
              $db: $db,
              $table: $db.stories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$StoryPagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $StoryPagesTable> {
  $$StoryPagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get pageNumber => $composableBuilder(
      column: $table.pageNumber, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get illustrationAsset => $composableBuilder(
      column: $table.illustrationAsset, builder: (column) => column);

  GeneratedColumn<String> get narrationAsset => $composableBuilder(
      column: $table.narrationAsset, builder: (column) => column);

  $$StoriesTableAnnotationComposer get storyId {
    final $$StoriesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.storyId,
        referencedTable: $db.stories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StoriesTableAnnotationComposer(
              $db: $db,
              $table: $db.stories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$StoryPagesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $StoryPagesTable,
    StoryPage,
    $$StoryPagesTableFilterComposer,
    $$StoryPagesTableOrderingComposer,
    $$StoryPagesTableAnnotationComposer,
    $$StoryPagesTableCreateCompanionBuilder,
    $$StoryPagesTableUpdateCompanionBuilder,
    (StoryPage, $$StoryPagesTableReferences),
    StoryPage,
    PrefetchHooks Function({bool storyId})> {
  $$StoryPagesTableTableManager(_$AppDatabase db, $StoryPagesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StoryPagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StoryPagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StoryPagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> storyId = const Value.absent(),
            Value<int> pageNumber = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> content = const Value.absent(),
            Value<String?> illustrationAsset = const Value.absent(),
            Value<String?> narrationAsset = const Value.absent(),
          }) =>
              StoryPagesCompanion(
            id: id,
            storyId: storyId,
            pageNumber: pageNumber,
            title: title,
            content: content,
            illustrationAsset: illustrationAsset,
            narrationAsset: narrationAsset,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int storyId,
            required int pageNumber,
            Value<String> title = const Value.absent(),
            required String content,
            Value<String?> illustrationAsset = const Value.absent(),
            Value<String?> narrationAsset = const Value.absent(),
          }) =>
              StoryPagesCompanion.insert(
            id: id,
            storyId: storyId,
            pageNumber: pageNumber,
            title: title,
            content: content,
            illustrationAsset: illustrationAsset,
            narrationAsset: narrationAsset,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$StoryPagesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({storyId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                      dynamic>>(state) {
                if (storyId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.storyId,
                    referencedTable:
                        $$StoryPagesTableReferences._storyIdTable(db),
                    referencedColumn:
                        $$StoryPagesTableReferences._storyIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$StoryPagesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $StoryPagesTable,
    StoryPage,
    $$StoryPagesTableFilterComposer,
    $$StoryPagesTableOrderingComposer,
    $$StoryPagesTableAnnotationComposer,
    $$StoryPagesTableCreateCompanionBuilder,
    $$StoryPagesTableUpdateCompanionBuilder,
    (StoryPage, $$StoryPagesTableReferences),
    StoryPage,
    PrefetchHooks Function({bool storyId})>;
typedef $$StoryKeywordsTableCreateCompanionBuilder = StoryKeywordsCompanion
    Function({
  Value<int> id,
  required int storyId,
  required String keyword,
});
typedef $$StoryKeywordsTableUpdateCompanionBuilder = StoryKeywordsCompanion
    Function({
  Value<int> id,
  Value<int> storyId,
  Value<String> keyword,
});

final class $$StoryKeywordsTableReferences
    extends BaseReferences<_$AppDatabase, $StoryKeywordsTable, StoryKeyword> {
  $$StoryKeywordsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $StoriesTable _storyIdTable(_$AppDatabase db) =>
      db.stories.createAlias(
          $_aliasNameGenerator(db.storyKeywords.storyId, db.stories.id));

  $$StoriesTableProcessedTableManager get storyId {
    final manager = $$StoriesTableTableManager($_db, $_db.stories)
        .filter((f) => f.id($_item.storyId));
    final item = $_typedResult.readTableOrNull(_storyIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$StoryKeywordsTableFilterComposer
    extends Composer<_$AppDatabase, $StoryKeywordsTable> {
  $$StoryKeywordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get keyword => $composableBuilder(
      column: $table.keyword, builder: (column) => ColumnFilters(column));

  $$StoriesTableFilterComposer get storyId {
    final $$StoriesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.storyId,
        referencedTable: $db.stories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StoriesTableFilterComposer(
              $db: $db,
              $table: $db.stories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$StoryKeywordsTableOrderingComposer
    extends Composer<_$AppDatabase, $StoryKeywordsTable> {
  $$StoryKeywordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get keyword => $composableBuilder(
      column: $table.keyword, builder: (column) => ColumnOrderings(column));

  $$StoriesTableOrderingComposer get storyId {
    final $$StoriesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.storyId,
        referencedTable: $db.stories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StoriesTableOrderingComposer(
              $db: $db,
              $table: $db.stories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$StoryKeywordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StoryKeywordsTable> {
  $$StoryKeywordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get keyword =>
      $composableBuilder(column: $table.keyword, builder: (column) => column);

  $$StoriesTableAnnotationComposer get storyId {
    final $$StoriesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.storyId,
        referencedTable: $db.stories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StoriesTableAnnotationComposer(
              $db: $db,
              $table: $db.stories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$StoryKeywordsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $StoryKeywordsTable,
    StoryKeyword,
    $$StoryKeywordsTableFilterComposer,
    $$StoryKeywordsTableOrderingComposer,
    $$StoryKeywordsTableAnnotationComposer,
    $$StoryKeywordsTableCreateCompanionBuilder,
    $$StoryKeywordsTableUpdateCompanionBuilder,
    (StoryKeyword, $$StoryKeywordsTableReferences),
    StoryKeyword,
    PrefetchHooks Function({bool storyId})> {
  $$StoryKeywordsTableTableManager(_$AppDatabase db, $StoryKeywordsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StoryKeywordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StoryKeywordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StoryKeywordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> storyId = const Value.absent(),
            Value<String> keyword = const Value.absent(),
          }) =>
              StoryKeywordsCompanion(
            id: id,
            storyId: storyId,
            keyword: keyword,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int storyId,
            required String keyword,
          }) =>
              StoryKeywordsCompanion.insert(
            id: id,
            storyId: storyId,
            keyword: keyword,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$StoryKeywordsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({storyId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                      dynamic>>(state) {
                if (storyId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.storyId,
                    referencedTable:
                        $$StoryKeywordsTableReferences._storyIdTable(db),
                    referencedColumn:
                        $$StoryKeywordsTableReferences._storyIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$StoryKeywordsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $StoryKeywordsTable,
    StoryKeyword,
    $$StoryKeywordsTableFilterComposer,
    $$StoryKeywordsTableOrderingComposer,
    $$StoryKeywordsTableAnnotationComposer,
    $$StoryKeywordsTableCreateCompanionBuilder,
    $$StoryKeywordsTableUpdateCompanionBuilder,
    (StoryKeyword, $$StoryKeywordsTableReferences),
    StoryKeyword,
    PrefetchHooks Function({bool storyId})>;
typedef $$VocabularyWordsTableCreateCompanionBuilder = VocabularyWordsCompanion
    Function({
  Value<int> id,
  required String word,
  required String translation,
  Value<String> definition,
  Value<String> exampleSentence,
  Value<bool> hasNarration,
});
typedef $$VocabularyWordsTableUpdateCompanionBuilder = VocabularyWordsCompanion
    Function({
  Value<int> id,
  Value<String> word,
  Value<String> translation,
  Value<String> definition,
  Value<String> exampleSentence,
  Value<bool> hasNarration,
});

final class $$VocabularyWordsTableReferences extends BaseReferences<
    _$AppDatabase, $VocabularyWordsTable, VocabularyWord> {
  $$VocabularyWordsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$StoryVocabularyTable, List<StoryVocabularyData>>
      _storyVocabularyRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.storyVocabulary,
              aliasName: $_aliasNameGenerator(
                  db.vocabularyWords.id, db.storyVocabulary.wordId));

  $$StoryVocabularyTableProcessedTableManager get storyVocabularyRefs {
    final manager =
        $$StoryVocabularyTableTableManager($_db, $_db.storyVocabulary)
            .filter((f) => f.wordId.id($_item.id));

    final cache =
        $_typedResult.readTableOrNull(_storyVocabularyRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$VocabularyWordsTableFilterComposer
    extends Composer<_$AppDatabase, $VocabularyWordsTable> {
  $$VocabularyWordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get word => $composableBuilder(
      column: $table.word, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get translation => $composableBuilder(
      column: $table.translation, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get definition => $composableBuilder(
      column: $table.definition, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get exampleSentence => $composableBuilder(
      column: $table.exampleSentence,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get hasNarration => $composableBuilder(
      column: $table.hasNarration, builder: (column) => ColumnFilters(column));

  Expression<bool> storyVocabularyRefs(
      Expression<bool> Function($$StoryVocabularyTableFilterComposer f) f) {
    final $$StoryVocabularyTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.storyVocabulary,
        getReferencedColumn: (t) => t.wordId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StoryVocabularyTableFilterComposer(
              $db: $db,
              $table: $db.storyVocabulary,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$VocabularyWordsTableOrderingComposer
    extends Composer<_$AppDatabase, $VocabularyWordsTable> {
  $$VocabularyWordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get word => $composableBuilder(
      column: $table.word, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get translation => $composableBuilder(
      column: $table.translation, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get definition => $composableBuilder(
      column: $table.definition, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get exampleSentence => $composableBuilder(
      column: $table.exampleSentence,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get hasNarration => $composableBuilder(
      column: $table.hasNarration,
      builder: (column) => ColumnOrderings(column));
}

class $$VocabularyWordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $VocabularyWordsTable> {
  $$VocabularyWordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get word =>
      $composableBuilder(column: $table.word, builder: (column) => column);

  GeneratedColumn<String> get translation => $composableBuilder(
      column: $table.translation, builder: (column) => column);

  GeneratedColumn<String> get definition => $composableBuilder(
      column: $table.definition, builder: (column) => column);

  GeneratedColumn<String> get exampleSentence => $composableBuilder(
      column: $table.exampleSentence, builder: (column) => column);

  GeneratedColumn<bool> get hasNarration => $composableBuilder(
      column: $table.hasNarration, builder: (column) => column);

  Expression<T> storyVocabularyRefs<T extends Object>(
      Expression<T> Function($$StoryVocabularyTableAnnotationComposer a) f) {
    final $$StoryVocabularyTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.storyVocabulary,
        getReferencedColumn: (t) => t.wordId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StoryVocabularyTableAnnotationComposer(
              $db: $db,
              $table: $db.storyVocabulary,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$VocabularyWordsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $VocabularyWordsTable,
    VocabularyWord,
    $$VocabularyWordsTableFilterComposer,
    $$VocabularyWordsTableOrderingComposer,
    $$VocabularyWordsTableAnnotationComposer,
    $$VocabularyWordsTableCreateCompanionBuilder,
    $$VocabularyWordsTableUpdateCompanionBuilder,
    (VocabularyWord, $$VocabularyWordsTableReferences),
    VocabularyWord,
    PrefetchHooks Function({bool storyVocabularyRefs})> {
  $$VocabularyWordsTableTableManager(
      _$AppDatabase db, $VocabularyWordsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VocabularyWordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VocabularyWordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VocabularyWordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> word = const Value.absent(),
            Value<String> translation = const Value.absent(),
            Value<String> definition = const Value.absent(),
            Value<String> exampleSentence = const Value.absent(),
            Value<bool> hasNarration = const Value.absent(),
          }) =>
              VocabularyWordsCompanion(
            id: id,
            word: word,
            translation: translation,
            definition: definition,
            exampleSentence: exampleSentence,
            hasNarration: hasNarration,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String word,
            required String translation,
            Value<String> definition = const Value.absent(),
            Value<String> exampleSentence = const Value.absent(),
            Value<bool> hasNarration = const Value.absent(),
          }) =>
              VocabularyWordsCompanion.insert(
            id: id,
            word: word,
            translation: translation,
            definition: definition,
            exampleSentence: exampleSentence,
            hasNarration: hasNarration,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$VocabularyWordsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({storyVocabularyRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (storyVocabularyRefs) db.storyVocabulary
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (storyVocabularyRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$VocabularyWordsTableReferences
                            ._storyVocabularyRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$VocabularyWordsTableReferences(db, table, p0)
                                .storyVocabularyRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.wordId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$VocabularyWordsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $VocabularyWordsTable,
    VocabularyWord,
    $$VocabularyWordsTableFilterComposer,
    $$VocabularyWordsTableOrderingComposer,
    $$VocabularyWordsTableAnnotationComposer,
    $$VocabularyWordsTableCreateCompanionBuilder,
    $$VocabularyWordsTableUpdateCompanionBuilder,
    (VocabularyWord, $$VocabularyWordsTableReferences),
    VocabularyWord,
    PrefetchHooks Function({bool storyVocabularyRefs})>;
typedef $$StoryVocabularyTableCreateCompanionBuilder = StoryVocabularyCompanion
    Function({
  Value<int> id,
  required int storyId,
  required int wordId,
  Value<int?> pageNumber,
});
typedef $$StoryVocabularyTableUpdateCompanionBuilder = StoryVocabularyCompanion
    Function({
  Value<int> id,
  Value<int> storyId,
  Value<int> wordId,
  Value<int?> pageNumber,
});

final class $$StoryVocabularyTableReferences extends BaseReferences<
    _$AppDatabase, $StoryVocabularyTable, StoryVocabularyData> {
  $$StoryVocabularyTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $StoriesTable _storyIdTable(_$AppDatabase db) =>
      db.stories.createAlias(
          $_aliasNameGenerator(db.storyVocabulary.storyId, db.stories.id));

  $$StoriesTableProcessedTableManager get storyId {
    final manager = $$StoriesTableTableManager($_db, $_db.stories)
        .filter((f) => f.id($_item.storyId));
    final item = $_typedResult.readTableOrNull(_storyIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $VocabularyWordsTable _wordIdTable(_$AppDatabase db) =>
      db.vocabularyWords.createAlias($_aliasNameGenerator(
          db.storyVocabulary.wordId, db.vocabularyWords.id));

  $$VocabularyWordsTableProcessedTableManager get wordId {
    final manager =
        $$VocabularyWordsTableTableManager($_db, $_db.vocabularyWords)
            .filter((f) => f.id($_item.wordId));
    final item = $_typedResult.readTableOrNull(_wordIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$StoryVocabularyTableFilterComposer
    extends Composer<_$AppDatabase, $StoryVocabularyTable> {
  $$StoryVocabularyTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get pageNumber => $composableBuilder(
      column: $table.pageNumber, builder: (column) => ColumnFilters(column));

  $$StoriesTableFilterComposer get storyId {
    final $$StoriesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.storyId,
        referencedTable: $db.stories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StoriesTableFilterComposer(
              $db: $db,
              $table: $db.stories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$VocabularyWordsTableFilterComposer get wordId {
    final $$VocabularyWordsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.wordId,
        referencedTable: $db.vocabularyWords,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$VocabularyWordsTableFilterComposer(
              $db: $db,
              $table: $db.vocabularyWords,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$StoryVocabularyTableOrderingComposer
    extends Composer<_$AppDatabase, $StoryVocabularyTable> {
  $$StoryVocabularyTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get pageNumber => $composableBuilder(
      column: $table.pageNumber, builder: (column) => ColumnOrderings(column));

  $$StoriesTableOrderingComposer get storyId {
    final $$StoriesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.storyId,
        referencedTable: $db.stories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StoriesTableOrderingComposer(
              $db: $db,
              $table: $db.stories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$VocabularyWordsTableOrderingComposer get wordId {
    final $$VocabularyWordsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.wordId,
        referencedTable: $db.vocabularyWords,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$VocabularyWordsTableOrderingComposer(
              $db: $db,
              $table: $db.vocabularyWords,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$StoryVocabularyTableAnnotationComposer
    extends Composer<_$AppDatabase, $StoryVocabularyTable> {
  $$StoryVocabularyTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get pageNumber => $composableBuilder(
      column: $table.pageNumber, builder: (column) => column);

  $$StoriesTableAnnotationComposer get storyId {
    final $$StoriesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.storyId,
        referencedTable: $db.stories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StoriesTableAnnotationComposer(
              $db: $db,
              $table: $db.stories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$VocabularyWordsTableAnnotationComposer get wordId {
    final $$VocabularyWordsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.wordId,
        referencedTable: $db.vocabularyWords,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$VocabularyWordsTableAnnotationComposer(
              $db: $db,
              $table: $db.vocabularyWords,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$StoryVocabularyTableTableManager extends RootTableManager<
    _$AppDatabase,
    $StoryVocabularyTable,
    StoryVocabularyData,
    $$StoryVocabularyTableFilterComposer,
    $$StoryVocabularyTableOrderingComposer,
    $$StoryVocabularyTableAnnotationComposer,
    $$StoryVocabularyTableCreateCompanionBuilder,
    $$StoryVocabularyTableUpdateCompanionBuilder,
    (StoryVocabularyData, $$StoryVocabularyTableReferences),
    StoryVocabularyData,
    PrefetchHooks Function({bool storyId, bool wordId})> {
  $$StoryVocabularyTableTableManager(
      _$AppDatabase db, $StoryVocabularyTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StoryVocabularyTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StoryVocabularyTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StoryVocabularyTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> storyId = const Value.absent(),
            Value<int> wordId = const Value.absent(),
            Value<int?> pageNumber = const Value.absent(),
          }) =>
              StoryVocabularyCompanion(
            id: id,
            storyId: storyId,
            wordId: wordId,
            pageNumber: pageNumber,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int storyId,
            required int wordId,
            Value<int?> pageNumber = const Value.absent(),
          }) =>
              StoryVocabularyCompanion.insert(
            id: id,
            storyId: storyId,
            wordId: wordId,
            pageNumber: pageNumber,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$StoryVocabularyTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({storyId = false, wordId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                      dynamic>>(state) {
                if (storyId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.storyId,
                    referencedTable:
                        $$StoryVocabularyTableReferences._storyIdTable(db),
                    referencedColumn:
                        $$StoryVocabularyTableReferences._storyIdTable(db).id,
                  ) as T;
                }
                if (wordId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.wordId,
                    referencedTable:
                        $$StoryVocabularyTableReferences._wordIdTable(db),
                    referencedColumn:
                        $$StoryVocabularyTableReferences._wordIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$StoryVocabularyTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $StoryVocabularyTable,
    StoryVocabularyData,
    $$StoryVocabularyTableFilterComposer,
    $$StoryVocabularyTableOrderingComposer,
    $$StoryVocabularyTableAnnotationComposer,
    $$StoryVocabularyTableCreateCompanionBuilder,
    $$StoryVocabularyTableUpdateCompanionBuilder,
    (StoryVocabularyData, $$StoryVocabularyTableReferences),
    StoryVocabularyData,
    PrefetchHooks Function({bool storyId, bool wordId})>;
typedef $$QuizzesTableCreateCompanionBuilder = QuizzesCompanion Function({
  Value<int> id,
  required int storyId,
  required String title,
  Value<int> passingScore,
});
typedef $$QuizzesTableUpdateCompanionBuilder = QuizzesCompanion Function({
  Value<int> id,
  Value<int> storyId,
  Value<String> title,
  Value<int> passingScore,
});

final class $$QuizzesTableReferences
    extends BaseReferences<_$AppDatabase, $QuizzesTable, Quizze> {
  $$QuizzesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $StoriesTable _storyIdTable(_$AppDatabase db) => db.stories
      .createAlias($_aliasNameGenerator(db.quizzes.storyId, db.stories.id));

  $$StoriesTableProcessedTableManager get storyId {
    final manager = $$StoriesTableTableManager($_db, $_db.stories)
        .filter((f) => f.id($_item.storyId));
    final item = $_typedResult.readTableOrNull(_storyIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$QuizQuestionsTable, List<QuizQuestion>>
      _quizQuestionsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.quizQuestions,
              aliasName:
                  $_aliasNameGenerator(db.quizzes.id, db.quizQuestions.quizId));

  $$QuizQuestionsTableProcessedTableManager get quizQuestionsRefs {
    final manager = $$QuizQuestionsTableTableManager($_db, $_db.quizQuestions)
        .filter((f) => f.quizId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_quizQuestionsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$QuizzesTableFilterComposer
    extends Composer<_$AppDatabase, $QuizzesTable> {
  $$QuizzesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get passingScore => $composableBuilder(
      column: $table.passingScore, builder: (column) => ColumnFilters(column));

  $$StoriesTableFilterComposer get storyId {
    final $$StoriesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.storyId,
        referencedTable: $db.stories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StoriesTableFilterComposer(
              $db: $db,
              $table: $db.stories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> quizQuestionsRefs(
      Expression<bool> Function($$QuizQuestionsTableFilterComposer f) f) {
    final $$QuizQuestionsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.quizQuestions,
        getReferencedColumn: (t) => t.quizId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$QuizQuestionsTableFilterComposer(
              $db: $db,
              $table: $db.quizQuestions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$QuizzesTableOrderingComposer
    extends Composer<_$AppDatabase, $QuizzesTable> {
  $$QuizzesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get passingScore => $composableBuilder(
      column: $table.passingScore,
      builder: (column) => ColumnOrderings(column));

  $$StoriesTableOrderingComposer get storyId {
    final $$StoriesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.storyId,
        referencedTable: $db.stories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StoriesTableOrderingComposer(
              $db: $db,
              $table: $db.stories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$QuizzesTableAnnotationComposer
    extends Composer<_$AppDatabase, $QuizzesTable> {
  $$QuizzesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get passingScore => $composableBuilder(
      column: $table.passingScore, builder: (column) => column);

  $$StoriesTableAnnotationComposer get storyId {
    final $$StoriesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.storyId,
        referencedTable: $db.stories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StoriesTableAnnotationComposer(
              $db: $db,
              $table: $db.stories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> quizQuestionsRefs<T extends Object>(
      Expression<T> Function($$QuizQuestionsTableAnnotationComposer a) f) {
    final $$QuizQuestionsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.quizQuestions,
        getReferencedColumn: (t) => t.quizId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$QuizQuestionsTableAnnotationComposer(
              $db: $db,
              $table: $db.quizQuestions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$QuizzesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $QuizzesTable,
    Quizze,
    $$QuizzesTableFilterComposer,
    $$QuizzesTableOrderingComposer,
    $$QuizzesTableAnnotationComposer,
    $$QuizzesTableCreateCompanionBuilder,
    $$QuizzesTableUpdateCompanionBuilder,
    (Quizze, $$QuizzesTableReferences),
    Quizze,
    PrefetchHooks Function({bool storyId, bool quizQuestionsRefs})> {
  $$QuizzesTableTableManager(_$AppDatabase db, $QuizzesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuizzesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QuizzesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QuizzesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> storyId = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<int> passingScore = const Value.absent(),
          }) =>
              QuizzesCompanion(
            id: id,
            storyId: storyId,
            title: title,
            passingScore: passingScore,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int storyId,
            required String title,
            Value<int> passingScore = const Value.absent(),
          }) =>
              QuizzesCompanion.insert(
            id: id,
            storyId: storyId,
            title: title,
            passingScore: passingScore,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$QuizzesTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: (
              {storyId = false, quizQuestionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (quizQuestionsRefs) db.quizQuestions
              ],
              addJoins: <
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
                      dynamic>>(state) {
                if (storyId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.storyId,
                    referencedTable: $$QuizzesTableReferences._storyIdTable(db),
                    referencedColumn:
                        $$QuizzesTableReferences._storyIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (quizQuestionsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$QuizzesTableReferences
                            ._quizQuestionsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$QuizzesTableReferences(db, table, p0)
                                .quizQuestionsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.quizId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$QuizzesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $QuizzesTable,
    Quizze,
    $$QuizzesTableFilterComposer,
    $$QuizzesTableOrderingComposer,
    $$QuizzesTableAnnotationComposer,
    $$QuizzesTableCreateCompanionBuilder,
    $$QuizzesTableUpdateCompanionBuilder,
    (Quizze, $$QuizzesTableReferences),
    Quizze,
    PrefetchHooks Function({bool storyId, bool quizQuestionsRefs})>;
typedef $$QuizQuestionsTableCreateCompanionBuilder = QuizQuestionsCompanion
    Function({
  Value<int> id,
  required int quizId,
  required int sortOrder,
  required String prompt,
  Value<String> explanation,
});
typedef $$QuizQuestionsTableUpdateCompanionBuilder = QuizQuestionsCompanion
    Function({
  Value<int> id,
  Value<int> quizId,
  Value<int> sortOrder,
  Value<String> prompt,
  Value<String> explanation,
});

final class $$QuizQuestionsTableReferences
    extends BaseReferences<_$AppDatabase, $QuizQuestionsTable, QuizQuestion> {
  $$QuizQuestionsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $QuizzesTable _quizIdTable(_$AppDatabase db) => db.quizzes.createAlias(
      $_aliasNameGenerator(db.quizQuestions.quizId, db.quizzes.id));

  $$QuizzesTableProcessedTableManager get quizId {
    final manager = $$QuizzesTableTableManager($_db, $_db.quizzes)
        .filter((f) => f.id($_item.quizId));
    final item = $_typedResult.readTableOrNull(_quizIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$QuizOptionsTable, List<QuizOption>>
      _quizOptionsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.quizOptions,
              aliasName: $_aliasNameGenerator(
                  db.quizQuestions.id, db.quizOptions.questionId));

  $$QuizOptionsTableProcessedTableManager get quizOptionsRefs {
    final manager = $$QuizOptionsTableTableManager($_db, $_db.quizOptions)
        .filter((f) => f.questionId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_quizOptionsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$QuizQuestionsTableFilterComposer
    extends Composer<_$AppDatabase, $QuizQuestionsTable> {
  $$QuizQuestionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get prompt => $composableBuilder(
      column: $table.prompt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get explanation => $composableBuilder(
      column: $table.explanation, builder: (column) => ColumnFilters(column));

  $$QuizzesTableFilterComposer get quizId {
    final $$QuizzesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.quizId,
        referencedTable: $db.quizzes,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$QuizzesTableFilterComposer(
              $db: $db,
              $table: $db.quizzes,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> quizOptionsRefs(
      Expression<bool> Function($$QuizOptionsTableFilterComposer f) f) {
    final $$QuizOptionsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.quizOptions,
        getReferencedColumn: (t) => t.questionId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$QuizOptionsTableFilterComposer(
              $db: $db,
              $table: $db.quizOptions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$QuizQuestionsTableOrderingComposer
    extends Composer<_$AppDatabase, $QuizQuestionsTable> {
  $$QuizQuestionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get prompt => $composableBuilder(
      column: $table.prompt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get explanation => $composableBuilder(
      column: $table.explanation, builder: (column) => ColumnOrderings(column));

  $$QuizzesTableOrderingComposer get quizId {
    final $$QuizzesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.quizId,
        referencedTable: $db.quizzes,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$QuizzesTableOrderingComposer(
              $db: $db,
              $table: $db.quizzes,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$QuizQuestionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $QuizQuestionsTable> {
  $$QuizQuestionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<String> get prompt =>
      $composableBuilder(column: $table.prompt, builder: (column) => column);

  GeneratedColumn<String> get explanation => $composableBuilder(
      column: $table.explanation, builder: (column) => column);

  $$QuizzesTableAnnotationComposer get quizId {
    final $$QuizzesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.quizId,
        referencedTable: $db.quizzes,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$QuizzesTableAnnotationComposer(
              $db: $db,
              $table: $db.quizzes,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> quizOptionsRefs<T extends Object>(
      Expression<T> Function($$QuizOptionsTableAnnotationComposer a) f) {
    final $$QuizOptionsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.quizOptions,
        getReferencedColumn: (t) => t.questionId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$QuizOptionsTableAnnotationComposer(
              $db: $db,
              $table: $db.quizOptions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$QuizQuestionsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $QuizQuestionsTable,
    QuizQuestion,
    $$QuizQuestionsTableFilterComposer,
    $$QuizQuestionsTableOrderingComposer,
    $$QuizQuestionsTableAnnotationComposer,
    $$QuizQuestionsTableCreateCompanionBuilder,
    $$QuizQuestionsTableUpdateCompanionBuilder,
    (QuizQuestion, $$QuizQuestionsTableReferences),
    QuizQuestion,
    PrefetchHooks Function({bool quizId, bool quizOptionsRefs})> {
  $$QuizQuestionsTableTableManager(_$AppDatabase db, $QuizQuestionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuizQuestionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QuizQuestionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QuizQuestionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> quizId = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            Value<String> prompt = const Value.absent(),
            Value<String> explanation = const Value.absent(),
          }) =>
              QuizQuestionsCompanion(
            id: id,
            quizId: quizId,
            sortOrder: sortOrder,
            prompt: prompt,
            explanation: explanation,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int quizId,
            required int sortOrder,
            required String prompt,
            Value<String> explanation = const Value.absent(),
          }) =>
              QuizQuestionsCompanion.insert(
            id: id,
            quizId: quizId,
            sortOrder: sortOrder,
            prompt: prompt,
            explanation: explanation,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$QuizQuestionsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({quizId = false, quizOptionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (quizOptionsRefs) db.quizOptions],
              addJoins: <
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
                      dynamic>>(state) {
                if (quizId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.quizId,
                    referencedTable:
                        $$QuizQuestionsTableReferences._quizIdTable(db),
                    referencedColumn:
                        $$QuizQuestionsTableReferences._quizIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (quizOptionsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$QuizQuestionsTableReferences
                            ._quizOptionsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$QuizQuestionsTableReferences(db, table, p0)
                                .quizOptionsRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.questionId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$QuizQuestionsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $QuizQuestionsTable,
    QuizQuestion,
    $$QuizQuestionsTableFilterComposer,
    $$QuizQuestionsTableOrderingComposer,
    $$QuizQuestionsTableAnnotationComposer,
    $$QuizQuestionsTableCreateCompanionBuilder,
    $$QuizQuestionsTableUpdateCompanionBuilder,
    (QuizQuestion, $$QuizQuestionsTableReferences),
    QuizQuestion,
    PrefetchHooks Function({bool quizId, bool quizOptionsRefs})>;
typedef $$QuizOptionsTableCreateCompanionBuilder = QuizOptionsCompanion
    Function({
  Value<int> id,
  required int questionId,
  required int sortOrder,
  required String label,
  Value<bool> isCorrect,
});
typedef $$QuizOptionsTableUpdateCompanionBuilder = QuizOptionsCompanion
    Function({
  Value<int> id,
  Value<int> questionId,
  Value<int> sortOrder,
  Value<String> label,
  Value<bool> isCorrect,
});

final class $$QuizOptionsTableReferences
    extends BaseReferences<_$AppDatabase, $QuizOptionsTable, QuizOption> {
  $$QuizOptionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $QuizQuestionsTable _questionIdTable(_$AppDatabase db) =>
      db.quizQuestions.createAlias(
          $_aliasNameGenerator(db.quizOptions.questionId, db.quizQuestions.id));

  $$QuizQuestionsTableProcessedTableManager get questionId {
    final manager = $$QuizQuestionsTableTableManager($_db, $_db.quizQuestions)
        .filter((f) => f.id($_item.questionId));
    final item = $_typedResult.readTableOrNull(_questionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$QuizOptionsTableFilterComposer
    extends Composer<_$AppDatabase, $QuizOptionsTable> {
  $$QuizOptionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get label => $composableBuilder(
      column: $table.label, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isCorrect => $composableBuilder(
      column: $table.isCorrect, builder: (column) => ColumnFilters(column));

  $$QuizQuestionsTableFilterComposer get questionId {
    final $$QuizQuestionsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.questionId,
        referencedTable: $db.quizQuestions,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$QuizQuestionsTableFilterComposer(
              $db: $db,
              $table: $db.quizQuestions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$QuizOptionsTableOrderingComposer
    extends Composer<_$AppDatabase, $QuizOptionsTable> {
  $$QuizOptionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get label => $composableBuilder(
      column: $table.label, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isCorrect => $composableBuilder(
      column: $table.isCorrect, builder: (column) => ColumnOrderings(column));

  $$QuizQuestionsTableOrderingComposer get questionId {
    final $$QuizQuestionsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.questionId,
        referencedTable: $db.quizQuestions,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$QuizQuestionsTableOrderingComposer(
              $db: $db,
              $table: $db.quizQuestions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$QuizOptionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $QuizOptionsTable> {
  $$QuizOptionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<bool> get isCorrect =>
      $composableBuilder(column: $table.isCorrect, builder: (column) => column);

  $$QuizQuestionsTableAnnotationComposer get questionId {
    final $$QuizQuestionsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.questionId,
        referencedTable: $db.quizQuestions,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$QuizQuestionsTableAnnotationComposer(
              $db: $db,
              $table: $db.quizQuestions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$QuizOptionsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $QuizOptionsTable,
    QuizOption,
    $$QuizOptionsTableFilterComposer,
    $$QuizOptionsTableOrderingComposer,
    $$QuizOptionsTableAnnotationComposer,
    $$QuizOptionsTableCreateCompanionBuilder,
    $$QuizOptionsTableUpdateCompanionBuilder,
    (QuizOption, $$QuizOptionsTableReferences),
    QuizOption,
    PrefetchHooks Function({bool questionId})> {
  $$QuizOptionsTableTableManager(_$AppDatabase db, $QuizOptionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuizOptionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QuizOptionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QuizOptionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> questionId = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            Value<String> label = const Value.absent(),
            Value<bool> isCorrect = const Value.absent(),
          }) =>
              QuizOptionsCompanion(
            id: id,
            questionId: questionId,
            sortOrder: sortOrder,
            label: label,
            isCorrect: isCorrect,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int questionId,
            required int sortOrder,
            required String label,
            Value<bool> isCorrect = const Value.absent(),
          }) =>
              QuizOptionsCompanion.insert(
            id: id,
            questionId: questionId,
            sortOrder: sortOrder,
            label: label,
            isCorrect: isCorrect,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$QuizOptionsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({questionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                      dynamic>>(state) {
                if (questionId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.questionId,
                    referencedTable:
                        $$QuizOptionsTableReferences._questionIdTable(db),
                    referencedColumn:
                        $$QuizOptionsTableReferences._questionIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$QuizOptionsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $QuizOptionsTable,
    QuizOption,
    $$QuizOptionsTableFilterComposer,
    $$QuizOptionsTableOrderingComposer,
    $$QuizOptionsTableAnnotationComposer,
    $$QuizOptionsTableCreateCompanionBuilder,
    $$QuizOptionsTableUpdateCompanionBuilder,
    (QuizOption, $$QuizOptionsTableReferences),
    QuizOption,
    PrefetchHooks Function({bool questionId})>;
typedef $$StoryProgressTableCreateCompanionBuilder = StoryProgressCompanion
    Function({
  Value<int> id,
  required int storyId,
  Value<int> currentPage,
  Value<int> totalPages,
  Value<double> percentage,
  Value<int> totalReadingSeconds,
  Value<int?> startedAtMillis,
  Value<int?> lastReadAtMillis,
  Value<int?> completedAtMillis,
});
typedef $$StoryProgressTableUpdateCompanionBuilder = StoryProgressCompanion
    Function({
  Value<int> id,
  Value<int> storyId,
  Value<int> currentPage,
  Value<int> totalPages,
  Value<double> percentage,
  Value<int> totalReadingSeconds,
  Value<int?> startedAtMillis,
  Value<int?> lastReadAtMillis,
  Value<int?> completedAtMillis,
});

final class $$StoryProgressTableReferences extends BaseReferences<_$AppDatabase,
    $StoryProgressTable, StoryProgressData> {
  $$StoryProgressTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $StoriesTable _storyIdTable(_$AppDatabase db) =>
      db.stories.createAlias(
          $_aliasNameGenerator(db.storyProgress.storyId, db.stories.id));

  $$StoriesTableProcessedTableManager get storyId {
    final manager = $$StoriesTableTableManager($_db, $_db.stories)
        .filter((f) => f.id($_item.storyId));
    final item = $_typedResult.readTableOrNull(_storyIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$StoryProgressTableFilterComposer
    extends Composer<_$AppDatabase, $StoryProgressTable> {
  $$StoryProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get currentPage => $composableBuilder(
      column: $table.currentPage, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get totalPages => $composableBuilder(
      column: $table.totalPages, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get percentage => $composableBuilder(
      column: $table.percentage, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get totalReadingSeconds => $composableBuilder(
      column: $table.totalReadingSeconds,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get startedAtMillis => $composableBuilder(
      column: $table.startedAtMillis,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastReadAtMillis => $composableBuilder(
      column: $table.lastReadAtMillis,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get completedAtMillis => $composableBuilder(
      column: $table.completedAtMillis,
      builder: (column) => ColumnFilters(column));

  $$StoriesTableFilterComposer get storyId {
    final $$StoriesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.storyId,
        referencedTable: $db.stories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StoriesTableFilterComposer(
              $db: $db,
              $table: $db.stories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$StoryProgressTableOrderingComposer
    extends Composer<_$AppDatabase, $StoryProgressTable> {
  $$StoryProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get currentPage => $composableBuilder(
      column: $table.currentPage, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get totalPages => $composableBuilder(
      column: $table.totalPages, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get percentage => $composableBuilder(
      column: $table.percentage, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get totalReadingSeconds => $composableBuilder(
      column: $table.totalReadingSeconds,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get startedAtMillis => $composableBuilder(
      column: $table.startedAtMillis,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastReadAtMillis => $composableBuilder(
      column: $table.lastReadAtMillis,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get completedAtMillis => $composableBuilder(
      column: $table.completedAtMillis,
      builder: (column) => ColumnOrderings(column));

  $$StoriesTableOrderingComposer get storyId {
    final $$StoriesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.storyId,
        referencedTable: $db.stories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StoriesTableOrderingComposer(
              $db: $db,
              $table: $db.stories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$StoryProgressTableAnnotationComposer
    extends Composer<_$AppDatabase, $StoryProgressTable> {
  $$StoryProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get currentPage => $composableBuilder(
      column: $table.currentPage, builder: (column) => column);

  GeneratedColumn<int> get totalPages => $composableBuilder(
      column: $table.totalPages, builder: (column) => column);

  GeneratedColumn<double> get percentage => $composableBuilder(
      column: $table.percentage, builder: (column) => column);

  GeneratedColumn<int> get totalReadingSeconds => $composableBuilder(
      column: $table.totalReadingSeconds, builder: (column) => column);

  GeneratedColumn<int> get startedAtMillis => $composableBuilder(
      column: $table.startedAtMillis, builder: (column) => column);

  GeneratedColumn<int> get lastReadAtMillis => $composableBuilder(
      column: $table.lastReadAtMillis, builder: (column) => column);

  GeneratedColumn<int> get completedAtMillis => $composableBuilder(
      column: $table.completedAtMillis, builder: (column) => column);

  $$StoriesTableAnnotationComposer get storyId {
    final $$StoriesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.storyId,
        referencedTable: $db.stories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StoriesTableAnnotationComposer(
              $db: $db,
              $table: $db.stories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$StoryProgressTableTableManager extends RootTableManager<
    _$AppDatabase,
    $StoryProgressTable,
    StoryProgressData,
    $$StoryProgressTableFilterComposer,
    $$StoryProgressTableOrderingComposer,
    $$StoryProgressTableAnnotationComposer,
    $$StoryProgressTableCreateCompanionBuilder,
    $$StoryProgressTableUpdateCompanionBuilder,
    (StoryProgressData, $$StoryProgressTableReferences),
    StoryProgressData,
    PrefetchHooks Function({bool storyId})> {
  $$StoryProgressTableTableManager(_$AppDatabase db, $StoryProgressTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StoryProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StoryProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StoryProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> storyId = const Value.absent(),
            Value<int> currentPage = const Value.absent(),
            Value<int> totalPages = const Value.absent(),
            Value<double> percentage = const Value.absent(),
            Value<int> totalReadingSeconds = const Value.absent(),
            Value<int?> startedAtMillis = const Value.absent(),
            Value<int?> lastReadAtMillis = const Value.absent(),
            Value<int?> completedAtMillis = const Value.absent(),
          }) =>
              StoryProgressCompanion(
            id: id,
            storyId: storyId,
            currentPage: currentPage,
            totalPages: totalPages,
            percentage: percentage,
            totalReadingSeconds: totalReadingSeconds,
            startedAtMillis: startedAtMillis,
            lastReadAtMillis: lastReadAtMillis,
            completedAtMillis: completedAtMillis,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int storyId,
            Value<int> currentPage = const Value.absent(),
            Value<int> totalPages = const Value.absent(),
            Value<double> percentage = const Value.absent(),
            Value<int> totalReadingSeconds = const Value.absent(),
            Value<int?> startedAtMillis = const Value.absent(),
            Value<int?> lastReadAtMillis = const Value.absent(),
            Value<int?> completedAtMillis = const Value.absent(),
          }) =>
              StoryProgressCompanion.insert(
            id: id,
            storyId: storyId,
            currentPage: currentPage,
            totalPages: totalPages,
            percentage: percentage,
            totalReadingSeconds: totalReadingSeconds,
            startedAtMillis: startedAtMillis,
            lastReadAtMillis: lastReadAtMillis,
            completedAtMillis: completedAtMillis,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$StoryProgressTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({storyId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                      dynamic>>(state) {
                if (storyId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.storyId,
                    referencedTable:
                        $$StoryProgressTableReferences._storyIdTable(db),
                    referencedColumn:
                        $$StoryProgressTableReferences._storyIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$StoryProgressTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $StoryProgressTable,
    StoryProgressData,
    $$StoryProgressTableFilterComposer,
    $$StoryProgressTableOrderingComposer,
    $$StoryProgressTableAnnotationComposer,
    $$StoryProgressTableCreateCompanionBuilder,
    $$StoryProgressTableUpdateCompanionBuilder,
    (StoryProgressData, $$StoryProgressTableReferences),
    StoryProgressData,
    PrefetchHooks Function({bool storyId})>;
typedef $$BookmarksTableCreateCompanionBuilder = BookmarksCompanion Function({
  Value<int> id,
  required int storyId,
  Value<DateTime> createdAt,
});
typedef $$BookmarksTableUpdateCompanionBuilder = BookmarksCompanion Function({
  Value<int> id,
  Value<int> storyId,
  Value<DateTime> createdAt,
});

final class $$BookmarksTableReferences
    extends BaseReferences<_$AppDatabase, $BookmarksTable, Bookmark> {
  $$BookmarksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $StoriesTable _storyIdTable(_$AppDatabase db) => db.stories
      .createAlias($_aliasNameGenerator(db.bookmarks.storyId, db.stories.id));

  $$StoriesTableProcessedTableManager get storyId {
    final manager = $$StoriesTableTableManager($_db, $_db.stories)
        .filter((f) => f.id($_item.storyId));
    final item = $_typedResult.readTableOrNull(_storyIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$BookmarksTableFilterComposer
    extends Composer<_$AppDatabase, $BookmarksTable> {
  $$BookmarksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  $$StoriesTableFilterComposer get storyId {
    final $$StoriesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.storyId,
        referencedTable: $db.stories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StoriesTableFilterComposer(
              $db: $db,
              $table: $db.stories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$BookmarksTableOrderingComposer
    extends Composer<_$AppDatabase, $BookmarksTable> {
  $$BookmarksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  $$StoriesTableOrderingComposer get storyId {
    final $$StoriesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.storyId,
        referencedTable: $db.stories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StoriesTableOrderingComposer(
              $db: $db,
              $table: $db.stories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$BookmarksTableAnnotationComposer
    extends Composer<_$AppDatabase, $BookmarksTable> {
  $$BookmarksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$StoriesTableAnnotationComposer get storyId {
    final $$StoriesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.storyId,
        referencedTable: $db.stories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StoriesTableAnnotationComposer(
              $db: $db,
              $table: $db.stories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$BookmarksTableTableManager extends RootTableManager<
    _$AppDatabase,
    $BookmarksTable,
    Bookmark,
    $$BookmarksTableFilterComposer,
    $$BookmarksTableOrderingComposer,
    $$BookmarksTableAnnotationComposer,
    $$BookmarksTableCreateCompanionBuilder,
    $$BookmarksTableUpdateCompanionBuilder,
    (Bookmark, $$BookmarksTableReferences),
    Bookmark,
    PrefetchHooks Function({bool storyId})> {
  $$BookmarksTableTableManager(_$AppDatabase db, $BookmarksTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookmarksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookmarksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookmarksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> storyId = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              BookmarksCompanion(
            id: id,
            storyId: storyId,
            createdAt: createdAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int storyId,
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              BookmarksCompanion.insert(
            id: id,
            storyId: storyId,
            createdAt: createdAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$BookmarksTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({storyId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                      dynamic>>(state) {
                if (storyId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.storyId,
                    referencedTable:
                        $$BookmarksTableReferences._storyIdTable(db),
                    referencedColumn:
                        $$BookmarksTableReferences._storyIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$BookmarksTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $BookmarksTable,
    Bookmark,
    $$BookmarksTableFilterComposer,
    $$BookmarksTableOrderingComposer,
    $$BookmarksTableAnnotationComposer,
    $$BookmarksTableCreateCompanionBuilder,
    $$BookmarksTableUpdateCompanionBuilder,
    (Bookmark, $$BookmarksTableReferences),
    Bookmark,
    PrefetchHooks Function({bool storyId})>;
typedef $$CollectionsTableCreateCompanionBuilder = CollectionsCompanion
    Function({
  Value<int> id,
  required String name,
  Value<String> description,
  Value<String> emoji,
  Value<bool> isSystem,
  Value<DateTime> createdAt,
});
typedef $$CollectionsTableUpdateCompanionBuilder = CollectionsCompanion
    Function({
  Value<int> id,
  Value<String> name,
  Value<String> description,
  Value<String> emoji,
  Value<bool> isSystem,
  Value<DateTime> createdAt,
});

final class $$CollectionsTableReferences
    extends BaseReferences<_$AppDatabase, $CollectionsTable, Collection> {
  $$CollectionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$CollectionStoriesTable, List<CollectionStory>>
      _collectionStoriesRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.collectionStories,
              aliasName: $_aliasNameGenerator(
                  db.collections.id, db.collectionStories.collectionId));

  $$CollectionStoriesTableProcessedTableManager get collectionStoriesRefs {
    final manager =
        $$CollectionStoriesTableTableManager($_db, $_db.collectionStories)
            .filter((f) => f.collectionId.id($_item.id));

    final cache =
        $_typedResult.readTableOrNull(_collectionStoriesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$CollectionsTableFilterComposer
    extends Composer<_$AppDatabase, $CollectionsTable> {
  $$CollectionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get emoji => $composableBuilder(
      column: $table.emoji, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isSystem => $composableBuilder(
      column: $table.isSystem, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  Expression<bool> collectionStoriesRefs(
      Expression<bool> Function($$CollectionStoriesTableFilterComposer f) f) {
    final $$CollectionStoriesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.collectionStories,
        getReferencedColumn: (t) => t.collectionId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CollectionStoriesTableFilterComposer(
              $db: $db,
              $table: $db.collectionStories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$CollectionsTableOrderingComposer
    extends Composer<_$AppDatabase, $CollectionsTable> {
  $$CollectionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get emoji => $composableBuilder(
      column: $table.emoji, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isSystem => $composableBuilder(
      column: $table.isSystem, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$CollectionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CollectionsTable> {
  $$CollectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => column);

  GeneratedColumn<String> get emoji =>
      $composableBuilder(column: $table.emoji, builder: (column) => column);

  GeneratedColumn<bool> get isSystem =>
      $composableBuilder(column: $table.isSystem, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> collectionStoriesRefs<T extends Object>(
      Expression<T> Function($$CollectionStoriesTableAnnotationComposer a) f) {
    final $$CollectionStoriesTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.collectionStories,
            getReferencedColumn: (t) => t.collectionId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$CollectionStoriesTableAnnotationComposer(
                  $db: $db,
                  $table: $db.collectionStories,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$CollectionsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CollectionsTable,
    Collection,
    $$CollectionsTableFilterComposer,
    $$CollectionsTableOrderingComposer,
    $$CollectionsTableAnnotationComposer,
    $$CollectionsTableCreateCompanionBuilder,
    $$CollectionsTableUpdateCompanionBuilder,
    (Collection, $$CollectionsTableReferences),
    Collection,
    PrefetchHooks Function({bool collectionStoriesRefs})> {
  $$CollectionsTableTableManager(_$AppDatabase db, $CollectionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CollectionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CollectionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CollectionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> description = const Value.absent(),
            Value<String> emoji = const Value.absent(),
            Value<bool> isSystem = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              CollectionsCompanion(
            id: id,
            name: name,
            description: description,
            emoji: emoji,
            isSystem: isSystem,
            createdAt: createdAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
            Value<String> description = const Value.absent(),
            Value<String> emoji = const Value.absent(),
            Value<bool> isSystem = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              CollectionsCompanion.insert(
            id: id,
            name: name,
            description: description,
            emoji: emoji,
            isSystem: isSystem,
            createdAt: createdAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$CollectionsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({collectionStoriesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (collectionStoriesRefs) db.collectionStories
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (collectionStoriesRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$CollectionsTableReferences
                            ._collectionStoriesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$CollectionsTableReferences(db, table, p0)
                                .collectionStoriesRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.collectionId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$CollectionsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CollectionsTable,
    Collection,
    $$CollectionsTableFilterComposer,
    $$CollectionsTableOrderingComposer,
    $$CollectionsTableAnnotationComposer,
    $$CollectionsTableCreateCompanionBuilder,
    $$CollectionsTableUpdateCompanionBuilder,
    (Collection, $$CollectionsTableReferences),
    Collection,
    PrefetchHooks Function({bool collectionStoriesRefs})>;
typedef $$CollectionStoriesTableCreateCompanionBuilder
    = CollectionStoriesCompanion Function({
  Value<int> id,
  required int collectionId,
  required int storyId,
  Value<int> sortOrder,
  Value<DateTime> addedAt,
});
typedef $$CollectionStoriesTableUpdateCompanionBuilder
    = CollectionStoriesCompanion Function({
  Value<int> id,
  Value<int> collectionId,
  Value<int> storyId,
  Value<int> sortOrder,
  Value<DateTime> addedAt,
});

final class $$CollectionStoriesTableReferences extends BaseReferences<
    _$AppDatabase, $CollectionStoriesTable, CollectionStory> {
  $$CollectionStoriesTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $CollectionsTable _collectionIdTable(_$AppDatabase db) =>
      db.collections.createAlias($_aliasNameGenerator(
          db.collectionStories.collectionId, db.collections.id));

  $$CollectionsTableProcessedTableManager get collectionId {
    final manager = $$CollectionsTableTableManager($_db, $_db.collections)
        .filter((f) => f.id($_item.collectionId));
    final item = $_typedResult.readTableOrNull(_collectionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $StoriesTable _storyIdTable(_$AppDatabase db) =>
      db.stories.createAlias(
          $_aliasNameGenerator(db.collectionStories.storyId, db.stories.id));

  $$StoriesTableProcessedTableManager get storyId {
    final manager = $$StoriesTableTableManager($_db, $_db.stories)
        .filter((f) => f.id($_item.storyId));
    final item = $_typedResult.readTableOrNull(_storyIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$CollectionStoriesTableFilterComposer
    extends Composer<_$AppDatabase, $CollectionStoriesTable> {
  $$CollectionStoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
      column: $table.addedAt, builder: (column) => ColumnFilters(column));

  $$CollectionsTableFilterComposer get collectionId {
    final $$CollectionsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.collectionId,
        referencedTable: $db.collections,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CollectionsTableFilterComposer(
              $db: $db,
              $table: $db.collections,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$StoriesTableFilterComposer get storyId {
    final $$StoriesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.storyId,
        referencedTable: $db.stories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StoriesTableFilterComposer(
              $db: $db,
              $table: $db.stories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$CollectionStoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CollectionStoriesTable> {
  $$CollectionStoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
      column: $table.addedAt, builder: (column) => ColumnOrderings(column));

  $$CollectionsTableOrderingComposer get collectionId {
    final $$CollectionsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.collectionId,
        referencedTable: $db.collections,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CollectionsTableOrderingComposer(
              $db: $db,
              $table: $db.collections,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$StoriesTableOrderingComposer get storyId {
    final $$StoriesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.storyId,
        referencedTable: $db.stories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StoriesTableOrderingComposer(
              $db: $db,
              $table: $db.stories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$CollectionStoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CollectionStoriesTable> {
  $$CollectionStoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  $$CollectionsTableAnnotationComposer get collectionId {
    final $$CollectionsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.collectionId,
        referencedTable: $db.collections,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CollectionsTableAnnotationComposer(
              $db: $db,
              $table: $db.collections,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$StoriesTableAnnotationComposer get storyId {
    final $$StoriesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.storyId,
        referencedTable: $db.stories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StoriesTableAnnotationComposer(
              $db: $db,
              $table: $db.stories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$CollectionStoriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CollectionStoriesTable,
    CollectionStory,
    $$CollectionStoriesTableFilterComposer,
    $$CollectionStoriesTableOrderingComposer,
    $$CollectionStoriesTableAnnotationComposer,
    $$CollectionStoriesTableCreateCompanionBuilder,
    $$CollectionStoriesTableUpdateCompanionBuilder,
    (CollectionStory, $$CollectionStoriesTableReferences),
    CollectionStory,
    PrefetchHooks Function({bool collectionId, bool storyId})> {
  $$CollectionStoriesTableTableManager(
      _$AppDatabase db, $CollectionStoriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CollectionStoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CollectionStoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CollectionStoriesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> collectionId = const Value.absent(),
            Value<int> storyId = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            Value<DateTime> addedAt = const Value.absent(),
          }) =>
              CollectionStoriesCompanion(
            id: id,
            collectionId: collectionId,
            storyId: storyId,
            sortOrder: sortOrder,
            addedAt: addedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int collectionId,
            required int storyId,
            Value<int> sortOrder = const Value.absent(),
            Value<DateTime> addedAt = const Value.absent(),
          }) =>
              CollectionStoriesCompanion.insert(
            id: id,
            collectionId: collectionId,
            storyId: storyId,
            sortOrder: sortOrder,
            addedAt: addedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$CollectionStoriesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({collectionId = false, storyId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                      dynamic>>(state) {
                if (collectionId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.collectionId,
                    referencedTable: $$CollectionStoriesTableReferences
                        ._collectionIdTable(db),
                    referencedColumn: $$CollectionStoriesTableReferences
                        ._collectionIdTable(db)
                        .id,
                  ) as T;
                }
                if (storyId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.storyId,
                    referencedTable:
                        $$CollectionStoriesTableReferences._storyIdTable(db),
                    referencedColumn:
                        $$CollectionStoriesTableReferences._storyIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$CollectionStoriesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CollectionStoriesTable,
    CollectionStory,
    $$CollectionStoriesTableFilterComposer,
    $$CollectionStoriesTableOrderingComposer,
    $$CollectionStoriesTableAnnotationComposer,
    $$CollectionStoriesTableCreateCompanionBuilder,
    $$CollectionStoriesTableUpdateCompanionBuilder,
    (CollectionStory, $$CollectionStoriesTableReferences),
    CollectionStory,
    PrefetchHooks Function({bool collectionId, bool storyId})>;
typedef $$AchievementsTableCreateCompanionBuilder = AchievementsCompanion
    Function({
  Value<int> id,
  required String code,
  required String name,
  required String description,
  required String emoji,
  Value<int> threshold,
});
typedef $$AchievementsTableUpdateCompanionBuilder = AchievementsCompanion
    Function({
  Value<int> id,
  Value<String> code,
  Value<String> name,
  Value<String> description,
  Value<String> emoji,
  Value<int> threshold,
});

final class $$AchievementsTableReferences
    extends BaseReferences<_$AppDatabase, $AchievementsTable, Achievement> {
  $$AchievementsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$UserAchievementsTable, List<UserAchievement>>
      _userAchievementsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.userAchievements,
              aliasName: $_aliasNameGenerator(
                  db.achievements.id, db.userAchievements.achievementId));

  $$UserAchievementsTableProcessedTableManager get userAchievementsRefs {
    final manager =
        $$UserAchievementsTableTableManager($_db, $_db.userAchievements)
            .filter((f) => f.achievementId.id($_item.id));

    final cache =
        $_typedResult.readTableOrNull(_userAchievementsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$AchievementsTableFilterComposer
    extends Composer<_$AppDatabase, $AchievementsTable> {
  $$AchievementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get code => $composableBuilder(
      column: $table.code, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get emoji => $composableBuilder(
      column: $table.emoji, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get threshold => $composableBuilder(
      column: $table.threshold, builder: (column) => ColumnFilters(column));

  Expression<bool> userAchievementsRefs(
      Expression<bool> Function($$UserAchievementsTableFilterComposer f) f) {
    final $$UserAchievementsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.userAchievements,
        getReferencedColumn: (t) => t.achievementId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UserAchievementsTableFilterComposer(
              $db: $db,
              $table: $db.userAchievements,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$AchievementsTableOrderingComposer
    extends Composer<_$AppDatabase, $AchievementsTable> {
  $$AchievementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get code => $composableBuilder(
      column: $table.code, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get emoji => $composableBuilder(
      column: $table.emoji, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get threshold => $composableBuilder(
      column: $table.threshold, builder: (column) => ColumnOrderings(column));
}

class $$AchievementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AchievementsTable> {
  $$AchievementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => column);

  GeneratedColumn<String> get emoji =>
      $composableBuilder(column: $table.emoji, builder: (column) => column);

  GeneratedColumn<int> get threshold =>
      $composableBuilder(column: $table.threshold, builder: (column) => column);

  Expression<T> userAchievementsRefs<T extends Object>(
      Expression<T> Function($$UserAchievementsTableAnnotationComposer a) f) {
    final $$UserAchievementsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.userAchievements,
        getReferencedColumn: (t) => t.achievementId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UserAchievementsTableAnnotationComposer(
              $db: $db,
              $table: $db.userAchievements,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$AchievementsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AchievementsTable,
    Achievement,
    $$AchievementsTableFilterComposer,
    $$AchievementsTableOrderingComposer,
    $$AchievementsTableAnnotationComposer,
    $$AchievementsTableCreateCompanionBuilder,
    $$AchievementsTableUpdateCompanionBuilder,
    (Achievement, $$AchievementsTableReferences),
    Achievement,
    PrefetchHooks Function({bool userAchievementsRefs})> {
  $$AchievementsTableTableManager(_$AppDatabase db, $AchievementsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AchievementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AchievementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AchievementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> code = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> description = const Value.absent(),
            Value<String> emoji = const Value.absent(),
            Value<int> threshold = const Value.absent(),
          }) =>
              AchievementsCompanion(
            id: id,
            code: code,
            name: name,
            description: description,
            emoji: emoji,
            threshold: threshold,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String code,
            required String name,
            required String description,
            required String emoji,
            Value<int> threshold = const Value.absent(),
          }) =>
              AchievementsCompanion.insert(
            id: id,
            code: code,
            name: name,
            description: description,
            emoji: emoji,
            threshold: threshold,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$AchievementsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({userAchievementsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (userAchievementsRefs) db.userAchievements
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (userAchievementsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$AchievementsTableReferences
                            ._userAchievementsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$AchievementsTableReferences(db, table, p0)
                                .userAchievementsRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.achievementId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$AchievementsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AchievementsTable,
    Achievement,
    $$AchievementsTableFilterComposer,
    $$AchievementsTableOrderingComposer,
    $$AchievementsTableAnnotationComposer,
    $$AchievementsTableCreateCompanionBuilder,
    $$AchievementsTableUpdateCompanionBuilder,
    (Achievement, $$AchievementsTableReferences),
    Achievement,
    PrefetchHooks Function({bool userAchievementsRefs})>;
typedef $$UserAchievementsTableCreateCompanionBuilder
    = UserAchievementsCompanion Function({
  Value<int> id,
  required int achievementId,
  Value<DateTime?> unlockedAt,
});
typedef $$UserAchievementsTableUpdateCompanionBuilder
    = UserAchievementsCompanion Function({
  Value<int> id,
  Value<int> achievementId,
  Value<DateTime?> unlockedAt,
});

final class $$UserAchievementsTableReferences extends BaseReferences<
    _$AppDatabase, $UserAchievementsTable, UserAchievement> {
  $$UserAchievementsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $AchievementsTable _achievementIdTable(_$AppDatabase db) =>
      db.achievements.createAlias($_aliasNameGenerator(
          db.userAchievements.achievementId, db.achievements.id));

  $$AchievementsTableProcessedTableManager get achievementId {
    final manager = $$AchievementsTableTableManager($_db, $_db.achievements)
        .filter((f) => f.id($_item.achievementId));
    final item = $_typedResult.readTableOrNull(_achievementIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$UserAchievementsTableFilterComposer
    extends Composer<_$AppDatabase, $UserAchievementsTable> {
  $$UserAchievementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get unlockedAt => $composableBuilder(
      column: $table.unlockedAt, builder: (column) => ColumnFilters(column));

  $$AchievementsTableFilterComposer get achievementId {
    final $$AchievementsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.achievementId,
        referencedTable: $db.achievements,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AchievementsTableFilterComposer(
              $db: $db,
              $table: $db.achievements,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$UserAchievementsTableOrderingComposer
    extends Composer<_$AppDatabase, $UserAchievementsTable> {
  $$UserAchievementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get unlockedAt => $composableBuilder(
      column: $table.unlockedAt, builder: (column) => ColumnOrderings(column));

  $$AchievementsTableOrderingComposer get achievementId {
    final $$AchievementsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.achievementId,
        referencedTable: $db.achievements,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AchievementsTableOrderingComposer(
              $db: $db,
              $table: $db.achievements,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$UserAchievementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserAchievementsTable> {
  $$UserAchievementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get unlockedAt => $composableBuilder(
      column: $table.unlockedAt, builder: (column) => column);

  $$AchievementsTableAnnotationComposer get achievementId {
    final $$AchievementsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.achievementId,
        referencedTable: $db.achievements,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AchievementsTableAnnotationComposer(
              $db: $db,
              $table: $db.achievements,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$UserAchievementsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $UserAchievementsTable,
    UserAchievement,
    $$UserAchievementsTableFilterComposer,
    $$UserAchievementsTableOrderingComposer,
    $$UserAchievementsTableAnnotationComposer,
    $$UserAchievementsTableCreateCompanionBuilder,
    $$UserAchievementsTableUpdateCompanionBuilder,
    (UserAchievement, $$UserAchievementsTableReferences),
    UserAchievement,
    PrefetchHooks Function({bool achievementId})> {
  $$UserAchievementsTableTableManager(
      _$AppDatabase db, $UserAchievementsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserAchievementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserAchievementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserAchievementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> achievementId = const Value.absent(),
            Value<DateTime?> unlockedAt = const Value.absent(),
          }) =>
              UserAchievementsCompanion(
            id: id,
            achievementId: achievementId,
            unlockedAt: unlockedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int achievementId,
            Value<DateTime?> unlockedAt = const Value.absent(),
          }) =>
              UserAchievementsCompanion.insert(
            id: id,
            achievementId: achievementId,
            unlockedAt: unlockedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$UserAchievementsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({achievementId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                      dynamic>>(state) {
                if (achievementId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.achievementId,
                    referencedTable: $$UserAchievementsTableReferences
                        ._achievementIdTable(db),
                    referencedColumn: $$UserAchievementsTableReferences
                        ._achievementIdTable(db)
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
        ));
}

typedef $$UserAchievementsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $UserAchievementsTable,
    UserAchievement,
    $$UserAchievementsTableFilterComposer,
    $$UserAchievementsTableOrderingComposer,
    $$UserAchievementsTableAnnotationComposer,
    $$UserAchievementsTableCreateCompanionBuilder,
    $$UserAchievementsTableUpdateCompanionBuilder,
    (UserAchievement, $$UserAchievementsTableReferences),
    UserAchievement,
    PrefetchHooks Function({bool achievementId})>;
typedef $$QuizAttemptsTableCreateCompanionBuilder = QuizAttemptsCompanion
    Function({
  Value<int> id,
  required int storyId,
  required int score,
  required int totalQuestions,
  Value<DateTime> attemptedAt,
});
typedef $$QuizAttemptsTableUpdateCompanionBuilder = QuizAttemptsCompanion
    Function({
  Value<int> id,
  Value<int> storyId,
  Value<int> score,
  Value<int> totalQuestions,
  Value<DateTime> attemptedAt,
});

final class $$QuizAttemptsTableReferences
    extends BaseReferences<_$AppDatabase, $QuizAttemptsTable, QuizAttempt> {
  $$QuizAttemptsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $StoriesTable _storyIdTable(_$AppDatabase db) =>
      db.stories.createAlias(
          $_aliasNameGenerator(db.quizAttempts.storyId, db.stories.id));

  $$StoriesTableProcessedTableManager get storyId {
    final manager = $$StoriesTableTableManager($_db, $_db.stories)
        .filter((f) => f.id($_item.storyId));
    final item = $_typedResult.readTableOrNull(_storyIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$QuizAttemptsTableFilterComposer
    extends Composer<_$AppDatabase, $QuizAttemptsTable> {
  $$QuizAttemptsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get score => $composableBuilder(
      column: $table.score, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get totalQuestions => $composableBuilder(
      column: $table.totalQuestions,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get attemptedAt => $composableBuilder(
      column: $table.attemptedAt, builder: (column) => ColumnFilters(column));

  $$StoriesTableFilterComposer get storyId {
    final $$StoriesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.storyId,
        referencedTable: $db.stories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StoriesTableFilterComposer(
              $db: $db,
              $table: $db.stories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$QuizAttemptsTableOrderingComposer
    extends Composer<_$AppDatabase, $QuizAttemptsTable> {
  $$QuizAttemptsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get score => $composableBuilder(
      column: $table.score, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get totalQuestions => $composableBuilder(
      column: $table.totalQuestions,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get attemptedAt => $composableBuilder(
      column: $table.attemptedAt, builder: (column) => ColumnOrderings(column));

  $$StoriesTableOrderingComposer get storyId {
    final $$StoriesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.storyId,
        referencedTable: $db.stories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StoriesTableOrderingComposer(
              $db: $db,
              $table: $db.stories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$QuizAttemptsTableAnnotationComposer
    extends Composer<_$AppDatabase, $QuizAttemptsTable> {
  $$QuizAttemptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);

  GeneratedColumn<int> get totalQuestions => $composableBuilder(
      column: $table.totalQuestions, builder: (column) => column);

  GeneratedColumn<DateTime> get attemptedAt => $composableBuilder(
      column: $table.attemptedAt, builder: (column) => column);

  $$StoriesTableAnnotationComposer get storyId {
    final $$StoriesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.storyId,
        referencedTable: $db.stories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StoriesTableAnnotationComposer(
              $db: $db,
              $table: $db.stories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$QuizAttemptsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $QuizAttemptsTable,
    QuizAttempt,
    $$QuizAttemptsTableFilterComposer,
    $$QuizAttemptsTableOrderingComposer,
    $$QuizAttemptsTableAnnotationComposer,
    $$QuizAttemptsTableCreateCompanionBuilder,
    $$QuizAttemptsTableUpdateCompanionBuilder,
    (QuizAttempt, $$QuizAttemptsTableReferences),
    QuizAttempt,
    PrefetchHooks Function({bool storyId})> {
  $$QuizAttemptsTableTableManager(_$AppDatabase db, $QuizAttemptsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuizAttemptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QuizAttemptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QuizAttemptsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> storyId = const Value.absent(),
            Value<int> score = const Value.absent(),
            Value<int> totalQuestions = const Value.absent(),
            Value<DateTime> attemptedAt = const Value.absent(),
          }) =>
              QuizAttemptsCompanion(
            id: id,
            storyId: storyId,
            score: score,
            totalQuestions: totalQuestions,
            attemptedAt: attemptedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int storyId,
            required int score,
            required int totalQuestions,
            Value<DateTime> attemptedAt = const Value.absent(),
          }) =>
              QuizAttemptsCompanion.insert(
            id: id,
            storyId: storyId,
            score: score,
            totalQuestions: totalQuestions,
            attemptedAt: attemptedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$QuizAttemptsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({storyId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                      dynamic>>(state) {
                if (storyId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.storyId,
                    referencedTable:
                        $$QuizAttemptsTableReferences._storyIdTable(db),
                    referencedColumn:
                        $$QuizAttemptsTableReferences._storyIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$QuizAttemptsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $QuizAttemptsTable,
    QuizAttempt,
    $$QuizAttemptsTableFilterComposer,
    $$QuizAttemptsTableOrderingComposer,
    $$QuizAttemptsTableAnnotationComposer,
    $$QuizAttemptsTableCreateCompanionBuilder,
    $$QuizAttemptsTableUpdateCompanionBuilder,
    (QuizAttempt, $$QuizAttemptsTableReferences),
    QuizAttempt,
    PrefetchHooks Function({bool storyId})>;
typedef $$AppSettingsTableCreateCompanionBuilder = AppSettingsCompanion
    Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$AppSettingsTableUpdateCompanionBuilder = AppSettingsCompanion
    Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnFilters(column));
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnOrderings(column));
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppSettingsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AppSettingsTable,
    AppSetting,
    $$AppSettingsTableFilterComposer,
    $$AppSettingsTableOrderingComposer,
    $$AppSettingsTableAnnotationComposer,
    $$AppSettingsTableCreateCompanionBuilder,
    $$AppSettingsTableUpdateCompanionBuilder,
    (AppSetting, BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>),
    AppSetting,
    PrefetchHooks Function()> {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AppSettingsCompanion(
            key: key,
            value: value,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) =>
              AppSettingsCompanion.insert(
            key: key,
            value: value,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AppSettingsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AppSettingsTable,
    AppSetting,
    $$AppSettingsTableFilterComposer,
    $$AppSettingsTableOrderingComposer,
    $$AppSettingsTableAnnotationComposer,
    $$AppSettingsTableCreateCompanionBuilder,
    $$AppSettingsTableUpdateCompanionBuilder,
    (AppSetting, BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>),
    AppSetting,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AuthorsTableTableManager get authors =>
      $$AuthorsTableTableManager(_db, _db.authors);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$LanguagesTableTableManager get languages =>
      $$LanguagesTableTableManager(_db, _db.languages);
  $$StoriesTableTableManager get stories =>
      $$StoriesTableTableManager(_db, _db.stories);
  $$StoryPagesTableTableManager get storyPages =>
      $$StoryPagesTableTableManager(_db, _db.storyPages);
  $$StoryKeywordsTableTableManager get storyKeywords =>
      $$StoryKeywordsTableTableManager(_db, _db.storyKeywords);
  $$VocabularyWordsTableTableManager get vocabularyWords =>
      $$VocabularyWordsTableTableManager(_db, _db.vocabularyWords);
  $$StoryVocabularyTableTableManager get storyVocabulary =>
      $$StoryVocabularyTableTableManager(_db, _db.storyVocabulary);
  $$QuizzesTableTableManager get quizzes =>
      $$QuizzesTableTableManager(_db, _db.quizzes);
  $$QuizQuestionsTableTableManager get quizQuestions =>
      $$QuizQuestionsTableTableManager(_db, _db.quizQuestions);
  $$QuizOptionsTableTableManager get quizOptions =>
      $$QuizOptionsTableTableManager(_db, _db.quizOptions);
  $$StoryProgressTableTableManager get storyProgress =>
      $$StoryProgressTableTableManager(_db, _db.storyProgress);
  $$BookmarksTableTableManager get bookmarks =>
      $$BookmarksTableTableManager(_db, _db.bookmarks);
  $$CollectionsTableTableManager get collections =>
      $$CollectionsTableTableManager(_db, _db.collections);
  $$CollectionStoriesTableTableManager get collectionStories =>
      $$CollectionStoriesTableTableManager(_db, _db.collectionStories);
  $$AchievementsTableTableManager get achievements =>
      $$AchievementsTableTableManager(_db, _db.achievements);
  $$UserAchievementsTableTableManager get userAchievements =>
      $$UserAchievementsTableTableManager(_db, _db.userAchievements);
  $$QuizAttemptsTableTableManager get quizAttempts =>
      $$QuizAttemptsTableTableManager(_db, _db.quizAttempts);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
}
