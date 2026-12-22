// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $FiscalYearsTable extends FiscalYears
    with TableInfo<$FiscalYearsTable, FiscalYear> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FiscalYearsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<int> isActive = GeneratedColumn<int>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [id, title, isActive];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fiscal_years';
  @override
  VerificationContext validateIntegrity(
    Insertable<FiscalYear> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FiscalYear map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FiscalYear(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_active'],
      )!,
    );
  }

  @override
  $FiscalYearsTable createAlias(String alias) {
    return $FiscalYearsTable(attachedDatabase, alias);
  }
}

class FiscalYear extends DataClass implements Insertable<FiscalYear> {
  final int id;
  final String title;
  final int isActive;
  const FiscalYear({
    required this.id,
    required this.title,
    required this.isActive,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['is_active'] = Variable<int>(isActive);
    return map;
  }

  FiscalYearsCompanion toCompanion(bool nullToAbsent) {
    return FiscalYearsCompanion(
      id: Value(id),
      title: Value(title),
      isActive: Value(isActive),
    );
  }

  factory FiscalYear.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FiscalYear(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      isActive: serializer.fromJson<int>(json['isActive']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'isActive': serializer.toJson<int>(isActive),
    };
  }

  FiscalYear copyWith({int? id, String? title, int? isActive}) => FiscalYear(
    id: id ?? this.id,
    title: title ?? this.title,
    isActive: isActive ?? this.isActive,
  );
  FiscalYear copyWithCompanion(FiscalYearsCompanion data) {
    return FiscalYear(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FiscalYear(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('isActive: $isActive')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, title, isActive);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FiscalYear &&
          other.id == this.id &&
          other.title == this.title &&
          other.isActive == this.isActive);
}

class FiscalYearsCompanion extends UpdateCompanion<FiscalYear> {
  final Value<int> id;
  final Value<String> title;
  final Value<int> isActive;
  const FiscalYearsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.isActive = const Value.absent(),
  });
  FiscalYearsCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    this.isActive = const Value.absent(),
  }) : title = Value(title);
  static Insertable<FiscalYear> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<int>? isActive,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (isActive != null) 'is_active': isActive,
    });
  }

  FiscalYearsCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<int>? isActive,
  }) {
    return FiscalYearsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<int>(isActive.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FiscalYearsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('isActive: $isActive')
          ..write(')'))
        .toString();
  }
}

class $DesignsTable extends Designs with TableInfo<$DesignsTable, Design> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DesignsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _fiscalYearIdMeta = const VerificationMeta(
    'fiscalYearId',
  );
  @override
  late final GeneratedColumn<int> fiscalYearId = GeneratedColumn<int>(
    'fiscal_year_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES fiscal_years (id)',
    ),
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _shortTitleMeta = const VerificationMeta(
    'shortTitle',
  );
  @override
  late final GeneratedColumn<String> shortTitle = GeneratedColumn<String>(
    'short_title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    fiscalYearId,
    code,
    title,
    shortTitle,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'designs';
  @override
  VerificationContext validateIntegrity(
    Insertable<Design> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('fiscal_year_id')) {
      context.handle(
        _fiscalYearIdMeta,
        fiscalYearId.isAcceptableOrUnknown(
          data['fiscal_year_id']!,
          _fiscalYearIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fiscalYearIdMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('short_title')) {
      context.handle(
        _shortTitleMeta,
        shortTitle.isAcceptableOrUnknown(data['short_title']!, _shortTitleMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Design map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Design(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      fiscalYearId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fiscal_year_id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      shortTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}short_title'],
      ),
    );
  }

  @override
  $DesignsTable createAlias(String alias) {
    return $DesignsTable(attachedDatabase, alias);
  }
}

class Design extends DataClass implements Insertable<Design> {
  final int id;
  final int fiscalYearId;
  final String? code;
  final String title;
  final String? shortTitle;
  const Design({
    required this.id,
    required this.fiscalYearId,
    this.code,
    required this.title,
    this.shortTitle,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['fiscal_year_id'] = Variable<int>(fiscalYearId);
    if (!nullToAbsent || code != null) {
      map['code'] = Variable<String>(code);
    }
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || shortTitle != null) {
      map['short_title'] = Variable<String>(shortTitle);
    }
    return map;
  }

  DesignsCompanion toCompanion(bool nullToAbsent) {
    return DesignsCompanion(
      id: Value(id),
      fiscalYearId: Value(fiscalYearId),
      code: code == null && nullToAbsent ? const Value.absent() : Value(code),
      title: Value(title),
      shortTitle: shortTitle == null && nullToAbsent
          ? const Value.absent()
          : Value(shortTitle),
    );
  }

  factory Design.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Design(
      id: serializer.fromJson<int>(json['id']),
      fiscalYearId: serializer.fromJson<int>(json['fiscalYearId']),
      code: serializer.fromJson<String?>(json['code']),
      title: serializer.fromJson<String>(json['title']),
      shortTitle: serializer.fromJson<String?>(json['shortTitle']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'fiscalYearId': serializer.toJson<int>(fiscalYearId),
      'code': serializer.toJson<String?>(code),
      'title': serializer.toJson<String>(title),
      'shortTitle': serializer.toJson<String?>(shortTitle),
    };
  }

  Design copyWith({
    int? id,
    int? fiscalYearId,
    Value<String?> code = const Value.absent(),
    String? title,
    Value<String?> shortTitle = const Value.absent(),
  }) => Design(
    id: id ?? this.id,
    fiscalYearId: fiscalYearId ?? this.fiscalYearId,
    code: code.present ? code.value : this.code,
    title: title ?? this.title,
    shortTitle: shortTitle.present ? shortTitle.value : this.shortTitle,
  );
  Design copyWithCompanion(DesignsCompanion data) {
    return Design(
      id: data.id.present ? data.id.value : this.id,
      fiscalYearId: data.fiscalYearId.present
          ? data.fiscalYearId.value
          : this.fiscalYearId,
      code: data.code.present ? data.code.value : this.code,
      title: data.title.present ? data.title.value : this.title,
      shortTitle: data.shortTitle.present
          ? data.shortTitle.value
          : this.shortTitle,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Design(')
          ..write('id: $id, ')
          ..write('fiscalYearId: $fiscalYearId, ')
          ..write('code: $code, ')
          ..write('title: $title, ')
          ..write('shortTitle: $shortTitle')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, fiscalYearId, code, title, shortTitle);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Design &&
          other.id == this.id &&
          other.fiscalYearId == this.fiscalYearId &&
          other.code == this.code &&
          other.title == this.title &&
          other.shortTitle == this.shortTitle);
}

class DesignsCompanion extends UpdateCompanion<Design> {
  final Value<int> id;
  final Value<int> fiscalYearId;
  final Value<String?> code;
  final Value<String> title;
  final Value<String?> shortTitle;
  const DesignsCompanion({
    this.id = const Value.absent(),
    this.fiscalYearId = const Value.absent(),
    this.code = const Value.absent(),
    this.title = const Value.absent(),
    this.shortTitle = const Value.absent(),
  });
  DesignsCompanion.insert({
    this.id = const Value.absent(),
    required int fiscalYearId,
    this.code = const Value.absent(),
    required String title,
    this.shortTitle = const Value.absent(),
  }) : fiscalYearId = Value(fiscalYearId),
       title = Value(title);
  static Insertable<Design> custom({
    Expression<int>? id,
    Expression<int>? fiscalYearId,
    Expression<String>? code,
    Expression<String>? title,
    Expression<String>? shortTitle,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fiscalYearId != null) 'fiscal_year_id': fiscalYearId,
      if (code != null) 'code': code,
      if (title != null) 'title': title,
      if (shortTitle != null) 'short_title': shortTitle,
    });
  }

  DesignsCompanion copyWith({
    Value<int>? id,
    Value<int>? fiscalYearId,
    Value<String?>? code,
    Value<String>? title,
    Value<String?>? shortTitle,
  }) {
    return DesignsCompanion(
      id: id ?? this.id,
      fiscalYearId: fiscalYearId ?? this.fiscalYearId,
      code: code ?? this.code,
      title: title ?? this.title,
      shortTitle: shortTitle ?? this.shortTitle,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (fiscalYearId.present) {
      map['fiscal_year_id'] = Variable<int>(fiscalYearId.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (shortTitle.present) {
      map['short_title'] = Variable<String>(shortTitle.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DesignsCompanion(')
          ..write('id: $id, ')
          ..write('fiscalYearId: $fiscalYearId, ')
          ..write('code: $code, ')
          ..write('title: $title, ')
          ..write('shortTitle: $shortTitle')
          ..write(')'))
        .toString();
  }
}

class $ProjectsTable extends Projects with TableInfo<$ProjectsTable, Project> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProjectsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _designIdMeta = const VerificationMeta(
    'designId',
  );
  @override
  late final GeneratedColumn<int> designId = GeneratedColumn<int>(
    'design_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES designs (id)',
    ),
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _shortTitleMeta = const VerificationMeta(
    'shortTitle',
  );
  @override
  late final GeneratedColumn<String> shortTitle = GeneratedColumn<String>(
    'short_title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _projectTypeMeta = const VerificationMeta(
    'projectType',
  );
  @override
  late final GeneratedColumn<String> projectType = GeneratedColumn<String>(
    'project_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _executionMethodMeta = const VerificationMeta(
    'executionMethod',
  );
  @override
  late final GeneratedColumn<String> executionMethod = GeneratedColumn<String>(
    'execution_method',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    designId,
    code,
    title,
    shortTitle,
    projectType,
    executionMethod,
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
    }
    if (data.containsKey('design_id')) {
      context.handle(
        _designIdMeta,
        designId.isAcceptableOrUnknown(data['design_id']!, _designIdMeta),
      );
    } else if (isInserting) {
      context.missing(_designIdMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('short_title')) {
      context.handle(
        _shortTitleMeta,
        shortTitle.isAcceptableOrUnknown(data['short_title']!, _shortTitleMeta),
      );
    }
    if (data.containsKey('project_type')) {
      context.handle(
        _projectTypeMeta,
        projectType.isAcceptableOrUnknown(
          data['project_type']!,
          _projectTypeMeta,
        ),
      );
    }
    if (data.containsKey('execution_method')) {
      context.handle(
        _executionMethodMeta,
        executionMethod.isAcceptableOrUnknown(
          data['execution_method']!,
          _executionMethodMeta,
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
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      designId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}design_id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      shortTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}short_title'],
      ),
      projectType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_type'],
      ),
      executionMethod: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}execution_method'],
      ),
    );
  }

  @override
  $ProjectsTable createAlias(String alias) {
    return $ProjectsTable(attachedDatabase, alias);
  }
}

class Project extends DataClass implements Insertable<Project> {
  final int id;
  final int designId;
  final String? code;
  final String title;
  final String? shortTitle;
  final String? projectType;
  final String? executionMethod;
  const Project({
    required this.id,
    required this.designId,
    this.code,
    required this.title,
    this.shortTitle,
    this.projectType,
    this.executionMethod,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['design_id'] = Variable<int>(designId);
    if (!nullToAbsent || code != null) {
      map['code'] = Variable<String>(code);
    }
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || shortTitle != null) {
      map['short_title'] = Variable<String>(shortTitle);
    }
    if (!nullToAbsent || projectType != null) {
      map['project_type'] = Variable<String>(projectType);
    }
    if (!nullToAbsent || executionMethod != null) {
      map['execution_method'] = Variable<String>(executionMethod);
    }
    return map;
  }

  ProjectsCompanion toCompanion(bool nullToAbsent) {
    return ProjectsCompanion(
      id: Value(id),
      designId: Value(designId),
      code: code == null && nullToAbsent ? const Value.absent() : Value(code),
      title: Value(title),
      shortTitle: shortTitle == null && nullToAbsent
          ? const Value.absent()
          : Value(shortTitle),
      projectType: projectType == null && nullToAbsent
          ? const Value.absent()
          : Value(projectType),
      executionMethod: executionMethod == null && nullToAbsent
          ? const Value.absent()
          : Value(executionMethod),
    );
  }

  factory Project.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Project(
      id: serializer.fromJson<int>(json['id']),
      designId: serializer.fromJson<int>(json['designId']),
      code: serializer.fromJson<String?>(json['code']),
      title: serializer.fromJson<String>(json['title']),
      shortTitle: serializer.fromJson<String?>(json['shortTitle']),
      projectType: serializer.fromJson<String?>(json['projectType']),
      executionMethod: serializer.fromJson<String?>(json['executionMethod']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'designId': serializer.toJson<int>(designId),
      'code': serializer.toJson<String?>(code),
      'title': serializer.toJson<String>(title),
      'shortTitle': serializer.toJson<String?>(shortTitle),
      'projectType': serializer.toJson<String?>(projectType),
      'executionMethod': serializer.toJson<String?>(executionMethod),
    };
  }

  Project copyWith({
    int? id,
    int? designId,
    Value<String?> code = const Value.absent(),
    String? title,
    Value<String?> shortTitle = const Value.absent(),
    Value<String?> projectType = const Value.absent(),
    Value<String?> executionMethod = const Value.absent(),
  }) => Project(
    id: id ?? this.id,
    designId: designId ?? this.designId,
    code: code.present ? code.value : this.code,
    title: title ?? this.title,
    shortTitle: shortTitle.present ? shortTitle.value : this.shortTitle,
    projectType: projectType.present ? projectType.value : this.projectType,
    executionMethod: executionMethod.present
        ? executionMethod.value
        : this.executionMethod,
  );
  Project copyWithCompanion(ProjectsCompanion data) {
    return Project(
      id: data.id.present ? data.id.value : this.id,
      designId: data.designId.present ? data.designId.value : this.designId,
      code: data.code.present ? data.code.value : this.code,
      title: data.title.present ? data.title.value : this.title,
      shortTitle: data.shortTitle.present
          ? data.shortTitle.value
          : this.shortTitle,
      projectType: data.projectType.present
          ? data.projectType.value
          : this.projectType,
      executionMethod: data.executionMethod.present
          ? data.executionMethod.value
          : this.executionMethod,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Project(')
          ..write('id: $id, ')
          ..write('designId: $designId, ')
          ..write('code: $code, ')
          ..write('title: $title, ')
          ..write('shortTitle: $shortTitle, ')
          ..write('projectType: $projectType, ')
          ..write('executionMethod: $executionMethod')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    designId,
    code,
    title,
    shortTitle,
    projectType,
    executionMethod,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Project &&
          other.id == this.id &&
          other.designId == this.designId &&
          other.code == this.code &&
          other.title == this.title &&
          other.shortTitle == this.shortTitle &&
          other.projectType == this.projectType &&
          other.executionMethod == this.executionMethod);
}

class ProjectsCompanion extends UpdateCompanion<Project> {
  final Value<int> id;
  final Value<int> designId;
  final Value<String?> code;
  final Value<String> title;
  final Value<String?> shortTitle;
  final Value<String?> projectType;
  final Value<String?> executionMethod;
  const ProjectsCompanion({
    this.id = const Value.absent(),
    this.designId = const Value.absent(),
    this.code = const Value.absent(),
    this.title = const Value.absent(),
    this.shortTitle = const Value.absent(),
    this.projectType = const Value.absent(),
    this.executionMethod = const Value.absent(),
  });
  ProjectsCompanion.insert({
    this.id = const Value.absent(),
    required int designId,
    this.code = const Value.absent(),
    required String title,
    this.shortTitle = const Value.absent(),
    this.projectType = const Value.absent(),
    this.executionMethod = const Value.absent(),
  }) : designId = Value(designId),
       title = Value(title);
  static Insertable<Project> custom({
    Expression<int>? id,
    Expression<int>? designId,
    Expression<String>? code,
    Expression<String>? title,
    Expression<String>? shortTitle,
    Expression<String>? projectType,
    Expression<String>? executionMethod,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (designId != null) 'design_id': designId,
      if (code != null) 'code': code,
      if (title != null) 'title': title,
      if (shortTitle != null) 'short_title': shortTitle,
      if (projectType != null) 'project_type': projectType,
      if (executionMethod != null) 'execution_method': executionMethod,
    });
  }

  ProjectsCompanion copyWith({
    Value<int>? id,
    Value<int>? designId,
    Value<String?>? code,
    Value<String>? title,
    Value<String?>? shortTitle,
    Value<String?>? projectType,
    Value<String?>? executionMethod,
  }) {
    return ProjectsCompanion(
      id: id ?? this.id,
      designId: designId ?? this.designId,
      code: code ?? this.code,
      title: title ?? this.title,
      shortTitle: shortTitle ?? this.shortTitle,
      projectType: projectType ?? this.projectType,
      executionMethod: executionMethod ?? this.executionMethod,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (designId.present) {
      map['design_id'] = Variable<int>(designId.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (shortTitle.present) {
      map['short_title'] = Variable<String>(shortTitle.value);
    }
    if (projectType.present) {
      map['project_type'] = Variable<String>(projectType.value);
    }
    if (executionMethod.present) {
      map['execution_method'] = Variable<String>(executionMethod.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProjectsCompanion(')
          ..write('id: $id, ')
          ..write('designId: $designId, ')
          ..write('code: $code, ')
          ..write('title: $title, ')
          ..write('shortTitle: $shortTitle, ')
          ..write('projectType: $projectType, ')
          ..write('executionMethod: $executionMethod')
          ..write(')'))
        .toString();
  }
}

class $ResourcesTable extends Resources
    with TableInfo<$ResourcesTable, Resource> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ResourcesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _shortTitleMeta = const VerificationMeta(
    'shortTitle',
  );
  @override
  late final GeneratedColumn<String> shortTitle = GeneratedColumn<String>(
    'short_title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, code, title, shortTitle];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'resources';
  @override
  VerificationContext validateIntegrity(
    Insertable<Resource> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('short_title')) {
      context.handle(
        _shortTitleMeta,
        shortTitle.isAcceptableOrUnknown(data['short_title']!, _shortTitleMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Resource map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Resource(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      shortTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}short_title'],
      ),
    );
  }

  @override
  $ResourcesTable createAlias(String alias) {
    return $ResourcesTable(attachedDatabase, alias);
  }
}

class Resource extends DataClass implements Insertable<Resource> {
  final int id;
  final String? code;
  final String title;
  final String? shortTitle;
  const Resource({
    required this.id,
    this.code,
    required this.title,
    this.shortTitle,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || code != null) {
      map['code'] = Variable<String>(code);
    }
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || shortTitle != null) {
      map['short_title'] = Variable<String>(shortTitle);
    }
    return map;
  }

  ResourcesCompanion toCompanion(bool nullToAbsent) {
    return ResourcesCompanion(
      id: Value(id),
      code: code == null && nullToAbsent ? const Value.absent() : Value(code),
      title: Value(title),
      shortTitle: shortTitle == null && nullToAbsent
          ? const Value.absent()
          : Value(shortTitle),
    );
  }

  factory Resource.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Resource(
      id: serializer.fromJson<int>(json['id']),
      code: serializer.fromJson<String?>(json['code']),
      title: serializer.fromJson<String>(json['title']),
      shortTitle: serializer.fromJson<String?>(json['shortTitle']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'code': serializer.toJson<String?>(code),
      'title': serializer.toJson<String>(title),
      'shortTitle': serializer.toJson<String?>(shortTitle),
    };
  }

  Resource copyWith({
    int? id,
    Value<String?> code = const Value.absent(),
    String? title,
    Value<String?> shortTitle = const Value.absent(),
  }) => Resource(
    id: id ?? this.id,
    code: code.present ? code.value : this.code,
    title: title ?? this.title,
    shortTitle: shortTitle.present ? shortTitle.value : this.shortTitle,
  );
  Resource copyWithCompanion(ResourcesCompanion data) {
    return Resource(
      id: data.id.present ? data.id.value : this.id,
      code: data.code.present ? data.code.value : this.code,
      title: data.title.present ? data.title.value : this.title,
      shortTitle: data.shortTitle.present
          ? data.shortTitle.value
          : this.shortTitle,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Resource(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('title: $title, ')
          ..write('shortTitle: $shortTitle')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, code, title, shortTitle);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Resource &&
          other.id == this.id &&
          other.code == this.code &&
          other.title == this.title &&
          other.shortTitle == this.shortTitle);
}

class ResourcesCompanion extends UpdateCompanion<Resource> {
  final Value<int> id;
  final Value<String?> code;
  final Value<String> title;
  final Value<String?> shortTitle;
  const ResourcesCompanion({
    this.id = const Value.absent(),
    this.code = const Value.absent(),
    this.title = const Value.absent(),
    this.shortTitle = const Value.absent(),
  });
  ResourcesCompanion.insert({
    this.id = const Value.absent(),
    this.code = const Value.absent(),
    required String title,
    this.shortTitle = const Value.absent(),
  }) : title = Value(title);
  static Insertable<Resource> custom({
    Expression<int>? id,
    Expression<String>? code,
    Expression<String>? title,
    Expression<String>? shortTitle,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (code != null) 'code': code,
      if (title != null) 'title': title,
      if (shortTitle != null) 'short_title': shortTitle,
    });
  }

  ResourcesCompanion copyWith({
    Value<int>? id,
    Value<String?>? code,
    Value<String>? title,
    Value<String?>? shortTitle,
  }) {
    return ResourcesCompanion(
      id: id ?? this.id,
      code: code ?? this.code,
      title: title ?? this.title,
      shortTitle: shortTitle ?? this.shortTitle,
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
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (shortTitle.present) {
      map['short_title'] = Variable<String>(shortTitle.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ResourcesCompanion(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('title: $title, ')
          ..write('shortTitle: $shortTitle')
          ..write(')'))
        .toString();
  }
}

class $FaslsTable extends Fasls with TableInfo<$FaslsTable, Fasl> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FaslsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _resourceIdMeta = const VerificationMeta(
    'resourceId',
  );
  @override
  late final GeneratedColumn<int> resourceId = GeneratedColumn<int>(
    'resource_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES resources (id)',
    ),
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _shortTitleMeta = const VerificationMeta(
    'shortTitle',
  );
  @override
  late final GeneratedColumn<String> shortTitle = GeneratedColumn<String>(
    'short_title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    resourceId,
    code,
    title,
    shortTitle,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fasls';
  @override
  VerificationContext validateIntegrity(
    Insertable<Fasl> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('resource_id')) {
      context.handle(
        _resourceIdMeta,
        resourceId.isAcceptableOrUnknown(data['resource_id']!, _resourceIdMeta),
      );
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('short_title')) {
      context.handle(
        _shortTitleMeta,
        shortTitle.isAcceptableOrUnknown(data['short_title']!, _shortTitleMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Fasl map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Fasl(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      resourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}resource_id'],
      ),
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      shortTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}short_title'],
      ),
    );
  }

  @override
  $FaslsTable createAlias(String alias) {
    return $FaslsTable(attachedDatabase, alias);
  }
}

class Fasl extends DataClass implements Insertable<Fasl> {
  final int id;
  final int? resourceId;
  final String? code;
  final String title;
  final String? shortTitle;
  const Fasl({
    required this.id,
    this.resourceId,
    this.code,
    required this.title,
    this.shortTitle,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || resourceId != null) {
      map['resource_id'] = Variable<int>(resourceId);
    }
    if (!nullToAbsent || code != null) {
      map['code'] = Variable<String>(code);
    }
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || shortTitle != null) {
      map['short_title'] = Variable<String>(shortTitle);
    }
    return map;
  }

  FaslsCompanion toCompanion(bool nullToAbsent) {
    return FaslsCompanion(
      id: Value(id),
      resourceId: resourceId == null && nullToAbsent
          ? const Value.absent()
          : Value(resourceId),
      code: code == null && nullToAbsent ? const Value.absent() : Value(code),
      title: Value(title),
      shortTitle: shortTitle == null && nullToAbsent
          ? const Value.absent()
          : Value(shortTitle),
    );
  }

  factory Fasl.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Fasl(
      id: serializer.fromJson<int>(json['id']),
      resourceId: serializer.fromJson<int?>(json['resourceId']),
      code: serializer.fromJson<String?>(json['code']),
      title: serializer.fromJson<String>(json['title']),
      shortTitle: serializer.fromJson<String?>(json['shortTitle']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'resourceId': serializer.toJson<int?>(resourceId),
      'code': serializer.toJson<String?>(code),
      'title': serializer.toJson<String>(title),
      'shortTitle': serializer.toJson<String?>(shortTitle),
    };
  }

  Fasl copyWith({
    int? id,
    Value<int?> resourceId = const Value.absent(),
    Value<String?> code = const Value.absent(),
    String? title,
    Value<String?> shortTitle = const Value.absent(),
  }) => Fasl(
    id: id ?? this.id,
    resourceId: resourceId.present ? resourceId.value : this.resourceId,
    code: code.present ? code.value : this.code,
    title: title ?? this.title,
    shortTitle: shortTitle.present ? shortTitle.value : this.shortTitle,
  );
  Fasl copyWithCompanion(FaslsCompanion data) {
    return Fasl(
      id: data.id.present ? data.id.value : this.id,
      resourceId: data.resourceId.present
          ? data.resourceId.value
          : this.resourceId,
      code: data.code.present ? data.code.value : this.code,
      title: data.title.present ? data.title.value : this.title,
      shortTitle: data.shortTitle.present
          ? data.shortTitle.value
          : this.shortTitle,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Fasl(')
          ..write('id: $id, ')
          ..write('resourceId: $resourceId, ')
          ..write('code: $code, ')
          ..write('title: $title, ')
          ..write('shortTitle: $shortTitle')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, resourceId, code, title, shortTitle);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Fasl &&
          other.id == this.id &&
          other.resourceId == this.resourceId &&
          other.code == this.code &&
          other.title == this.title &&
          other.shortTitle == this.shortTitle);
}

class FaslsCompanion extends UpdateCompanion<Fasl> {
  final Value<int> id;
  final Value<int?> resourceId;
  final Value<String?> code;
  final Value<String> title;
  final Value<String?> shortTitle;
  const FaslsCompanion({
    this.id = const Value.absent(),
    this.resourceId = const Value.absent(),
    this.code = const Value.absent(),
    this.title = const Value.absent(),
    this.shortTitle = const Value.absent(),
  });
  FaslsCompanion.insert({
    this.id = const Value.absent(),
    this.resourceId = const Value.absent(),
    this.code = const Value.absent(),
    required String title,
    this.shortTitle = const Value.absent(),
  }) : title = Value(title);
  static Insertable<Fasl> custom({
    Expression<int>? id,
    Expression<int>? resourceId,
    Expression<String>? code,
    Expression<String>? title,
    Expression<String>? shortTitle,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (resourceId != null) 'resource_id': resourceId,
      if (code != null) 'code': code,
      if (title != null) 'title': title,
      if (shortTitle != null) 'short_title': shortTitle,
    });
  }

  FaslsCompanion copyWith({
    Value<int>? id,
    Value<int?>? resourceId,
    Value<String?>? code,
    Value<String>? title,
    Value<String?>? shortTitle,
  }) {
    return FaslsCompanion(
      id: id ?? this.id,
      resourceId: resourceId ?? this.resourceId,
      code: code ?? this.code,
      title: title ?? this.title,
      shortTitle: shortTitle ?? this.shortTitle,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (resourceId.present) {
      map['resource_id'] = Variable<int>(resourceId.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (shortTitle.present) {
      map['short_title'] = Variable<String>(shortTitle.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FaslsCompanion(')
          ..write('id: $id, ')
          ..write('resourceId: $resourceId, ')
          ..write('code: $code, ')
          ..write('title: $title, ')
          ..write('shortTitle: $shortTitle')
          ..write(')'))
        .toString();
  }
}

class $PaymentTypesTable extends PaymentTypes
    with TableInfo<$PaymentTypesTable, PaymentType> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PaymentTypesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, title];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'payment_types';
  @override
  VerificationContext validateIntegrity(
    Insertable<PaymentType> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PaymentType map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PaymentType(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
    );
  }

  @override
  $PaymentTypesTable createAlias(String alias) {
    return $PaymentTypesTable(attachedDatabase, alias);
  }
}

class PaymentType extends DataClass implements Insertable<PaymentType> {
  final int id;
  final String title;
  const PaymentType({required this.id, required this.title});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    return map;
  }

  PaymentTypesCompanion toCompanion(bool nullToAbsent) {
    return PaymentTypesCompanion(id: Value(id), title: Value(title));
  }

  factory PaymentType.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PaymentType(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
    };
  }

  PaymentType copyWith({int? id, String? title}) =>
      PaymentType(id: id ?? this.id, title: title ?? this.title);
  PaymentType copyWithCompanion(PaymentTypesCompanion data) {
    return PaymentType(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PaymentType(')
          ..write('id: $id, ')
          ..write('title: $title')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, title);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PaymentType &&
          other.id == this.id &&
          other.title == this.title);
}

class PaymentTypesCompanion extends UpdateCompanion<PaymentType> {
  final Value<int> id;
  final Value<String> title;
  const PaymentTypesCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
  });
  PaymentTypesCompanion.insert({
    this.id = const Value.absent(),
    required String title,
  }) : title = Value(title);
  static Insertable<PaymentType> custom({
    Expression<int>? id,
    Expression<String>? title,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
    });
  }

  PaymentTypesCompanion copyWith({Value<int>? id, Value<String>? title}) {
    return PaymentTypesCompanion(id: id ?? this.id, title: title ?? this.title);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PaymentTypesCompanion(')
          ..write('id: $id, ')
          ..write('title: $title')
          ..write(')'))
        .toString();
  }
}

class $AllocationsTable extends Allocations
    with TableInfo<$AllocationsTable, Allocation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AllocationsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<int> projectId = GeneratedColumn<int>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES projects (id)',
    ),
  );
  static const VerificationMeta _resourceIdMeta = const VerificationMeta(
    'resourceId',
  );
  @override
  late final GeneratedColumn<int> resourceId = GeneratedColumn<int>(
    'resource_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES resources (id)',
    ),
  );
  static const VerificationMeta _faslIdMeta = const VerificationMeta('faslId');
  @override
  late final GeneratedColumn<int> faslId = GeneratedColumn<int>(
    'fasl_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES fasls (id)',
    ),
  );
  static const VerificationMeta _paymentTypeIdMeta = const VerificationMeta(
    'paymentTypeId',
  );
  @override
  late final GeneratedColumn<int> paymentTypeId = GeneratedColumn<int>(
    'payment_type_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES payment_types (id)',
    ),
  );
  static const VerificationMeta _allocationDateMeta = const VerificationMeta(
    'allocationDate',
  );
  @override
  late final GeneratedColumn<String> allocationDate = GeneratedColumn<String>(
    'allocation_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _letterNumberMeta = const VerificationMeta(
    'letterNumber',
  );
  @override
  late final GeneratedColumn<String> letterNumber = GeneratedColumn<String>(
    'letter_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isAmendmentMeta = const VerificationMeta(
    'isAmendment',
  );
  @override
  late final GeneratedColumn<int> isAmendment = GeneratedColumn<int>(
    'is_amendment',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    projectId,
    resourceId,
    faslId,
    paymentTypeId,
    allocationDate,
    letterNumber,
    amount,
    isAmendment,
    description,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'allocations';
  @override
  VerificationContext validateIntegrity(
    Insertable<Allocation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('resource_id')) {
      context.handle(
        _resourceIdMeta,
        resourceId.isAcceptableOrUnknown(data['resource_id']!, _resourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_resourceIdMeta);
    }
    if (data.containsKey('fasl_id')) {
      context.handle(
        _faslIdMeta,
        faslId.isAcceptableOrUnknown(data['fasl_id']!, _faslIdMeta),
      );
    } else if (isInserting) {
      context.missing(_faslIdMeta);
    }
    if (data.containsKey('payment_type_id')) {
      context.handle(
        _paymentTypeIdMeta,
        paymentTypeId.isAcceptableOrUnknown(
          data['payment_type_id']!,
          _paymentTypeIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_paymentTypeIdMeta);
    }
    if (data.containsKey('allocation_date')) {
      context.handle(
        _allocationDateMeta,
        allocationDate.isAcceptableOrUnknown(
          data['allocation_date']!,
          _allocationDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_allocationDateMeta);
    }
    if (data.containsKey('letter_number')) {
      context.handle(
        _letterNumberMeta,
        letterNumber.isAcceptableOrUnknown(
          data['letter_number']!,
          _letterNumberMeta,
        ),
      );
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('is_amendment')) {
      context.handle(
        _isAmendmentMeta,
        isAmendment.isAcceptableOrUnknown(
          data['is_amendment']!,
          _isAmendmentMeta,
        ),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Allocation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Allocation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}project_id'],
      )!,
      resourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}resource_id'],
      )!,
      faslId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fasl_id'],
      )!,
      paymentTypeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}payment_type_id'],
      )!,
      allocationDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}allocation_date'],
      )!,
      letterNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}letter_number'],
      ),
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      isAmendment: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_amendment'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
    );
  }

  @override
  $AllocationsTable createAlias(String alias) {
    return $AllocationsTable(attachedDatabase, alias);
  }
}

class Allocation extends DataClass implements Insertable<Allocation> {
  final int id;
  final int projectId;
  final int resourceId;
  final int faslId;
  final int paymentTypeId;
  final String allocationDate;
  final String? letterNumber;
  final double amount;
  final int isAmendment;
  final String? description;
  const Allocation({
    required this.id,
    required this.projectId,
    required this.resourceId,
    required this.faslId,
    required this.paymentTypeId,
    required this.allocationDate,
    this.letterNumber,
    required this.amount,
    required this.isAmendment,
    this.description,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['project_id'] = Variable<int>(projectId);
    map['resource_id'] = Variable<int>(resourceId);
    map['fasl_id'] = Variable<int>(faslId);
    map['payment_type_id'] = Variable<int>(paymentTypeId);
    map['allocation_date'] = Variable<String>(allocationDate);
    if (!nullToAbsent || letterNumber != null) {
      map['letter_number'] = Variable<String>(letterNumber);
    }
    map['amount'] = Variable<double>(amount);
    map['is_amendment'] = Variable<int>(isAmendment);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    return map;
  }

  AllocationsCompanion toCompanion(bool nullToAbsent) {
    return AllocationsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      resourceId: Value(resourceId),
      faslId: Value(faslId),
      paymentTypeId: Value(paymentTypeId),
      allocationDate: Value(allocationDate),
      letterNumber: letterNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(letterNumber),
      amount: Value(amount),
      isAmendment: Value(isAmendment),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
    );
  }

  factory Allocation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Allocation(
      id: serializer.fromJson<int>(json['id']),
      projectId: serializer.fromJson<int>(json['projectId']),
      resourceId: serializer.fromJson<int>(json['resourceId']),
      faslId: serializer.fromJson<int>(json['faslId']),
      paymentTypeId: serializer.fromJson<int>(json['paymentTypeId']),
      allocationDate: serializer.fromJson<String>(json['allocationDate']),
      letterNumber: serializer.fromJson<String?>(json['letterNumber']),
      amount: serializer.fromJson<double>(json['amount']),
      isAmendment: serializer.fromJson<int>(json['isAmendment']),
      description: serializer.fromJson<String?>(json['description']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'projectId': serializer.toJson<int>(projectId),
      'resourceId': serializer.toJson<int>(resourceId),
      'faslId': serializer.toJson<int>(faslId),
      'paymentTypeId': serializer.toJson<int>(paymentTypeId),
      'allocationDate': serializer.toJson<String>(allocationDate),
      'letterNumber': serializer.toJson<String?>(letterNumber),
      'amount': serializer.toJson<double>(amount),
      'isAmendment': serializer.toJson<int>(isAmendment),
      'description': serializer.toJson<String?>(description),
    };
  }

  Allocation copyWith({
    int? id,
    int? projectId,
    int? resourceId,
    int? faslId,
    int? paymentTypeId,
    String? allocationDate,
    Value<String?> letterNumber = const Value.absent(),
    double? amount,
    int? isAmendment,
    Value<String?> description = const Value.absent(),
  }) => Allocation(
    id: id ?? this.id,
    projectId: projectId ?? this.projectId,
    resourceId: resourceId ?? this.resourceId,
    faslId: faslId ?? this.faslId,
    paymentTypeId: paymentTypeId ?? this.paymentTypeId,
    allocationDate: allocationDate ?? this.allocationDate,
    letterNumber: letterNumber.present ? letterNumber.value : this.letterNumber,
    amount: amount ?? this.amount,
    isAmendment: isAmendment ?? this.isAmendment,
    description: description.present ? description.value : this.description,
  );
  Allocation copyWithCompanion(AllocationsCompanion data) {
    return Allocation(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      resourceId: data.resourceId.present
          ? data.resourceId.value
          : this.resourceId,
      faslId: data.faslId.present ? data.faslId.value : this.faslId,
      paymentTypeId: data.paymentTypeId.present
          ? data.paymentTypeId.value
          : this.paymentTypeId,
      allocationDate: data.allocationDate.present
          ? data.allocationDate.value
          : this.allocationDate,
      letterNumber: data.letterNumber.present
          ? data.letterNumber.value
          : this.letterNumber,
      amount: data.amount.present ? data.amount.value : this.amount,
      isAmendment: data.isAmendment.present
          ? data.isAmendment.value
          : this.isAmendment,
      description: data.description.present
          ? data.description.value
          : this.description,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Allocation(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('resourceId: $resourceId, ')
          ..write('faslId: $faslId, ')
          ..write('paymentTypeId: $paymentTypeId, ')
          ..write('allocationDate: $allocationDate, ')
          ..write('letterNumber: $letterNumber, ')
          ..write('amount: $amount, ')
          ..write('isAmendment: $isAmendment, ')
          ..write('description: $description')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    projectId,
    resourceId,
    faslId,
    paymentTypeId,
    allocationDate,
    letterNumber,
    amount,
    isAmendment,
    description,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Allocation &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.resourceId == this.resourceId &&
          other.faslId == this.faslId &&
          other.paymentTypeId == this.paymentTypeId &&
          other.allocationDate == this.allocationDate &&
          other.letterNumber == this.letterNumber &&
          other.amount == this.amount &&
          other.isAmendment == this.isAmendment &&
          other.description == this.description);
}

class AllocationsCompanion extends UpdateCompanion<Allocation> {
  final Value<int> id;
  final Value<int> projectId;
  final Value<int> resourceId;
  final Value<int> faslId;
  final Value<int> paymentTypeId;
  final Value<String> allocationDate;
  final Value<String?> letterNumber;
  final Value<double> amount;
  final Value<int> isAmendment;
  final Value<String?> description;
  const AllocationsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.resourceId = const Value.absent(),
    this.faslId = const Value.absent(),
    this.paymentTypeId = const Value.absent(),
    this.allocationDate = const Value.absent(),
    this.letterNumber = const Value.absent(),
    this.amount = const Value.absent(),
    this.isAmendment = const Value.absent(),
    this.description = const Value.absent(),
  });
  AllocationsCompanion.insert({
    this.id = const Value.absent(),
    required int projectId,
    required int resourceId,
    required int faslId,
    required int paymentTypeId,
    required String allocationDate,
    this.letterNumber = const Value.absent(),
    required double amount,
    this.isAmendment = const Value.absent(),
    this.description = const Value.absent(),
  }) : projectId = Value(projectId),
       resourceId = Value(resourceId),
       faslId = Value(faslId),
       paymentTypeId = Value(paymentTypeId),
       allocationDate = Value(allocationDate),
       amount = Value(amount);
  static Insertable<Allocation> custom({
    Expression<int>? id,
    Expression<int>? projectId,
    Expression<int>? resourceId,
    Expression<int>? faslId,
    Expression<int>? paymentTypeId,
    Expression<String>? allocationDate,
    Expression<String>? letterNumber,
    Expression<double>? amount,
    Expression<int>? isAmendment,
    Expression<String>? description,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (resourceId != null) 'resource_id': resourceId,
      if (faslId != null) 'fasl_id': faslId,
      if (paymentTypeId != null) 'payment_type_id': paymentTypeId,
      if (allocationDate != null) 'allocation_date': allocationDate,
      if (letterNumber != null) 'letter_number': letterNumber,
      if (amount != null) 'amount': amount,
      if (isAmendment != null) 'is_amendment': isAmendment,
      if (description != null) 'description': description,
    });
  }

  AllocationsCompanion copyWith({
    Value<int>? id,
    Value<int>? projectId,
    Value<int>? resourceId,
    Value<int>? faslId,
    Value<int>? paymentTypeId,
    Value<String>? allocationDate,
    Value<String?>? letterNumber,
    Value<double>? amount,
    Value<int>? isAmendment,
    Value<String?>? description,
  }) {
    return AllocationsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      resourceId: resourceId ?? this.resourceId,
      faslId: faslId ?? this.faslId,
      paymentTypeId: paymentTypeId ?? this.paymentTypeId,
      allocationDate: allocationDate ?? this.allocationDate,
      letterNumber: letterNumber ?? this.letterNumber,
      amount: amount ?? this.amount,
      isAmendment: isAmendment ?? this.isAmendment,
      description: description ?? this.description,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<int>(projectId.value);
    }
    if (resourceId.present) {
      map['resource_id'] = Variable<int>(resourceId.value);
    }
    if (faslId.present) {
      map['fasl_id'] = Variable<int>(faslId.value);
    }
    if (paymentTypeId.present) {
      map['payment_type_id'] = Variable<int>(paymentTypeId.value);
    }
    if (allocationDate.present) {
      map['allocation_date'] = Variable<String>(allocationDate.value);
    }
    if (letterNumber.present) {
      map['letter_number'] = Variable<String>(letterNumber.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (isAmendment.present) {
      map['is_amendment'] = Variable<int>(isAmendment.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AllocationsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('resourceId: $resourceId, ')
          ..write('faslId: $faslId, ')
          ..write('paymentTypeId: $paymentTypeId, ')
          ..write('allocationDate: $allocationDate, ')
          ..write('letterNumber: $letterNumber, ')
          ..write('amount: $amount, ')
          ..write('isAmendment: $isAmendment, ')
          ..write('description: $description')
          ..write(')'))
        .toString();
  }
}

class $PersonsTable extends Persons with TableInfo<$PersonsTable, Person> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PersonsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _fullNameMeta = const VerificationMeta(
    'fullName',
  );
  @override
  late final GeneratedColumn<String> fullName = GeneratedColumn<String>(
    'full_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nationalIdMeta = const VerificationMeta(
    'nationalId',
  );
  @override
  late final GeneratedColumn<String> nationalId = GeneratedColumn<String>(
    'national_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _personTypeMeta = const VerificationMeta(
    'personType',
  );
  @override
  late final GeneratedColumn<String> personType = GeneratedColumn<String>(
    'person_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _commentsMeta = const VerificationMeta(
    'comments',
  );
  @override
  late final GeneratedColumn<String> comments = GeneratedColumn<String>(
    'comments',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    fullName,
    nationalId,
    personType,
    comments,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'persons';
  @override
  VerificationContext validateIntegrity(
    Insertable<Person> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('full_name')) {
      context.handle(
        _fullNameMeta,
        fullName.isAcceptableOrUnknown(data['full_name']!, _fullNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fullNameMeta);
    }
    if (data.containsKey('national_id')) {
      context.handle(
        _nationalIdMeta,
        nationalId.isAcceptableOrUnknown(data['national_id']!, _nationalIdMeta),
      );
    }
    if (data.containsKey('person_type')) {
      context.handle(
        _personTypeMeta,
        personType.isAcceptableOrUnknown(data['person_type']!, _personTypeMeta),
      );
    }
    if (data.containsKey('comments')) {
      context.handle(
        _commentsMeta,
        comments.isAcceptableOrUnknown(data['comments']!, _commentsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Person map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Person(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      fullName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}full_name'],
      )!,
      nationalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}national_id'],
      ),
      personType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_type'],
      ),
      comments: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comments'],
      ),
    );
  }

  @override
  $PersonsTable createAlias(String alias) {
    return $PersonsTable(attachedDatabase, alias);
  }
}

class Person extends DataClass implements Insertable<Person> {
  final int id;
  final String fullName;
  final String? nationalId;
  final String? personType;
  final String? comments;
  const Person({
    required this.id,
    required this.fullName,
    this.nationalId,
    this.personType,
    this.comments,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['full_name'] = Variable<String>(fullName);
    if (!nullToAbsent || nationalId != null) {
      map['national_id'] = Variable<String>(nationalId);
    }
    if (!nullToAbsent || personType != null) {
      map['person_type'] = Variable<String>(personType);
    }
    if (!nullToAbsent || comments != null) {
      map['comments'] = Variable<String>(comments);
    }
    return map;
  }

  PersonsCompanion toCompanion(bool nullToAbsent) {
    return PersonsCompanion(
      id: Value(id),
      fullName: Value(fullName),
      nationalId: nationalId == null && nullToAbsent
          ? const Value.absent()
          : Value(nationalId),
      personType: personType == null && nullToAbsent
          ? const Value.absent()
          : Value(personType),
      comments: comments == null && nullToAbsent
          ? const Value.absent()
          : Value(comments),
    );
  }

  factory Person.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Person(
      id: serializer.fromJson<int>(json['id']),
      fullName: serializer.fromJson<String>(json['fullName']),
      nationalId: serializer.fromJson<String?>(json['nationalId']),
      personType: serializer.fromJson<String?>(json['personType']),
      comments: serializer.fromJson<String?>(json['comments']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'fullName': serializer.toJson<String>(fullName),
      'nationalId': serializer.toJson<String?>(nationalId),
      'personType': serializer.toJson<String?>(personType),
      'comments': serializer.toJson<String?>(comments),
    };
  }

  Person copyWith({
    int? id,
    String? fullName,
    Value<String?> nationalId = const Value.absent(),
    Value<String?> personType = const Value.absent(),
    Value<String?> comments = const Value.absent(),
  }) => Person(
    id: id ?? this.id,
    fullName: fullName ?? this.fullName,
    nationalId: nationalId.present ? nationalId.value : this.nationalId,
    personType: personType.present ? personType.value : this.personType,
    comments: comments.present ? comments.value : this.comments,
  );
  Person copyWithCompanion(PersonsCompanion data) {
    return Person(
      id: data.id.present ? data.id.value : this.id,
      fullName: data.fullName.present ? data.fullName.value : this.fullName,
      nationalId: data.nationalId.present
          ? data.nationalId.value
          : this.nationalId,
      personType: data.personType.present
          ? data.personType.value
          : this.personType,
      comments: data.comments.present ? data.comments.value : this.comments,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Person(')
          ..write('id: $id, ')
          ..write('fullName: $fullName, ')
          ..write('nationalId: $nationalId, ')
          ..write('personType: $personType, ')
          ..write('comments: $comments')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, fullName, nationalId, personType, comments);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Person &&
          other.id == this.id &&
          other.fullName == this.fullName &&
          other.nationalId == this.nationalId &&
          other.personType == this.personType &&
          other.comments == this.comments);
}

class PersonsCompanion extends UpdateCompanion<Person> {
  final Value<int> id;
  final Value<String> fullName;
  final Value<String?> nationalId;
  final Value<String?> personType;
  final Value<String?> comments;
  const PersonsCompanion({
    this.id = const Value.absent(),
    this.fullName = const Value.absent(),
    this.nationalId = const Value.absent(),
    this.personType = const Value.absent(),
    this.comments = const Value.absent(),
  });
  PersonsCompanion.insert({
    this.id = const Value.absent(),
    required String fullName,
    this.nationalId = const Value.absent(),
    this.personType = const Value.absent(),
    this.comments = const Value.absent(),
  }) : fullName = Value(fullName);
  static Insertable<Person> custom({
    Expression<int>? id,
    Expression<String>? fullName,
    Expression<String>? nationalId,
    Expression<String>? personType,
    Expression<String>? comments,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fullName != null) 'full_name': fullName,
      if (nationalId != null) 'national_id': nationalId,
      if (personType != null) 'person_type': personType,
      if (comments != null) 'comments': comments,
    });
  }

  PersonsCompanion copyWith({
    Value<int>? id,
    Value<String>? fullName,
    Value<String?>? nationalId,
    Value<String?>? personType,
    Value<String?>? comments,
  }) {
    return PersonsCompanion(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      nationalId: nationalId ?? this.nationalId,
      personType: personType ?? this.personType,
      comments: comments ?? this.comments,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (fullName.present) {
      map['full_name'] = Variable<String>(fullName.value);
    }
    if (nationalId.present) {
      map['national_id'] = Variable<String>(nationalId.value);
    }
    if (personType.present) {
      map['person_type'] = Variable<String>(personType.value);
    }
    if (comments.present) {
      map['comments'] = Variable<String>(comments.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PersonsCompanion(')
          ..write('id: $id, ')
          ..write('fullName: $fullName, ')
          ..write('nationalId: $nationalId, ')
          ..write('personType: $personType, ')
          ..write('comments: $comments')
          ..write(')'))
        .toString();
  }
}

class $AccountsTable extends Accounts with TableInfo<$AccountsTable, Account> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _personIdMeta = const VerificationMeta(
    'personId',
  );
  @override
  late final GeneratedColumn<int> personId = GeneratedColumn<int>(
    'person_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES persons (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _bankNameMeta = const VerificationMeta(
    'bankName',
  );
  @override
  late final GeneratedColumn<String> bankName = GeneratedColumn<String>(
    'bank_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountNumberMeta = const VerificationMeta(
    'accountNumber',
  );
  @override
  late final GeneratedColumn<String> accountNumber = GeneratedColumn<String>(
    'account_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shebaNumberMeta = const VerificationMeta(
    'shebaNumber',
  );
  @override
  late final GeneratedColumn<String> shebaNumber = GeneratedColumn<String>(
    'sheba_number',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _commentsMeta = const VerificationMeta(
    'comments',
  );
  @override
  late final GeneratedColumn<String> comments = GeneratedColumn<String>(
    'comments',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    personId,
    bankName,
    accountNumber,
    shebaNumber,
    comments,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'accounts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Account> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('person_id')) {
      context.handle(
        _personIdMeta,
        personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta),
      );
    } else if (isInserting) {
      context.missing(_personIdMeta);
    }
    if (data.containsKey('bank_name')) {
      context.handle(
        _bankNameMeta,
        bankName.isAcceptableOrUnknown(data['bank_name']!, _bankNameMeta),
      );
    } else if (isInserting) {
      context.missing(_bankNameMeta);
    }
    if (data.containsKey('account_number')) {
      context.handle(
        _accountNumberMeta,
        accountNumber.isAcceptableOrUnknown(
          data['account_number']!,
          _accountNumberMeta,
        ),
      );
    }
    if (data.containsKey('sheba_number')) {
      context.handle(
        _shebaNumberMeta,
        shebaNumber.isAcceptableOrUnknown(
          data['sheba_number']!,
          _shebaNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_shebaNumberMeta);
    }
    if (data.containsKey('comments')) {
      context.handle(
        _commentsMeta,
        comments.isAcceptableOrUnknown(data['comments']!, _commentsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Account map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Account(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}person_id'],
      )!,
      bankName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bank_name'],
      )!,
      accountNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_number'],
      ),
      shebaNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sheba_number'],
      )!,
      comments: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comments'],
      ),
    );
  }

  @override
  $AccountsTable createAlias(String alias) {
    return $AccountsTable(attachedDatabase, alias);
  }
}

class Account extends DataClass implements Insertable<Account> {
  final int id;
  final int personId;
  final String bankName;
  final String? accountNumber;
  final String shebaNumber;
  final String? comments;
  const Account({
    required this.id,
    required this.personId,
    required this.bankName,
    this.accountNumber,
    required this.shebaNumber,
    this.comments,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['person_id'] = Variable<int>(personId);
    map['bank_name'] = Variable<String>(bankName);
    if (!nullToAbsent || accountNumber != null) {
      map['account_number'] = Variable<String>(accountNumber);
    }
    map['sheba_number'] = Variable<String>(shebaNumber);
    if (!nullToAbsent || comments != null) {
      map['comments'] = Variable<String>(comments);
    }
    return map;
  }

  AccountsCompanion toCompanion(bool nullToAbsent) {
    return AccountsCompanion(
      id: Value(id),
      personId: Value(personId),
      bankName: Value(bankName),
      accountNumber: accountNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(accountNumber),
      shebaNumber: Value(shebaNumber),
      comments: comments == null && nullToAbsent
          ? const Value.absent()
          : Value(comments),
    );
  }

  factory Account.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Account(
      id: serializer.fromJson<int>(json['id']),
      personId: serializer.fromJson<int>(json['personId']),
      bankName: serializer.fromJson<String>(json['bankName']),
      accountNumber: serializer.fromJson<String?>(json['accountNumber']),
      shebaNumber: serializer.fromJson<String>(json['shebaNumber']),
      comments: serializer.fromJson<String?>(json['comments']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'personId': serializer.toJson<int>(personId),
      'bankName': serializer.toJson<String>(bankName),
      'accountNumber': serializer.toJson<String?>(accountNumber),
      'shebaNumber': serializer.toJson<String>(shebaNumber),
      'comments': serializer.toJson<String?>(comments),
    };
  }

  Account copyWith({
    int? id,
    int? personId,
    String? bankName,
    Value<String?> accountNumber = const Value.absent(),
    String? shebaNumber,
    Value<String?> comments = const Value.absent(),
  }) => Account(
    id: id ?? this.id,
    personId: personId ?? this.personId,
    bankName: bankName ?? this.bankName,
    accountNumber: accountNumber.present
        ? accountNumber.value
        : this.accountNumber,
    shebaNumber: shebaNumber ?? this.shebaNumber,
    comments: comments.present ? comments.value : this.comments,
  );
  Account copyWithCompanion(AccountsCompanion data) {
    return Account(
      id: data.id.present ? data.id.value : this.id,
      personId: data.personId.present ? data.personId.value : this.personId,
      bankName: data.bankName.present ? data.bankName.value : this.bankName,
      accountNumber: data.accountNumber.present
          ? data.accountNumber.value
          : this.accountNumber,
      shebaNumber: data.shebaNumber.present
          ? data.shebaNumber.value
          : this.shebaNumber,
      comments: data.comments.present ? data.comments.value : this.comments,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Account(')
          ..write('id: $id, ')
          ..write('personId: $personId, ')
          ..write('bankName: $bankName, ')
          ..write('accountNumber: $accountNumber, ')
          ..write('shebaNumber: $shebaNumber, ')
          ..write('comments: $comments')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, personId, bankName, accountNumber, shebaNumber, comments);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Account &&
          other.id == this.id &&
          other.personId == this.personId &&
          other.bankName == this.bankName &&
          other.accountNumber == this.accountNumber &&
          other.shebaNumber == this.shebaNumber &&
          other.comments == this.comments);
}

class AccountsCompanion extends UpdateCompanion<Account> {
  final Value<int> id;
  final Value<int> personId;
  final Value<String> bankName;
  final Value<String?> accountNumber;
  final Value<String> shebaNumber;
  final Value<String?> comments;
  const AccountsCompanion({
    this.id = const Value.absent(),
    this.personId = const Value.absent(),
    this.bankName = const Value.absent(),
    this.accountNumber = const Value.absent(),
    this.shebaNumber = const Value.absent(),
    this.comments = const Value.absent(),
  });
  AccountsCompanion.insert({
    this.id = const Value.absent(),
    required int personId,
    required String bankName,
    this.accountNumber = const Value.absent(),
    required String shebaNumber,
    this.comments = const Value.absent(),
  }) : personId = Value(personId),
       bankName = Value(bankName),
       shebaNumber = Value(shebaNumber);
  static Insertable<Account> custom({
    Expression<int>? id,
    Expression<int>? personId,
    Expression<String>? bankName,
    Expression<String>? accountNumber,
    Expression<String>? shebaNumber,
    Expression<String>? comments,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (personId != null) 'person_id': personId,
      if (bankName != null) 'bank_name': bankName,
      if (accountNumber != null) 'account_number': accountNumber,
      if (shebaNumber != null) 'sheba_number': shebaNumber,
      if (comments != null) 'comments': comments,
    });
  }

  AccountsCompanion copyWith({
    Value<int>? id,
    Value<int>? personId,
    Value<String>? bankName,
    Value<String?>? accountNumber,
    Value<String>? shebaNumber,
    Value<String?>? comments,
  }) {
    return AccountsCompanion(
      id: id ?? this.id,
      personId: personId ?? this.personId,
      bankName: bankName ?? this.bankName,
      accountNumber: accountNumber ?? this.accountNumber,
      shebaNumber: shebaNumber ?? this.shebaNumber,
      comments: comments ?? this.comments,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (personId.present) {
      map['person_id'] = Variable<int>(personId.value);
    }
    if (bankName.present) {
      map['bank_name'] = Variable<String>(bankName.value);
    }
    if (accountNumber.present) {
      map['account_number'] = Variable<String>(accountNumber.value);
    }
    if (shebaNumber.present) {
      map['sheba_number'] = Variable<String>(shebaNumber.value);
    }
    if (comments.present) {
      map['comments'] = Variable<String>(comments.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccountsCompanion(')
          ..write('id: $id, ')
          ..write('personId: $personId, ')
          ..write('bankName: $bankName, ')
          ..write('accountNumber: $accountNumber, ')
          ..write('shebaNumber: $shebaNumber, ')
          ..write('comments: $comments')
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
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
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
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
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
    return AppSettingsCompanion(key: Value(key), value: Value(value));
  }

  factory AppSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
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

  AppSetting copyWith({String? key, String? value}) =>
      AppSetting(key: key ?? this.key, value: value ?? this.value);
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
  }) : key = Value(key),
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

  AppSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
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

class $SignersTable extends Signers with TableInfo<$SignersTable, Signer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SignersTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _fullNameMeta = const VerificationMeta(
    'fullName',
  );
  @override
  late final GeneratedColumn<String> fullName = GeneratedColumn<String>(
    'full_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, fullName, unit, description];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'signers';
  @override
  VerificationContext validateIntegrity(
    Insertable<Signer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('full_name')) {
      context.handle(
        _fullNameMeta,
        fullName.isAcceptableOrUnknown(data['full_name']!, _fullNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fullNameMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Signer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Signer(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      fullName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}full_name'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
    );
  }

  @override
  $SignersTable createAlias(String alias) {
    return $SignersTable(attachedDatabase, alias);
  }
}

class Signer extends DataClass implements Insertable<Signer> {
  final int id;
  final String fullName;
  final String? unit;
  final String? description;
  const Signer({
    required this.id,
    required this.fullName,
    this.unit,
    this.description,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['full_name'] = Variable<String>(fullName);
    if (!nullToAbsent || unit != null) {
      map['unit'] = Variable<String>(unit);
    }
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    return map;
  }

  SignersCompanion toCompanion(bool nullToAbsent) {
    return SignersCompanion(
      id: Value(id),
      fullName: Value(fullName),
      unit: unit == null && nullToAbsent ? const Value.absent() : Value(unit),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
    );
  }

  factory Signer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Signer(
      id: serializer.fromJson<int>(json['id']),
      fullName: serializer.fromJson<String>(json['fullName']),
      unit: serializer.fromJson<String?>(json['unit']),
      description: serializer.fromJson<String?>(json['description']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'fullName': serializer.toJson<String>(fullName),
      'unit': serializer.toJson<String?>(unit),
      'description': serializer.toJson<String?>(description),
    };
  }

  Signer copyWith({
    int? id,
    String? fullName,
    Value<String?> unit = const Value.absent(),
    Value<String?> description = const Value.absent(),
  }) => Signer(
    id: id ?? this.id,
    fullName: fullName ?? this.fullName,
    unit: unit.present ? unit.value : this.unit,
    description: description.present ? description.value : this.description,
  );
  Signer copyWithCompanion(SignersCompanion data) {
    return Signer(
      id: data.id.present ? data.id.value : this.id,
      fullName: data.fullName.present ? data.fullName.value : this.fullName,
      unit: data.unit.present ? data.unit.value : this.unit,
      description: data.description.present
          ? data.description.value
          : this.description,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Signer(')
          ..write('id: $id, ')
          ..write('fullName: $fullName, ')
          ..write('unit: $unit, ')
          ..write('description: $description')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, fullName, unit, description);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Signer &&
          other.id == this.id &&
          other.fullName == this.fullName &&
          other.unit == this.unit &&
          other.description == this.description);
}

class SignersCompanion extends UpdateCompanion<Signer> {
  final Value<int> id;
  final Value<String> fullName;
  final Value<String?> unit;
  final Value<String?> description;
  const SignersCompanion({
    this.id = const Value.absent(),
    this.fullName = const Value.absent(),
    this.unit = const Value.absent(),
    this.description = const Value.absent(),
  });
  SignersCompanion.insert({
    this.id = const Value.absent(),
    required String fullName,
    this.unit = const Value.absent(),
    this.description = const Value.absent(),
  }) : fullName = Value(fullName);
  static Insertable<Signer> custom({
    Expression<int>? id,
    Expression<String>? fullName,
    Expression<String>? unit,
    Expression<String>? description,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fullName != null) 'full_name': fullName,
      if (unit != null) 'unit': unit,
      if (description != null) 'description': description,
    });
  }

  SignersCompanion copyWith({
    Value<int>? id,
    Value<String>? fullName,
    Value<String?>? unit,
    Value<String?>? description,
  }) {
    return SignersCompanion(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      unit: unit ?? this.unit,
      description: description ?? this.description,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (fullName.present) {
      map['full_name'] = Variable<String>(fullName.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SignersCompanion(')
          ..write('id: $id, ')
          ..write('fullName: $fullName, ')
          ..write('unit: $unit, ')
          ..write('description: $description')
          ..write(')'))
        .toString();
  }
}

class $SignatureRolesTable extends SignatureRoles
    with TableInfo<$SignatureRolesTable, SignatureRole> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SignatureRolesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _pageKeyMeta = const VerificationMeta(
    'pageKey',
  );
  @override
  late final GeneratedColumn<String> pageKey = GeneratedColumn<String>(
    'page_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleNumberMeta = const VerificationMeta(
    'roleNumber',
  );
  @override
  late final GeneratedColumn<int> roleNumber = GeneratedColumn<int>(
    'role_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _rememberLastSelectionMeta =
      const VerificationMeta('rememberLastSelection');
  @override
  late final GeneratedColumn<int> rememberLastSelection = GeneratedColumn<int>(
    'remember_last_selection',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _lastSignerIdMeta = const VerificationMeta(
    'lastSignerId',
  );
  @override
  late final GeneratedColumn<int> lastSignerId = GeneratedColumn<int>(
    'last_signer_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES signers (id) ON DELETE SET NULL',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    pageKey,
    roleNumber,
    title,
    rememberLastSelection,
    lastSignerId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'signature_roles';
  @override
  VerificationContext validateIntegrity(
    Insertable<SignatureRole> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('page_key')) {
      context.handle(
        _pageKeyMeta,
        pageKey.isAcceptableOrUnknown(data['page_key']!, _pageKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_pageKeyMeta);
    }
    if (data.containsKey('role_number')) {
      context.handle(
        _roleNumberMeta,
        roleNumber.isAcceptableOrUnknown(data['role_number']!, _roleNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_roleNumberMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('remember_last_selection')) {
      context.handle(
        _rememberLastSelectionMeta,
        rememberLastSelection.isAcceptableOrUnknown(
          data['remember_last_selection']!,
          _rememberLastSelectionMeta,
        ),
      );
    }
    if (data.containsKey('last_signer_id')) {
      context.handle(
        _lastSignerIdMeta,
        lastSignerId.isAcceptableOrUnknown(
          data['last_signer_id']!,
          _lastSignerIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SignatureRole map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SignatureRole(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      pageKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}page_key'],
      )!,
      roleNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}role_number'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      rememberLastSelection: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}remember_last_selection'],
      )!,
      lastSignerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_signer_id'],
      ),
    );
  }

  @override
  $SignatureRolesTable createAlias(String alias) {
    return $SignatureRolesTable(attachedDatabase, alias);
  }
}

class SignatureRole extends DataClass implements Insertable<SignatureRole> {
  final int id;
  final String pageKey;
  final int roleNumber;
  final String title;
  final int rememberLastSelection;
  final int? lastSignerId;
  const SignatureRole({
    required this.id,
    required this.pageKey,
    required this.roleNumber,
    required this.title,
    required this.rememberLastSelection,
    this.lastSignerId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['page_key'] = Variable<String>(pageKey);
    map['role_number'] = Variable<int>(roleNumber);
    map['title'] = Variable<String>(title);
    map['remember_last_selection'] = Variable<int>(rememberLastSelection);
    if (!nullToAbsent || lastSignerId != null) {
      map['last_signer_id'] = Variable<int>(lastSignerId);
    }
    return map;
  }

  SignatureRolesCompanion toCompanion(bool nullToAbsent) {
    return SignatureRolesCompanion(
      id: Value(id),
      pageKey: Value(pageKey),
      roleNumber: Value(roleNumber),
      title: Value(title),
      rememberLastSelection: Value(rememberLastSelection),
      lastSignerId: lastSignerId == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSignerId),
    );
  }

  factory SignatureRole.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SignatureRole(
      id: serializer.fromJson<int>(json['id']),
      pageKey: serializer.fromJson<String>(json['pageKey']),
      roleNumber: serializer.fromJson<int>(json['roleNumber']),
      title: serializer.fromJson<String>(json['title']),
      rememberLastSelection: serializer.fromJson<int>(
        json['rememberLastSelection'],
      ),
      lastSignerId: serializer.fromJson<int?>(json['lastSignerId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'pageKey': serializer.toJson<String>(pageKey),
      'roleNumber': serializer.toJson<int>(roleNumber),
      'title': serializer.toJson<String>(title),
      'rememberLastSelection': serializer.toJson<int>(rememberLastSelection),
      'lastSignerId': serializer.toJson<int?>(lastSignerId),
    };
  }

  SignatureRole copyWith({
    int? id,
    String? pageKey,
    int? roleNumber,
    String? title,
    int? rememberLastSelection,
    Value<int?> lastSignerId = const Value.absent(),
  }) => SignatureRole(
    id: id ?? this.id,
    pageKey: pageKey ?? this.pageKey,
    roleNumber: roleNumber ?? this.roleNumber,
    title: title ?? this.title,
    rememberLastSelection: rememberLastSelection ?? this.rememberLastSelection,
    lastSignerId: lastSignerId.present ? lastSignerId.value : this.lastSignerId,
  );
  SignatureRole copyWithCompanion(SignatureRolesCompanion data) {
    return SignatureRole(
      id: data.id.present ? data.id.value : this.id,
      pageKey: data.pageKey.present ? data.pageKey.value : this.pageKey,
      roleNumber: data.roleNumber.present
          ? data.roleNumber.value
          : this.roleNumber,
      title: data.title.present ? data.title.value : this.title,
      rememberLastSelection: data.rememberLastSelection.present
          ? data.rememberLastSelection.value
          : this.rememberLastSelection,
      lastSignerId: data.lastSignerId.present
          ? data.lastSignerId.value
          : this.lastSignerId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SignatureRole(')
          ..write('id: $id, ')
          ..write('pageKey: $pageKey, ')
          ..write('roleNumber: $roleNumber, ')
          ..write('title: $title, ')
          ..write('rememberLastSelection: $rememberLastSelection, ')
          ..write('lastSignerId: $lastSignerId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    pageKey,
    roleNumber,
    title,
    rememberLastSelection,
    lastSignerId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SignatureRole &&
          other.id == this.id &&
          other.pageKey == this.pageKey &&
          other.roleNumber == this.roleNumber &&
          other.title == this.title &&
          other.rememberLastSelection == this.rememberLastSelection &&
          other.lastSignerId == this.lastSignerId);
}

class SignatureRolesCompanion extends UpdateCompanion<SignatureRole> {
  final Value<int> id;
  final Value<String> pageKey;
  final Value<int> roleNumber;
  final Value<String> title;
  final Value<int> rememberLastSelection;
  final Value<int?> lastSignerId;
  const SignatureRolesCompanion({
    this.id = const Value.absent(),
    this.pageKey = const Value.absent(),
    this.roleNumber = const Value.absent(),
    this.title = const Value.absent(),
    this.rememberLastSelection = const Value.absent(),
    this.lastSignerId = const Value.absent(),
  });
  SignatureRolesCompanion.insert({
    this.id = const Value.absent(),
    required String pageKey,
    required int roleNumber,
    required String title,
    this.rememberLastSelection = const Value.absent(),
    this.lastSignerId = const Value.absent(),
  }) : pageKey = Value(pageKey),
       roleNumber = Value(roleNumber),
       title = Value(title);
  static Insertable<SignatureRole> custom({
    Expression<int>? id,
    Expression<String>? pageKey,
    Expression<int>? roleNumber,
    Expression<String>? title,
    Expression<int>? rememberLastSelection,
    Expression<int>? lastSignerId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (pageKey != null) 'page_key': pageKey,
      if (roleNumber != null) 'role_number': roleNumber,
      if (title != null) 'title': title,
      if (rememberLastSelection != null)
        'remember_last_selection': rememberLastSelection,
      if (lastSignerId != null) 'last_signer_id': lastSignerId,
    });
  }

  SignatureRolesCompanion copyWith({
    Value<int>? id,
    Value<String>? pageKey,
    Value<int>? roleNumber,
    Value<String>? title,
    Value<int>? rememberLastSelection,
    Value<int?>? lastSignerId,
  }) {
    return SignatureRolesCompanion(
      id: id ?? this.id,
      pageKey: pageKey ?? this.pageKey,
      roleNumber: roleNumber ?? this.roleNumber,
      title: title ?? this.title,
      rememberLastSelection:
          rememberLastSelection ?? this.rememberLastSelection,
      lastSignerId: lastSignerId ?? this.lastSignerId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (pageKey.present) {
      map['page_key'] = Variable<String>(pageKey.value);
    }
    if (roleNumber.present) {
      map['role_number'] = Variable<int>(roleNumber.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (rememberLastSelection.present) {
      map['remember_last_selection'] = Variable<int>(
        rememberLastSelection.value,
      );
    }
    if (lastSignerId.present) {
      map['last_signer_id'] = Variable<int>(lastSignerId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SignatureRolesCompanion(')
          ..write('id: $id, ')
          ..write('pageKey: $pageKey, ')
          ..write('roleNumber: $roleNumber, ')
          ..write('title: $title, ')
          ..write('rememberLastSelection: $rememberLastSelection, ')
          ..write('lastSignerId: $lastSignerId')
          ..write(')'))
        .toString();
  }
}

class $RoleSignersTable extends RoleSigners
    with TableInfo<$RoleSignersTable, RoleSigner> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoleSignersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _roleIdMeta = const VerificationMeta('roleId');
  @override
  late final GeneratedColumn<int> roleId = GeneratedColumn<int>(
    'role_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES signature_roles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _signerIdMeta = const VerificationMeta(
    'signerId',
  );
  @override
  late final GeneratedColumn<int> signerId = GeneratedColumn<int>(
    'signer_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES signers (id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [roleId, signerId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'role_signers';
  @override
  VerificationContext validateIntegrity(
    Insertable<RoleSigner> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('role_id')) {
      context.handle(
        _roleIdMeta,
        roleId.isAcceptableOrUnknown(data['role_id']!, _roleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_roleIdMeta);
    }
    if (data.containsKey('signer_id')) {
      context.handle(
        _signerIdMeta,
        signerId.isAcceptableOrUnknown(data['signer_id']!, _signerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_signerIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {roleId, signerId};
  @override
  RoleSigner map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RoleSigner(
      roleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}role_id'],
      )!,
      signerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}signer_id'],
      )!,
    );
  }

  @override
  $RoleSignersTable createAlias(String alias) {
    return $RoleSignersTable(attachedDatabase, alias);
  }
}

class RoleSigner extends DataClass implements Insertable<RoleSigner> {
  final int roleId;
  final int signerId;
  const RoleSigner({required this.roleId, required this.signerId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['role_id'] = Variable<int>(roleId);
    map['signer_id'] = Variable<int>(signerId);
    return map;
  }

  RoleSignersCompanion toCompanion(bool nullToAbsent) {
    return RoleSignersCompanion(
      roleId: Value(roleId),
      signerId: Value(signerId),
    );
  }

  factory RoleSigner.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RoleSigner(
      roleId: serializer.fromJson<int>(json['roleId']),
      signerId: serializer.fromJson<int>(json['signerId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'roleId': serializer.toJson<int>(roleId),
      'signerId': serializer.toJson<int>(signerId),
    };
  }

  RoleSigner copyWith({int? roleId, int? signerId}) => RoleSigner(
    roleId: roleId ?? this.roleId,
    signerId: signerId ?? this.signerId,
  );
  RoleSigner copyWithCompanion(RoleSignersCompanion data) {
    return RoleSigner(
      roleId: data.roleId.present ? data.roleId.value : this.roleId,
      signerId: data.signerId.present ? data.signerId.value : this.signerId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RoleSigner(')
          ..write('roleId: $roleId, ')
          ..write('signerId: $signerId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(roleId, signerId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RoleSigner &&
          other.roleId == this.roleId &&
          other.signerId == this.signerId);
}

class RoleSignersCompanion extends UpdateCompanion<RoleSigner> {
  final Value<int> roleId;
  final Value<int> signerId;
  final Value<int> rowid;
  const RoleSignersCompanion({
    this.roleId = const Value.absent(),
    this.signerId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RoleSignersCompanion.insert({
    required int roleId,
    required int signerId,
    this.rowid = const Value.absent(),
  }) : roleId = Value(roleId),
       signerId = Value(signerId);
  static Insertable<RoleSigner> custom({
    Expression<int>? roleId,
    Expression<int>? signerId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (roleId != null) 'role_id': roleId,
      if (signerId != null) 'signer_id': signerId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RoleSignersCompanion copyWith({
    Value<int>? roleId,
    Value<int>? signerId,
    Value<int>? rowid,
  }) {
    return RoleSignersCompanion(
      roleId: roleId ?? this.roleId,
      signerId: signerId ?? this.signerId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (roleId.present) {
      map['role_id'] = Variable<int>(roleId.value);
    }
    if (signerId.present) {
      map['signer_id'] = Variable<int>(signerId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoleSignersCompanion(')
          ..write('roleId: $roleId, ')
          ..write('signerId: $signerId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkItemsTable extends WorkItems
    with TableInfo<$WorkItemsTable, WorkItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkItemsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _personIdMeta = const VerificationMeta(
    'personId',
  );
  @override
  late final GeneratedColumn<int> personId = GeneratedColumn<int>(
    'person_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES persons (id)',
    ),
  );
  static const VerificationMeta _fiscalYearIdMeta = const VerificationMeta(
    'fiscalYearId',
  );
  @override
  late final GeneratedColumn<int> fiscalYearId = GeneratedColumn<int>(
    'fiscal_year_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES fiscal_years (id)',
    ),
  );
  static const VerificationMeta _unitSignerIdMeta = const VerificationMeta(
    'unitSignerId',
  );
  @override
  late final GeneratedColumn<int> unitSignerId = GeneratedColumn<int>(
    'unit_signer_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES signers (id)',
    ),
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
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _detailsJsonMeta = const VerificationMeta(
    'detailsJson',
  );
  @override
  late final GeneratedColumn<String> detailsJson = GeneratedColumn<String>(
    'details_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalAmountMeta = const VerificationMeta(
    'totalAmount',
  );
  @override
  late final GeneratedColumn<double> totalAmount = GeneratedColumn<double>(
    'total_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    personId,
    fiscalYearId,
    unitSignerId,
    title,
    description,
    detailsJson,
    totalAmount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'work_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('person_id')) {
      context.handle(
        _personIdMeta,
        personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta),
      );
    } else if (isInserting) {
      context.missing(_personIdMeta);
    }
    if (data.containsKey('fiscal_year_id')) {
      context.handle(
        _fiscalYearIdMeta,
        fiscalYearId.isAcceptableOrUnknown(
          data['fiscal_year_id']!,
          _fiscalYearIdMeta,
        ),
      );
    }
    if (data.containsKey('unit_signer_id')) {
      context.handle(
        _unitSignerIdMeta,
        unitSignerId.isAcceptableOrUnknown(
          data['unit_signer_id']!,
          _unitSignerIdMeta,
        ),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('details_json')) {
      context.handle(
        _detailsJsonMeta,
        detailsJson.isAcceptableOrUnknown(
          data['details_json']!,
          _detailsJsonMeta,
        ),
      );
    }
    if (data.containsKey('total_amount')) {
      context.handle(
        _totalAmountMeta,
        totalAmount.isAcceptableOrUnknown(
          data['total_amount']!,
          _totalAmountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalAmountMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}person_id'],
      )!,
      fiscalYearId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fiscal_year_id'],
      ),
      unitSignerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unit_signer_id'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      detailsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}details_json'],
      ),
      totalAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_amount'],
      )!,
    );
  }

  @override
  $WorkItemsTable createAlias(String alias) {
    return $WorkItemsTable(attachedDatabase, alias);
  }
}

class WorkItem extends DataClass implements Insertable<WorkItem> {
  final int id;
  final int personId;
  final int? fiscalYearId;
  final int? unitSignerId;
  final String title;
  final String description;
  final String? detailsJson;
  final double totalAmount;
  const WorkItem({
    required this.id,
    required this.personId,
    this.fiscalYearId,
    this.unitSignerId,
    required this.title,
    required this.description,
    this.detailsJson,
    required this.totalAmount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['person_id'] = Variable<int>(personId);
    if (!nullToAbsent || fiscalYearId != null) {
      map['fiscal_year_id'] = Variable<int>(fiscalYearId);
    }
    if (!nullToAbsent || unitSignerId != null) {
      map['unit_signer_id'] = Variable<int>(unitSignerId);
    }
    map['title'] = Variable<String>(title);
    map['description'] = Variable<String>(description);
    if (!nullToAbsent || detailsJson != null) {
      map['details_json'] = Variable<String>(detailsJson);
    }
    map['total_amount'] = Variable<double>(totalAmount);
    return map;
  }

  WorkItemsCompanion toCompanion(bool nullToAbsent) {
    return WorkItemsCompanion(
      id: Value(id),
      personId: Value(personId),
      fiscalYearId: fiscalYearId == null && nullToAbsent
          ? const Value.absent()
          : Value(fiscalYearId),
      unitSignerId: unitSignerId == null && nullToAbsent
          ? const Value.absent()
          : Value(unitSignerId),
      title: Value(title),
      description: Value(description),
      detailsJson: detailsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(detailsJson),
      totalAmount: Value(totalAmount),
    );
  }

  factory WorkItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkItem(
      id: serializer.fromJson<int>(json['id']),
      personId: serializer.fromJson<int>(json['personId']),
      fiscalYearId: serializer.fromJson<int?>(json['fiscalYearId']),
      unitSignerId: serializer.fromJson<int?>(json['unitSignerId']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String>(json['description']),
      detailsJson: serializer.fromJson<String?>(json['detailsJson']),
      totalAmount: serializer.fromJson<double>(json['totalAmount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'personId': serializer.toJson<int>(personId),
      'fiscalYearId': serializer.toJson<int?>(fiscalYearId),
      'unitSignerId': serializer.toJson<int?>(unitSignerId),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String>(description),
      'detailsJson': serializer.toJson<String?>(detailsJson),
      'totalAmount': serializer.toJson<double>(totalAmount),
    };
  }

  WorkItem copyWith({
    int? id,
    int? personId,
    Value<int?> fiscalYearId = const Value.absent(),
    Value<int?> unitSignerId = const Value.absent(),
    String? title,
    String? description,
    Value<String?> detailsJson = const Value.absent(),
    double? totalAmount,
  }) => WorkItem(
    id: id ?? this.id,
    personId: personId ?? this.personId,
    fiscalYearId: fiscalYearId.present ? fiscalYearId.value : this.fiscalYearId,
    unitSignerId: unitSignerId.present ? unitSignerId.value : this.unitSignerId,
    title: title ?? this.title,
    description: description ?? this.description,
    detailsJson: detailsJson.present ? detailsJson.value : this.detailsJson,
    totalAmount: totalAmount ?? this.totalAmount,
  );
  WorkItem copyWithCompanion(WorkItemsCompanion data) {
    return WorkItem(
      id: data.id.present ? data.id.value : this.id,
      personId: data.personId.present ? data.personId.value : this.personId,
      fiscalYearId: data.fiscalYearId.present
          ? data.fiscalYearId.value
          : this.fiscalYearId,
      unitSignerId: data.unitSignerId.present
          ? data.unitSignerId.value
          : this.unitSignerId,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      detailsJson: data.detailsJson.present
          ? data.detailsJson.value
          : this.detailsJson,
      totalAmount: data.totalAmount.present
          ? data.totalAmount.value
          : this.totalAmount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkItem(')
          ..write('id: $id, ')
          ..write('personId: $personId, ')
          ..write('fiscalYearId: $fiscalYearId, ')
          ..write('unitSignerId: $unitSignerId, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('detailsJson: $detailsJson, ')
          ..write('totalAmount: $totalAmount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    personId,
    fiscalYearId,
    unitSignerId,
    title,
    description,
    detailsJson,
    totalAmount,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkItem &&
          other.id == this.id &&
          other.personId == this.personId &&
          other.fiscalYearId == this.fiscalYearId &&
          other.unitSignerId == this.unitSignerId &&
          other.title == this.title &&
          other.description == this.description &&
          other.detailsJson == this.detailsJson &&
          other.totalAmount == this.totalAmount);
}

class WorkItemsCompanion extends UpdateCompanion<WorkItem> {
  final Value<int> id;
  final Value<int> personId;
  final Value<int?> fiscalYearId;
  final Value<int?> unitSignerId;
  final Value<String> title;
  final Value<String> description;
  final Value<String?> detailsJson;
  final Value<double> totalAmount;
  const WorkItemsCompanion({
    this.id = const Value.absent(),
    this.personId = const Value.absent(),
    this.fiscalYearId = const Value.absent(),
    this.unitSignerId = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.detailsJson = const Value.absent(),
    this.totalAmount = const Value.absent(),
  });
  WorkItemsCompanion.insert({
    this.id = const Value.absent(),
    required int personId,
    this.fiscalYearId = const Value.absent(),
    this.unitSignerId = const Value.absent(),
    required String title,
    required String description,
    this.detailsJson = const Value.absent(),
    required double totalAmount,
  }) : personId = Value(personId),
       title = Value(title),
       description = Value(description),
       totalAmount = Value(totalAmount);
  static Insertable<WorkItem> custom({
    Expression<int>? id,
    Expression<int>? personId,
    Expression<int>? fiscalYearId,
    Expression<int>? unitSignerId,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? detailsJson,
    Expression<double>? totalAmount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (personId != null) 'person_id': personId,
      if (fiscalYearId != null) 'fiscal_year_id': fiscalYearId,
      if (unitSignerId != null) 'unit_signer_id': unitSignerId,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (detailsJson != null) 'details_json': detailsJson,
      if (totalAmount != null) 'total_amount': totalAmount,
    });
  }

  WorkItemsCompanion copyWith({
    Value<int>? id,
    Value<int>? personId,
    Value<int?>? fiscalYearId,
    Value<int?>? unitSignerId,
    Value<String>? title,
    Value<String>? description,
    Value<String?>? detailsJson,
    Value<double>? totalAmount,
  }) {
    return WorkItemsCompanion(
      id: id ?? this.id,
      personId: personId ?? this.personId,
      fiscalYearId: fiscalYearId ?? this.fiscalYearId,
      unitSignerId: unitSignerId ?? this.unitSignerId,
      title: title ?? this.title,
      description: description ?? this.description,
      detailsJson: detailsJson ?? this.detailsJson,
      totalAmount: totalAmount ?? this.totalAmount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (personId.present) {
      map['person_id'] = Variable<int>(personId.value);
    }
    if (fiscalYearId.present) {
      map['fiscal_year_id'] = Variable<int>(fiscalYearId.value);
    }
    if (unitSignerId.present) {
      map['unit_signer_id'] = Variable<int>(unitSignerId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (detailsJson.present) {
      map['details_json'] = Variable<String>(detailsJson.value);
    }
    if (totalAmount.present) {
      map['total_amount'] = Variable<double>(totalAmount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkItemsCompanion(')
          ..write('id: $id, ')
          ..write('personId: $personId, ')
          ..write('fiscalYearId: $fiscalYearId, ')
          ..write('unitSignerId: $unitSignerId, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('detailsJson: $detailsJson, ')
          ..write('totalAmount: $totalAmount')
          ..write(')'))
        .toString();
  }
}

class $DocumentsTable extends Documents
    with TableInfo<$DocumentsTable, Document> {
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
  static const VerificationMeta _fiscalYearIdMeta = const VerificationMeta(
    'fiscalYearId',
  );
  @override
  late final GeneratedColumn<int> fiscalYearId = GeneratedColumn<int>(
    'fiscal_year_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES fiscal_years (id)',
    ),
  );
  static const VerificationMeta _documentNumberMeta = const VerificationMeta(
    'documentNumber',
  );
  @override
  late final GeneratedColumn<String> documentNumber = GeneratedColumn<String>(
    'document_number',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountingDocumentNumberMeta =
      const VerificationMeta('accountingDocumentNumber');
  @override
  late final GeneratedColumn<String> accountingDocumentNumber =
      GeneratedColumn<String>(
        'accounting_document_number',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _documentDateMeta = const VerificationMeta(
    'documentDate',
  );
  @override
  late final GeneratedColumn<String> documentDate = GeneratedColumn<String>(
    'document_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _personIdMeta = const VerificationMeta(
    'personId',
  );
  @override
  late final GeneratedColumn<int> personId = GeneratedColumn<int>(
    'person_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES persons (id)',
    ),
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<int> accountId = GeneratedColumn<int>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES accounts (id)',
    ),
  );
  static const VerificationMeta _totalAmountMeta = const VerificationMeta(
    'totalAmount',
  );
  @override
  late final GeneratedColumn<double> totalAmount = GeneratedColumn<double>(
    'total_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _personNameMeta = const VerificationMeta(
    'personName',
  );
  @override
  late final GeneratedColumn<String> personName = GeneratedColumn<String>(
    'person_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nationalIdMeta = const VerificationMeta(
    'nationalId',
  );
  @override
  late final GeneratedColumn<String> nationalId = GeneratedColumn<String>(
    'national_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bankNameMeta = const VerificationMeta(
    'bankName',
  );
  @override
  late final GeneratedColumn<String> bankName = GeneratedColumn<String>(
    'bank_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _accountNumberMeta = const VerificationMeta(
    'accountNumber',
  );
  @override
  late final GeneratedColumn<String> accountNumber = GeneratedColumn<String>(
    'account_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shebaNumberMeta = const VerificationMeta(
    'shebaNumber',
  );
  @override
  late final GeneratedColumn<String> shebaNumber = GeneratedColumn<String>(
    'sheba_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _paymentTrackingCodeMeta =
      const VerificationMeta('paymentTrackingCode');
  @override
  late final GeneratedColumn<String> paymentTrackingCode =
      GeneratedColumn<String>(
        'payment_tracking_code',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _paymentDateMeta = const VerificationMeta(
    'paymentDate',
  );
  @override
  late final GeneratedColumn<String> paymentDate = GeneratedColumn<String>(
    'payment_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _paymentNotesMeta = const VerificationMeta(
    'paymentNotes',
  );
  @override
  late final GeneratedColumn<String> paymentNotes = GeneratedColumn<String>(
    'payment_notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    fiscalYearId,
    documentNumber,
    accountingDocumentNumber,
    documentDate,
    personId,
    accountId,
    totalAmount,
    description,
    personName,
    nationalId,
    bankName,
    accountNumber,
    shebaNumber,
    paymentTrackingCode,
    paymentDate,
    paymentNotes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'documents';
  @override
  VerificationContext validateIntegrity(
    Insertable<Document> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('fiscal_year_id')) {
      context.handle(
        _fiscalYearIdMeta,
        fiscalYearId.isAcceptableOrUnknown(
          data['fiscal_year_id']!,
          _fiscalYearIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fiscalYearIdMeta);
    }
    if (data.containsKey('document_number')) {
      context.handle(
        _documentNumberMeta,
        documentNumber.isAcceptableOrUnknown(
          data['document_number']!,
          _documentNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_documentNumberMeta);
    }
    if (data.containsKey('accounting_document_number')) {
      context.handle(
        _accountingDocumentNumberMeta,
        accountingDocumentNumber.isAcceptableOrUnknown(
          data['accounting_document_number']!,
          _accountingDocumentNumberMeta,
        ),
      );
    }
    if (data.containsKey('document_date')) {
      context.handle(
        _documentDateMeta,
        documentDate.isAcceptableOrUnknown(
          data['document_date']!,
          _documentDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_documentDateMeta);
    }
    if (data.containsKey('person_id')) {
      context.handle(
        _personIdMeta,
        personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta),
      );
    } else if (isInserting) {
      context.missing(_personIdMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('total_amount')) {
      context.handle(
        _totalAmountMeta,
        totalAmount.isAcceptableOrUnknown(
          data['total_amount']!,
          _totalAmountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalAmountMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('person_name')) {
      context.handle(
        _personNameMeta,
        personName.isAcceptableOrUnknown(data['person_name']!, _personNameMeta),
      );
    }
    if (data.containsKey('national_id')) {
      context.handle(
        _nationalIdMeta,
        nationalId.isAcceptableOrUnknown(data['national_id']!, _nationalIdMeta),
      );
    }
    if (data.containsKey('bank_name')) {
      context.handle(
        _bankNameMeta,
        bankName.isAcceptableOrUnknown(data['bank_name']!, _bankNameMeta),
      );
    }
    if (data.containsKey('account_number')) {
      context.handle(
        _accountNumberMeta,
        accountNumber.isAcceptableOrUnknown(
          data['account_number']!,
          _accountNumberMeta,
        ),
      );
    }
    if (data.containsKey('sheba_number')) {
      context.handle(
        _shebaNumberMeta,
        shebaNumber.isAcceptableOrUnknown(
          data['sheba_number']!,
          _shebaNumberMeta,
        ),
      );
    }
    if (data.containsKey('payment_tracking_code')) {
      context.handle(
        _paymentTrackingCodeMeta,
        paymentTrackingCode.isAcceptableOrUnknown(
          data['payment_tracking_code']!,
          _paymentTrackingCodeMeta,
        ),
      );
    }
    if (data.containsKey('payment_date')) {
      context.handle(
        _paymentDateMeta,
        paymentDate.isAcceptableOrUnknown(
          data['payment_date']!,
          _paymentDateMeta,
        ),
      );
    }
    if (data.containsKey('payment_notes')) {
      context.handle(
        _paymentNotesMeta,
        paymentNotes.isAcceptableOrUnknown(
          data['payment_notes']!,
          _paymentNotesMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Document map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Document(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      fiscalYearId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fiscal_year_id'],
      )!,
      documentNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}document_number'],
      )!,
      accountingDocumentNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}accounting_document_number'],
      ),
      documentDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}document_date'],
      )!,
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}person_id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}account_id'],
      )!,
      totalAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_amount'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      personName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_name'],
      ),
      nationalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}national_id'],
      ),
      bankName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bank_name'],
      ),
      accountNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_number'],
      ),
      shebaNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sheba_number'],
      ),
      paymentTrackingCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payment_tracking_code'],
      ),
      paymentDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payment_date'],
      ),
      paymentNotes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payment_notes'],
      ),
    );
  }

  @override
  $DocumentsTable createAlias(String alias) {
    return $DocumentsTable(attachedDatabase, alias);
  }
}

class Document extends DataClass implements Insertable<Document> {
  final int id;
  final int fiscalYearId;
  final String documentNumber;
  final String? accountingDocumentNumber;
  final String documentDate;
  final int personId;
  final int accountId;
  final double totalAmount;
  final String? description;
  final String? personName;
  final String? nationalId;
  final String? bankName;
  final String? accountNumber;
  final String? shebaNumber;
  final String? paymentTrackingCode;
  final String? paymentDate;
  final String? paymentNotes;
  const Document({
    required this.id,
    required this.fiscalYearId,
    required this.documentNumber,
    this.accountingDocumentNumber,
    required this.documentDate,
    required this.personId,
    required this.accountId,
    required this.totalAmount,
    this.description,
    this.personName,
    this.nationalId,
    this.bankName,
    this.accountNumber,
    this.shebaNumber,
    this.paymentTrackingCode,
    this.paymentDate,
    this.paymentNotes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['fiscal_year_id'] = Variable<int>(fiscalYearId);
    map['document_number'] = Variable<String>(documentNumber);
    if (!nullToAbsent || accountingDocumentNumber != null) {
      map['accounting_document_number'] = Variable<String>(
        accountingDocumentNumber,
      );
    }
    map['document_date'] = Variable<String>(documentDate);
    map['person_id'] = Variable<int>(personId);
    map['account_id'] = Variable<int>(accountId);
    map['total_amount'] = Variable<double>(totalAmount);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || personName != null) {
      map['person_name'] = Variable<String>(personName);
    }
    if (!nullToAbsent || nationalId != null) {
      map['national_id'] = Variable<String>(nationalId);
    }
    if (!nullToAbsent || bankName != null) {
      map['bank_name'] = Variable<String>(bankName);
    }
    if (!nullToAbsent || accountNumber != null) {
      map['account_number'] = Variable<String>(accountNumber);
    }
    if (!nullToAbsent || shebaNumber != null) {
      map['sheba_number'] = Variable<String>(shebaNumber);
    }
    if (!nullToAbsent || paymentTrackingCode != null) {
      map['payment_tracking_code'] = Variable<String>(paymentTrackingCode);
    }
    if (!nullToAbsent || paymentDate != null) {
      map['payment_date'] = Variable<String>(paymentDate);
    }
    if (!nullToAbsent || paymentNotes != null) {
      map['payment_notes'] = Variable<String>(paymentNotes);
    }
    return map;
  }

  DocumentsCompanion toCompanion(bool nullToAbsent) {
    return DocumentsCompanion(
      id: Value(id),
      fiscalYearId: Value(fiscalYearId),
      documentNumber: Value(documentNumber),
      accountingDocumentNumber: accountingDocumentNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(accountingDocumentNumber),
      documentDate: Value(documentDate),
      personId: Value(personId),
      accountId: Value(accountId),
      totalAmount: Value(totalAmount),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      personName: personName == null && nullToAbsent
          ? const Value.absent()
          : Value(personName),
      nationalId: nationalId == null && nullToAbsent
          ? const Value.absent()
          : Value(nationalId),
      bankName: bankName == null && nullToAbsent
          ? const Value.absent()
          : Value(bankName),
      accountNumber: accountNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(accountNumber),
      shebaNumber: shebaNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(shebaNumber),
      paymentTrackingCode: paymentTrackingCode == null && nullToAbsent
          ? const Value.absent()
          : Value(paymentTrackingCode),
      paymentDate: paymentDate == null && nullToAbsent
          ? const Value.absent()
          : Value(paymentDate),
      paymentNotes: paymentNotes == null && nullToAbsent
          ? const Value.absent()
          : Value(paymentNotes),
    );
  }

  factory Document.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Document(
      id: serializer.fromJson<int>(json['id']),
      fiscalYearId: serializer.fromJson<int>(json['fiscalYearId']),
      documentNumber: serializer.fromJson<String>(json['documentNumber']),
      accountingDocumentNumber: serializer.fromJson<String?>(
        json['accountingDocumentNumber'],
      ),
      documentDate: serializer.fromJson<String>(json['documentDate']),
      personId: serializer.fromJson<int>(json['personId']),
      accountId: serializer.fromJson<int>(json['accountId']),
      totalAmount: serializer.fromJson<double>(json['totalAmount']),
      description: serializer.fromJson<String?>(json['description']),
      personName: serializer.fromJson<String?>(json['personName']),
      nationalId: serializer.fromJson<String?>(json['nationalId']),
      bankName: serializer.fromJson<String?>(json['bankName']),
      accountNumber: serializer.fromJson<String?>(json['accountNumber']),
      shebaNumber: serializer.fromJson<String?>(json['shebaNumber']),
      paymentTrackingCode: serializer.fromJson<String?>(
        json['paymentTrackingCode'],
      ),
      paymentDate: serializer.fromJson<String?>(json['paymentDate']),
      paymentNotes: serializer.fromJson<String?>(json['paymentNotes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'fiscalYearId': serializer.toJson<int>(fiscalYearId),
      'documentNumber': serializer.toJson<String>(documentNumber),
      'accountingDocumentNumber': serializer.toJson<String?>(
        accountingDocumentNumber,
      ),
      'documentDate': serializer.toJson<String>(documentDate),
      'personId': serializer.toJson<int>(personId),
      'accountId': serializer.toJson<int>(accountId),
      'totalAmount': serializer.toJson<double>(totalAmount),
      'description': serializer.toJson<String?>(description),
      'personName': serializer.toJson<String?>(personName),
      'nationalId': serializer.toJson<String?>(nationalId),
      'bankName': serializer.toJson<String?>(bankName),
      'accountNumber': serializer.toJson<String?>(accountNumber),
      'shebaNumber': serializer.toJson<String?>(shebaNumber),
      'paymentTrackingCode': serializer.toJson<String?>(paymentTrackingCode),
      'paymentDate': serializer.toJson<String?>(paymentDate),
      'paymentNotes': serializer.toJson<String?>(paymentNotes),
    };
  }

  Document copyWith({
    int? id,
    int? fiscalYearId,
    String? documentNumber,
    Value<String?> accountingDocumentNumber = const Value.absent(),
    String? documentDate,
    int? personId,
    int? accountId,
    double? totalAmount,
    Value<String?> description = const Value.absent(),
    Value<String?> personName = const Value.absent(),
    Value<String?> nationalId = const Value.absent(),
    Value<String?> bankName = const Value.absent(),
    Value<String?> accountNumber = const Value.absent(),
    Value<String?> shebaNumber = const Value.absent(),
    Value<String?> paymentTrackingCode = const Value.absent(),
    Value<String?> paymentDate = const Value.absent(),
    Value<String?> paymentNotes = const Value.absent(),
  }) => Document(
    id: id ?? this.id,
    fiscalYearId: fiscalYearId ?? this.fiscalYearId,
    documentNumber: documentNumber ?? this.documentNumber,
    accountingDocumentNumber: accountingDocumentNumber.present
        ? accountingDocumentNumber.value
        : this.accountingDocumentNumber,
    documentDate: documentDate ?? this.documentDate,
    personId: personId ?? this.personId,
    accountId: accountId ?? this.accountId,
    totalAmount: totalAmount ?? this.totalAmount,
    description: description.present ? description.value : this.description,
    personName: personName.present ? personName.value : this.personName,
    nationalId: nationalId.present ? nationalId.value : this.nationalId,
    bankName: bankName.present ? bankName.value : this.bankName,
    accountNumber: accountNumber.present
        ? accountNumber.value
        : this.accountNumber,
    shebaNumber: shebaNumber.present ? shebaNumber.value : this.shebaNumber,
    paymentTrackingCode: paymentTrackingCode.present
        ? paymentTrackingCode.value
        : this.paymentTrackingCode,
    paymentDate: paymentDate.present ? paymentDate.value : this.paymentDate,
    paymentNotes: paymentNotes.present ? paymentNotes.value : this.paymentNotes,
  );
  Document copyWithCompanion(DocumentsCompanion data) {
    return Document(
      id: data.id.present ? data.id.value : this.id,
      fiscalYearId: data.fiscalYearId.present
          ? data.fiscalYearId.value
          : this.fiscalYearId,
      documentNumber: data.documentNumber.present
          ? data.documentNumber.value
          : this.documentNumber,
      accountingDocumentNumber: data.accountingDocumentNumber.present
          ? data.accountingDocumentNumber.value
          : this.accountingDocumentNumber,
      documentDate: data.documentDate.present
          ? data.documentDate.value
          : this.documentDate,
      personId: data.personId.present ? data.personId.value : this.personId,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      totalAmount: data.totalAmount.present
          ? data.totalAmount.value
          : this.totalAmount,
      description: data.description.present
          ? data.description.value
          : this.description,
      personName: data.personName.present
          ? data.personName.value
          : this.personName,
      nationalId: data.nationalId.present
          ? data.nationalId.value
          : this.nationalId,
      bankName: data.bankName.present ? data.bankName.value : this.bankName,
      accountNumber: data.accountNumber.present
          ? data.accountNumber.value
          : this.accountNumber,
      shebaNumber: data.shebaNumber.present
          ? data.shebaNumber.value
          : this.shebaNumber,
      paymentTrackingCode: data.paymentTrackingCode.present
          ? data.paymentTrackingCode.value
          : this.paymentTrackingCode,
      paymentDate: data.paymentDate.present
          ? data.paymentDate.value
          : this.paymentDate,
      paymentNotes: data.paymentNotes.present
          ? data.paymentNotes.value
          : this.paymentNotes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Document(')
          ..write('id: $id, ')
          ..write('fiscalYearId: $fiscalYearId, ')
          ..write('documentNumber: $documentNumber, ')
          ..write('accountingDocumentNumber: $accountingDocumentNumber, ')
          ..write('documentDate: $documentDate, ')
          ..write('personId: $personId, ')
          ..write('accountId: $accountId, ')
          ..write('totalAmount: $totalAmount, ')
          ..write('description: $description, ')
          ..write('personName: $personName, ')
          ..write('nationalId: $nationalId, ')
          ..write('bankName: $bankName, ')
          ..write('accountNumber: $accountNumber, ')
          ..write('shebaNumber: $shebaNumber, ')
          ..write('paymentTrackingCode: $paymentTrackingCode, ')
          ..write('paymentDate: $paymentDate, ')
          ..write('paymentNotes: $paymentNotes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    fiscalYearId,
    documentNumber,
    accountingDocumentNumber,
    documentDate,
    personId,
    accountId,
    totalAmount,
    description,
    personName,
    nationalId,
    bankName,
    accountNumber,
    shebaNumber,
    paymentTrackingCode,
    paymentDate,
    paymentNotes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Document &&
          other.id == this.id &&
          other.fiscalYearId == this.fiscalYearId &&
          other.documentNumber == this.documentNumber &&
          other.accountingDocumentNumber == this.accountingDocumentNumber &&
          other.documentDate == this.documentDate &&
          other.personId == this.personId &&
          other.accountId == this.accountId &&
          other.totalAmount == this.totalAmount &&
          other.description == this.description &&
          other.personName == this.personName &&
          other.nationalId == this.nationalId &&
          other.bankName == this.bankName &&
          other.accountNumber == this.accountNumber &&
          other.shebaNumber == this.shebaNumber &&
          other.paymentTrackingCode == this.paymentTrackingCode &&
          other.paymentDate == this.paymentDate &&
          other.paymentNotes == this.paymentNotes);
}

class DocumentsCompanion extends UpdateCompanion<Document> {
  final Value<int> id;
  final Value<int> fiscalYearId;
  final Value<String> documentNumber;
  final Value<String?> accountingDocumentNumber;
  final Value<String> documentDate;
  final Value<int> personId;
  final Value<int> accountId;
  final Value<double> totalAmount;
  final Value<String?> description;
  final Value<String?> personName;
  final Value<String?> nationalId;
  final Value<String?> bankName;
  final Value<String?> accountNumber;
  final Value<String?> shebaNumber;
  final Value<String?> paymentTrackingCode;
  final Value<String?> paymentDate;
  final Value<String?> paymentNotes;
  const DocumentsCompanion({
    this.id = const Value.absent(),
    this.fiscalYearId = const Value.absent(),
    this.documentNumber = const Value.absent(),
    this.accountingDocumentNumber = const Value.absent(),
    this.documentDate = const Value.absent(),
    this.personId = const Value.absent(),
    this.accountId = const Value.absent(),
    this.totalAmount = const Value.absent(),
    this.description = const Value.absent(),
    this.personName = const Value.absent(),
    this.nationalId = const Value.absent(),
    this.bankName = const Value.absent(),
    this.accountNumber = const Value.absent(),
    this.shebaNumber = const Value.absent(),
    this.paymentTrackingCode = const Value.absent(),
    this.paymentDate = const Value.absent(),
    this.paymentNotes = const Value.absent(),
  });
  DocumentsCompanion.insert({
    this.id = const Value.absent(),
    required int fiscalYearId,
    required String documentNumber,
    this.accountingDocumentNumber = const Value.absent(),
    required String documentDate,
    required int personId,
    required int accountId,
    required double totalAmount,
    this.description = const Value.absent(),
    this.personName = const Value.absent(),
    this.nationalId = const Value.absent(),
    this.bankName = const Value.absent(),
    this.accountNumber = const Value.absent(),
    this.shebaNumber = const Value.absent(),
    this.paymentTrackingCode = const Value.absent(),
    this.paymentDate = const Value.absent(),
    this.paymentNotes = const Value.absent(),
  }) : fiscalYearId = Value(fiscalYearId),
       documentNumber = Value(documentNumber),
       documentDate = Value(documentDate),
       personId = Value(personId),
       accountId = Value(accountId),
       totalAmount = Value(totalAmount);
  static Insertable<Document> custom({
    Expression<int>? id,
    Expression<int>? fiscalYearId,
    Expression<String>? documentNumber,
    Expression<String>? accountingDocumentNumber,
    Expression<String>? documentDate,
    Expression<int>? personId,
    Expression<int>? accountId,
    Expression<double>? totalAmount,
    Expression<String>? description,
    Expression<String>? personName,
    Expression<String>? nationalId,
    Expression<String>? bankName,
    Expression<String>? accountNumber,
    Expression<String>? shebaNumber,
    Expression<String>? paymentTrackingCode,
    Expression<String>? paymentDate,
    Expression<String>? paymentNotes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fiscalYearId != null) 'fiscal_year_id': fiscalYearId,
      if (documentNumber != null) 'document_number': documentNumber,
      if (accountingDocumentNumber != null)
        'accounting_document_number': accountingDocumentNumber,
      if (documentDate != null) 'document_date': documentDate,
      if (personId != null) 'person_id': personId,
      if (accountId != null) 'account_id': accountId,
      if (totalAmount != null) 'total_amount': totalAmount,
      if (description != null) 'description': description,
      if (personName != null) 'person_name': personName,
      if (nationalId != null) 'national_id': nationalId,
      if (bankName != null) 'bank_name': bankName,
      if (accountNumber != null) 'account_number': accountNumber,
      if (shebaNumber != null) 'sheba_number': shebaNumber,
      if (paymentTrackingCode != null)
        'payment_tracking_code': paymentTrackingCode,
      if (paymentDate != null) 'payment_date': paymentDate,
      if (paymentNotes != null) 'payment_notes': paymentNotes,
    });
  }

  DocumentsCompanion copyWith({
    Value<int>? id,
    Value<int>? fiscalYearId,
    Value<String>? documentNumber,
    Value<String?>? accountingDocumentNumber,
    Value<String>? documentDate,
    Value<int>? personId,
    Value<int>? accountId,
    Value<double>? totalAmount,
    Value<String?>? description,
    Value<String?>? personName,
    Value<String?>? nationalId,
    Value<String?>? bankName,
    Value<String?>? accountNumber,
    Value<String?>? shebaNumber,
    Value<String?>? paymentTrackingCode,
    Value<String?>? paymentDate,
    Value<String?>? paymentNotes,
  }) {
    return DocumentsCompanion(
      id: id ?? this.id,
      fiscalYearId: fiscalYearId ?? this.fiscalYearId,
      documentNumber: documentNumber ?? this.documentNumber,
      accountingDocumentNumber:
          accountingDocumentNumber ?? this.accountingDocumentNumber,
      documentDate: documentDate ?? this.documentDate,
      personId: personId ?? this.personId,
      accountId: accountId ?? this.accountId,
      totalAmount: totalAmount ?? this.totalAmount,
      description: description ?? this.description,
      personName: personName ?? this.personName,
      nationalId: nationalId ?? this.nationalId,
      bankName: bankName ?? this.bankName,
      accountNumber: accountNumber ?? this.accountNumber,
      shebaNumber: shebaNumber ?? this.shebaNumber,
      paymentTrackingCode: paymentTrackingCode ?? this.paymentTrackingCode,
      paymentDate: paymentDate ?? this.paymentDate,
      paymentNotes: paymentNotes ?? this.paymentNotes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (fiscalYearId.present) {
      map['fiscal_year_id'] = Variable<int>(fiscalYearId.value);
    }
    if (documentNumber.present) {
      map['document_number'] = Variable<String>(documentNumber.value);
    }
    if (accountingDocumentNumber.present) {
      map['accounting_document_number'] = Variable<String>(
        accountingDocumentNumber.value,
      );
    }
    if (documentDate.present) {
      map['document_date'] = Variable<String>(documentDate.value);
    }
    if (personId.present) {
      map['person_id'] = Variable<int>(personId.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<int>(accountId.value);
    }
    if (totalAmount.present) {
      map['total_amount'] = Variable<double>(totalAmount.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (personName.present) {
      map['person_name'] = Variable<String>(personName.value);
    }
    if (nationalId.present) {
      map['national_id'] = Variable<String>(nationalId.value);
    }
    if (bankName.present) {
      map['bank_name'] = Variable<String>(bankName.value);
    }
    if (accountNumber.present) {
      map['account_number'] = Variable<String>(accountNumber.value);
    }
    if (shebaNumber.present) {
      map['sheba_number'] = Variable<String>(shebaNumber.value);
    }
    if (paymentTrackingCode.present) {
      map['payment_tracking_code'] = Variable<String>(
        paymentTrackingCode.value,
      );
    }
    if (paymentDate.present) {
      map['payment_date'] = Variable<String>(paymentDate.value);
    }
    if (paymentNotes.present) {
      map['payment_notes'] = Variable<String>(paymentNotes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DocumentsCompanion(')
          ..write('id: $id, ')
          ..write('fiscalYearId: $fiscalYearId, ')
          ..write('documentNumber: $documentNumber, ')
          ..write('accountingDocumentNumber: $accountingDocumentNumber, ')
          ..write('documentDate: $documentDate, ')
          ..write('personId: $personId, ')
          ..write('accountId: $accountId, ')
          ..write('totalAmount: $totalAmount, ')
          ..write('description: $description, ')
          ..write('personName: $personName, ')
          ..write('nationalId: $nationalId, ')
          ..write('bankName: $bankName, ')
          ..write('accountNumber: $accountNumber, ')
          ..write('shebaNumber: $shebaNumber, ')
          ..write('paymentTrackingCode: $paymentTrackingCode, ')
          ..write('paymentDate: $paymentDate, ')
          ..write('paymentNotes: $paymentNotes')
          ..write(')'))
        .toString();
  }
}

class $DocumentItemsTable extends DocumentItems
    with TableInfo<$DocumentItemsTable, DocumentItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DocumentItemsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<int> projectId = GeneratedColumn<int>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES projects (id)',
    ),
  );
  static const VerificationMeta _resourceIdMeta = const VerificationMeta(
    'resourceId',
  );
  @override
  late final GeneratedColumn<int> resourceId = GeneratedColumn<int>(
    'resource_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES resources (id)',
    ),
  );
  static const VerificationMeta _faslIdMeta = const VerificationMeta('faslId');
  @override
  late final GeneratedColumn<int> faslId = GeneratedColumn<int>(
    'fasl_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES fasls (id)',
    ),
  );
  static const VerificationMeta _paymentTypeIdMeta = const VerificationMeta(
    'paymentTypeId',
  );
  @override
  late final GeneratedColumn<int> paymentTypeId = GeneratedColumn<int>(
    'payment_type_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES payment_types (id)',
    ),
  );
  static const VerificationMeta _workItemIdMeta = const VerificationMeta(
    'workItemId',
  );
  @override
  late final GeneratedColumn<int> workItemId = GeneratedColumn<int>(
    'work_item_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES work_items (id)',
    ),
  );
  static const VerificationMeta _workItemTitleMeta = const VerificationMeta(
    'workItemTitle',
  );
  @override
  late final GeneratedColumn<String> workItemTitle = GeneratedColumn<String>(
    'work_item_title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _workDescriptionMeta = const VerificationMeta(
    'workDescription',
  );
  @override
  late final GeneratedColumn<String> workDescription = GeneratedColumn<String>(
    'work_description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _workTotalAmountMeta = const VerificationMeta(
    'workTotalAmount',
  );
  @override
  late final GeneratedColumn<double> workTotalAmount = GeneratedColumn<double>(
    'work_total_amount',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _workPaidBeforeAmountMeta =
      const VerificationMeta('workPaidBeforeAmount');
  @override
  late final GeneratedColumn<double> workPaidBeforeAmount =
      GeneratedColumn<double>(
        'work_paid_before_amount',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    documentId,
    projectId,
    resourceId,
    faslId,
    paymentTypeId,
    workItemId,
    workItemTitle,
    workDescription,
    workTotalAmount,
    workPaidBeforeAmount,
    amount,
    description,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'document_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<DocumentItem> instance, {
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
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('resource_id')) {
      context.handle(
        _resourceIdMeta,
        resourceId.isAcceptableOrUnknown(data['resource_id']!, _resourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_resourceIdMeta);
    }
    if (data.containsKey('fasl_id')) {
      context.handle(
        _faslIdMeta,
        faslId.isAcceptableOrUnknown(data['fasl_id']!, _faslIdMeta),
      );
    } else if (isInserting) {
      context.missing(_faslIdMeta);
    }
    if (data.containsKey('payment_type_id')) {
      context.handle(
        _paymentTypeIdMeta,
        paymentTypeId.isAcceptableOrUnknown(
          data['payment_type_id']!,
          _paymentTypeIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_paymentTypeIdMeta);
    }
    if (data.containsKey('work_item_id')) {
      context.handle(
        _workItemIdMeta,
        workItemId.isAcceptableOrUnknown(
          data['work_item_id']!,
          _workItemIdMeta,
        ),
      );
    }
    if (data.containsKey('work_item_title')) {
      context.handle(
        _workItemTitleMeta,
        workItemTitle.isAcceptableOrUnknown(
          data['work_item_title']!,
          _workItemTitleMeta,
        ),
      );
    }
    if (data.containsKey('work_description')) {
      context.handle(
        _workDescriptionMeta,
        workDescription.isAcceptableOrUnknown(
          data['work_description']!,
          _workDescriptionMeta,
        ),
      );
    }
    if (data.containsKey('work_total_amount')) {
      context.handle(
        _workTotalAmountMeta,
        workTotalAmount.isAcceptableOrUnknown(
          data['work_total_amount']!,
          _workTotalAmountMeta,
        ),
      );
    }
    if (data.containsKey('work_paid_before_amount')) {
      context.handle(
        _workPaidBeforeAmountMeta,
        workPaidBeforeAmount.isAcceptableOrUnknown(
          data['work_paid_before_amount']!,
          _workPaidBeforeAmountMeta,
        ),
      );
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DocumentItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DocumentItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      documentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}document_id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}project_id'],
      )!,
      resourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}resource_id'],
      )!,
      faslId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fasl_id'],
      )!,
      paymentTypeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}payment_type_id'],
      )!,
      workItemId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}work_item_id'],
      ),
      workItemTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}work_item_title'],
      ),
      workDescription: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}work_description'],
      ),
      workTotalAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}work_total_amount'],
      ),
      workPaidBeforeAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}work_paid_before_amount'],
      ),
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
    );
  }

  @override
  $DocumentItemsTable createAlias(String alias) {
    return $DocumentItemsTable(attachedDatabase, alias);
  }
}

class DocumentItem extends DataClass implements Insertable<DocumentItem> {
  final int id;
  final int documentId;
  final int projectId;
  final int resourceId;
  final int faslId;
  final int paymentTypeId;
  final int? workItemId;
  final String? workItemTitle;
  final String? workDescription;
  final double? workTotalAmount;
  final double? workPaidBeforeAmount;
  final double amount;
  final String? description;
  const DocumentItem({
    required this.id,
    required this.documentId,
    required this.projectId,
    required this.resourceId,
    required this.faslId,
    required this.paymentTypeId,
    this.workItemId,
    this.workItemTitle,
    this.workDescription,
    this.workTotalAmount,
    this.workPaidBeforeAmount,
    required this.amount,
    this.description,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['document_id'] = Variable<int>(documentId);
    map['project_id'] = Variable<int>(projectId);
    map['resource_id'] = Variable<int>(resourceId);
    map['fasl_id'] = Variable<int>(faslId);
    map['payment_type_id'] = Variable<int>(paymentTypeId);
    if (!nullToAbsent || workItemId != null) {
      map['work_item_id'] = Variable<int>(workItemId);
    }
    if (!nullToAbsent || workItemTitle != null) {
      map['work_item_title'] = Variable<String>(workItemTitle);
    }
    if (!nullToAbsent || workDescription != null) {
      map['work_description'] = Variable<String>(workDescription);
    }
    if (!nullToAbsent || workTotalAmount != null) {
      map['work_total_amount'] = Variable<double>(workTotalAmount);
    }
    if (!nullToAbsent || workPaidBeforeAmount != null) {
      map['work_paid_before_amount'] = Variable<double>(workPaidBeforeAmount);
    }
    map['amount'] = Variable<double>(amount);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    return map;
  }

  DocumentItemsCompanion toCompanion(bool nullToAbsent) {
    return DocumentItemsCompanion(
      id: Value(id),
      documentId: Value(documentId),
      projectId: Value(projectId),
      resourceId: Value(resourceId),
      faslId: Value(faslId),
      paymentTypeId: Value(paymentTypeId),
      workItemId: workItemId == null && nullToAbsent
          ? const Value.absent()
          : Value(workItemId),
      workItemTitle: workItemTitle == null && nullToAbsent
          ? const Value.absent()
          : Value(workItemTitle),
      workDescription: workDescription == null && nullToAbsent
          ? const Value.absent()
          : Value(workDescription),
      workTotalAmount: workTotalAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(workTotalAmount),
      workPaidBeforeAmount: workPaidBeforeAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(workPaidBeforeAmount),
      amount: Value(amount),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
    );
  }

  factory DocumentItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DocumentItem(
      id: serializer.fromJson<int>(json['id']),
      documentId: serializer.fromJson<int>(json['documentId']),
      projectId: serializer.fromJson<int>(json['projectId']),
      resourceId: serializer.fromJson<int>(json['resourceId']),
      faslId: serializer.fromJson<int>(json['faslId']),
      paymentTypeId: serializer.fromJson<int>(json['paymentTypeId']),
      workItemId: serializer.fromJson<int?>(json['workItemId']),
      workItemTitle: serializer.fromJson<String?>(json['workItemTitle']),
      workDescription: serializer.fromJson<String?>(json['workDescription']),
      workTotalAmount: serializer.fromJson<double?>(json['workTotalAmount']),
      workPaidBeforeAmount: serializer.fromJson<double?>(
        json['workPaidBeforeAmount'],
      ),
      amount: serializer.fromJson<double>(json['amount']),
      description: serializer.fromJson<String?>(json['description']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'documentId': serializer.toJson<int>(documentId),
      'projectId': serializer.toJson<int>(projectId),
      'resourceId': serializer.toJson<int>(resourceId),
      'faslId': serializer.toJson<int>(faslId),
      'paymentTypeId': serializer.toJson<int>(paymentTypeId),
      'workItemId': serializer.toJson<int?>(workItemId),
      'workItemTitle': serializer.toJson<String?>(workItemTitle),
      'workDescription': serializer.toJson<String?>(workDescription),
      'workTotalAmount': serializer.toJson<double?>(workTotalAmount),
      'workPaidBeforeAmount': serializer.toJson<double?>(workPaidBeforeAmount),
      'amount': serializer.toJson<double>(amount),
      'description': serializer.toJson<String?>(description),
    };
  }

  DocumentItem copyWith({
    int? id,
    int? documentId,
    int? projectId,
    int? resourceId,
    int? faslId,
    int? paymentTypeId,
    Value<int?> workItemId = const Value.absent(),
    Value<String?> workItemTitle = const Value.absent(),
    Value<String?> workDescription = const Value.absent(),
    Value<double?> workTotalAmount = const Value.absent(),
    Value<double?> workPaidBeforeAmount = const Value.absent(),
    double? amount,
    Value<String?> description = const Value.absent(),
  }) => DocumentItem(
    id: id ?? this.id,
    documentId: documentId ?? this.documentId,
    projectId: projectId ?? this.projectId,
    resourceId: resourceId ?? this.resourceId,
    faslId: faslId ?? this.faslId,
    paymentTypeId: paymentTypeId ?? this.paymentTypeId,
    workItemId: workItemId.present ? workItemId.value : this.workItemId,
    workItemTitle: workItemTitle.present
        ? workItemTitle.value
        : this.workItemTitle,
    workDescription: workDescription.present
        ? workDescription.value
        : this.workDescription,
    workTotalAmount: workTotalAmount.present
        ? workTotalAmount.value
        : this.workTotalAmount,
    workPaidBeforeAmount: workPaidBeforeAmount.present
        ? workPaidBeforeAmount.value
        : this.workPaidBeforeAmount,
    amount: amount ?? this.amount,
    description: description.present ? description.value : this.description,
  );
  DocumentItem copyWithCompanion(DocumentItemsCompanion data) {
    return DocumentItem(
      id: data.id.present ? data.id.value : this.id,
      documentId: data.documentId.present
          ? data.documentId.value
          : this.documentId,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      resourceId: data.resourceId.present
          ? data.resourceId.value
          : this.resourceId,
      faslId: data.faslId.present ? data.faslId.value : this.faslId,
      paymentTypeId: data.paymentTypeId.present
          ? data.paymentTypeId.value
          : this.paymentTypeId,
      workItemId: data.workItemId.present
          ? data.workItemId.value
          : this.workItemId,
      workItemTitle: data.workItemTitle.present
          ? data.workItemTitle.value
          : this.workItemTitle,
      workDescription: data.workDescription.present
          ? data.workDescription.value
          : this.workDescription,
      workTotalAmount: data.workTotalAmount.present
          ? data.workTotalAmount.value
          : this.workTotalAmount,
      workPaidBeforeAmount: data.workPaidBeforeAmount.present
          ? data.workPaidBeforeAmount.value
          : this.workPaidBeforeAmount,
      amount: data.amount.present ? data.amount.value : this.amount,
      description: data.description.present
          ? data.description.value
          : this.description,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DocumentItem(')
          ..write('id: $id, ')
          ..write('documentId: $documentId, ')
          ..write('projectId: $projectId, ')
          ..write('resourceId: $resourceId, ')
          ..write('faslId: $faslId, ')
          ..write('paymentTypeId: $paymentTypeId, ')
          ..write('workItemId: $workItemId, ')
          ..write('workItemTitle: $workItemTitle, ')
          ..write('workDescription: $workDescription, ')
          ..write('workTotalAmount: $workTotalAmount, ')
          ..write('workPaidBeforeAmount: $workPaidBeforeAmount, ')
          ..write('amount: $amount, ')
          ..write('description: $description')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    documentId,
    projectId,
    resourceId,
    faslId,
    paymentTypeId,
    workItemId,
    workItemTitle,
    workDescription,
    workTotalAmount,
    workPaidBeforeAmount,
    amount,
    description,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DocumentItem &&
          other.id == this.id &&
          other.documentId == this.documentId &&
          other.projectId == this.projectId &&
          other.resourceId == this.resourceId &&
          other.faslId == this.faslId &&
          other.paymentTypeId == this.paymentTypeId &&
          other.workItemId == this.workItemId &&
          other.workItemTitle == this.workItemTitle &&
          other.workDescription == this.workDescription &&
          other.workTotalAmount == this.workTotalAmount &&
          other.workPaidBeforeAmount == this.workPaidBeforeAmount &&
          other.amount == this.amount &&
          other.description == this.description);
}

class DocumentItemsCompanion extends UpdateCompanion<DocumentItem> {
  final Value<int> id;
  final Value<int> documentId;
  final Value<int> projectId;
  final Value<int> resourceId;
  final Value<int> faslId;
  final Value<int> paymentTypeId;
  final Value<int?> workItemId;
  final Value<String?> workItemTitle;
  final Value<String?> workDescription;
  final Value<double?> workTotalAmount;
  final Value<double?> workPaidBeforeAmount;
  final Value<double> amount;
  final Value<String?> description;
  const DocumentItemsCompanion({
    this.id = const Value.absent(),
    this.documentId = const Value.absent(),
    this.projectId = const Value.absent(),
    this.resourceId = const Value.absent(),
    this.faslId = const Value.absent(),
    this.paymentTypeId = const Value.absent(),
    this.workItemId = const Value.absent(),
    this.workItemTitle = const Value.absent(),
    this.workDescription = const Value.absent(),
    this.workTotalAmount = const Value.absent(),
    this.workPaidBeforeAmount = const Value.absent(),
    this.amount = const Value.absent(),
    this.description = const Value.absent(),
  });
  DocumentItemsCompanion.insert({
    this.id = const Value.absent(),
    required int documentId,
    required int projectId,
    required int resourceId,
    required int faslId,
    required int paymentTypeId,
    this.workItemId = const Value.absent(),
    this.workItemTitle = const Value.absent(),
    this.workDescription = const Value.absent(),
    this.workTotalAmount = const Value.absent(),
    this.workPaidBeforeAmount = const Value.absent(),
    required double amount,
    this.description = const Value.absent(),
  }) : documentId = Value(documentId),
       projectId = Value(projectId),
       resourceId = Value(resourceId),
       faslId = Value(faslId),
       paymentTypeId = Value(paymentTypeId),
       amount = Value(amount);
  static Insertable<DocumentItem> custom({
    Expression<int>? id,
    Expression<int>? documentId,
    Expression<int>? projectId,
    Expression<int>? resourceId,
    Expression<int>? faslId,
    Expression<int>? paymentTypeId,
    Expression<int>? workItemId,
    Expression<String>? workItemTitle,
    Expression<String>? workDescription,
    Expression<double>? workTotalAmount,
    Expression<double>? workPaidBeforeAmount,
    Expression<double>? amount,
    Expression<String>? description,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (documentId != null) 'document_id': documentId,
      if (projectId != null) 'project_id': projectId,
      if (resourceId != null) 'resource_id': resourceId,
      if (faslId != null) 'fasl_id': faslId,
      if (paymentTypeId != null) 'payment_type_id': paymentTypeId,
      if (workItemId != null) 'work_item_id': workItemId,
      if (workItemTitle != null) 'work_item_title': workItemTitle,
      if (workDescription != null) 'work_description': workDescription,
      if (workTotalAmount != null) 'work_total_amount': workTotalAmount,
      if (workPaidBeforeAmount != null)
        'work_paid_before_amount': workPaidBeforeAmount,
      if (amount != null) 'amount': amount,
      if (description != null) 'description': description,
    });
  }

  DocumentItemsCompanion copyWith({
    Value<int>? id,
    Value<int>? documentId,
    Value<int>? projectId,
    Value<int>? resourceId,
    Value<int>? faslId,
    Value<int>? paymentTypeId,
    Value<int?>? workItemId,
    Value<String?>? workItemTitle,
    Value<String?>? workDescription,
    Value<double?>? workTotalAmount,
    Value<double?>? workPaidBeforeAmount,
    Value<double>? amount,
    Value<String?>? description,
  }) {
    return DocumentItemsCompanion(
      id: id ?? this.id,
      documentId: documentId ?? this.documentId,
      projectId: projectId ?? this.projectId,
      resourceId: resourceId ?? this.resourceId,
      faslId: faslId ?? this.faslId,
      paymentTypeId: paymentTypeId ?? this.paymentTypeId,
      workItemId: workItemId ?? this.workItemId,
      workItemTitle: workItemTitle ?? this.workItemTitle,
      workDescription: workDescription ?? this.workDescription,
      workTotalAmount: workTotalAmount ?? this.workTotalAmount,
      workPaidBeforeAmount: workPaidBeforeAmount ?? this.workPaidBeforeAmount,
      amount: amount ?? this.amount,
      description: description ?? this.description,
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
    if (projectId.present) {
      map['project_id'] = Variable<int>(projectId.value);
    }
    if (resourceId.present) {
      map['resource_id'] = Variable<int>(resourceId.value);
    }
    if (faslId.present) {
      map['fasl_id'] = Variable<int>(faslId.value);
    }
    if (paymentTypeId.present) {
      map['payment_type_id'] = Variable<int>(paymentTypeId.value);
    }
    if (workItemId.present) {
      map['work_item_id'] = Variable<int>(workItemId.value);
    }
    if (workItemTitle.present) {
      map['work_item_title'] = Variable<String>(workItemTitle.value);
    }
    if (workDescription.present) {
      map['work_description'] = Variable<String>(workDescription.value);
    }
    if (workTotalAmount.present) {
      map['work_total_amount'] = Variable<double>(workTotalAmount.value);
    }
    if (workPaidBeforeAmount.present) {
      map['work_paid_before_amount'] = Variable<double>(
        workPaidBeforeAmount.value,
      );
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DocumentItemsCompanion(')
          ..write('id: $id, ')
          ..write('documentId: $documentId, ')
          ..write('projectId: $projectId, ')
          ..write('resourceId: $resourceId, ')
          ..write('faslId: $faslId, ')
          ..write('paymentTypeId: $paymentTypeId, ')
          ..write('workItemId: $workItemId, ')
          ..write('workItemTitle: $workItemTitle, ')
          ..write('workDescription: $workDescription, ')
          ..write('workTotalAmount: $workTotalAmount, ')
          ..write('workPaidBeforeAmount: $workPaidBeforeAmount, ')
          ..write('amount: $amount, ')
          ..write('description: $description')
          ..write(')'))
        .toString();
  }
}

class $DocumentSignaturesTable extends DocumentSignatures
    with TableInfo<$DocumentSignaturesTable, DocumentSignature> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DocumentSignaturesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _roleIdMeta = const VerificationMeta('roleId');
  @override
  late final GeneratedColumn<int> roleId = GeneratedColumn<int>(
    'role_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES signature_roles (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _signerIdMeta = const VerificationMeta(
    'signerId',
  );
  @override
  late final GeneratedColumn<int> signerId = GeneratedColumn<int>(
    'signer_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES signers (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _pageKeyMeta = const VerificationMeta(
    'pageKey',
  );
  @override
  late final GeneratedColumn<String> pageKey = GeneratedColumn<String>(
    'page_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleNumberMeta = const VerificationMeta(
    'roleNumber',
  );
  @override
  late final GeneratedColumn<int> roleNumber = GeneratedColumn<int>(
    'role_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleTitleMeta = const VerificationMeta(
    'roleTitle',
  );
  @override
  late final GeneratedColumn<String> roleTitle = GeneratedColumn<String>(
    'role_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _signerNameMeta = const VerificationMeta(
    'signerName',
  );
  @override
  late final GeneratedColumn<String> signerName = GeneratedColumn<String>(
    'signer_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    documentId,
    roleId,
    signerId,
    pageKey,
    roleNumber,
    roleTitle,
    signerName,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'document_signatures';
  @override
  VerificationContext validateIntegrity(
    Insertable<DocumentSignature> instance, {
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
    if (data.containsKey('role_id')) {
      context.handle(
        _roleIdMeta,
        roleId.isAcceptableOrUnknown(data['role_id']!, _roleIdMeta),
      );
    }
    if (data.containsKey('signer_id')) {
      context.handle(
        _signerIdMeta,
        signerId.isAcceptableOrUnknown(data['signer_id']!, _signerIdMeta),
      );
    }
    if (data.containsKey('page_key')) {
      context.handle(
        _pageKeyMeta,
        pageKey.isAcceptableOrUnknown(data['page_key']!, _pageKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_pageKeyMeta);
    }
    if (data.containsKey('role_number')) {
      context.handle(
        _roleNumberMeta,
        roleNumber.isAcceptableOrUnknown(data['role_number']!, _roleNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_roleNumberMeta);
    }
    if (data.containsKey('role_title')) {
      context.handle(
        _roleTitleMeta,
        roleTitle.isAcceptableOrUnknown(data['role_title']!, _roleTitleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleTitleMeta);
    }
    if (data.containsKey('signer_name')) {
      context.handle(
        _signerNameMeta,
        signerName.isAcceptableOrUnknown(data['signer_name']!, _signerNameMeta),
      );
    } else if (isInserting) {
      context.missing(_signerNameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DocumentSignature map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DocumentSignature(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      documentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}document_id'],
      )!,
      roleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}role_id'],
      ),
      signerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}signer_id'],
      ),
      pageKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}page_key'],
      )!,
      roleNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}role_number'],
      )!,
      roleTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role_title'],
      )!,
      signerName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}signer_name'],
      )!,
    );
  }

  @override
  $DocumentSignaturesTable createAlias(String alias) {
    return $DocumentSignaturesTable(attachedDatabase, alias);
  }
}

class DocumentSignature extends DataClass
    implements Insertable<DocumentSignature> {
  final int id;
  final int documentId;
  final int? roleId;
  final int? signerId;
  final String pageKey;
  final int roleNumber;
  final String roleTitle;
  final String signerName;
  const DocumentSignature({
    required this.id,
    required this.documentId,
    this.roleId,
    this.signerId,
    required this.pageKey,
    required this.roleNumber,
    required this.roleTitle,
    required this.signerName,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['document_id'] = Variable<int>(documentId);
    if (!nullToAbsent || roleId != null) {
      map['role_id'] = Variable<int>(roleId);
    }
    if (!nullToAbsent || signerId != null) {
      map['signer_id'] = Variable<int>(signerId);
    }
    map['page_key'] = Variable<String>(pageKey);
    map['role_number'] = Variable<int>(roleNumber);
    map['role_title'] = Variable<String>(roleTitle);
    map['signer_name'] = Variable<String>(signerName);
    return map;
  }

  DocumentSignaturesCompanion toCompanion(bool nullToAbsent) {
    return DocumentSignaturesCompanion(
      id: Value(id),
      documentId: Value(documentId),
      roleId: roleId == null && nullToAbsent
          ? const Value.absent()
          : Value(roleId),
      signerId: signerId == null && nullToAbsent
          ? const Value.absent()
          : Value(signerId),
      pageKey: Value(pageKey),
      roleNumber: Value(roleNumber),
      roleTitle: Value(roleTitle),
      signerName: Value(signerName),
    );
  }

  factory DocumentSignature.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DocumentSignature(
      id: serializer.fromJson<int>(json['id']),
      documentId: serializer.fromJson<int>(json['documentId']),
      roleId: serializer.fromJson<int?>(json['roleId']),
      signerId: serializer.fromJson<int?>(json['signerId']),
      pageKey: serializer.fromJson<String>(json['pageKey']),
      roleNumber: serializer.fromJson<int>(json['roleNumber']),
      roleTitle: serializer.fromJson<String>(json['roleTitle']),
      signerName: serializer.fromJson<String>(json['signerName']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'documentId': serializer.toJson<int>(documentId),
      'roleId': serializer.toJson<int?>(roleId),
      'signerId': serializer.toJson<int?>(signerId),
      'pageKey': serializer.toJson<String>(pageKey),
      'roleNumber': serializer.toJson<int>(roleNumber),
      'roleTitle': serializer.toJson<String>(roleTitle),
      'signerName': serializer.toJson<String>(signerName),
    };
  }

  DocumentSignature copyWith({
    int? id,
    int? documentId,
    Value<int?> roleId = const Value.absent(),
    Value<int?> signerId = const Value.absent(),
    String? pageKey,
    int? roleNumber,
    String? roleTitle,
    String? signerName,
  }) => DocumentSignature(
    id: id ?? this.id,
    documentId: documentId ?? this.documentId,
    roleId: roleId.present ? roleId.value : this.roleId,
    signerId: signerId.present ? signerId.value : this.signerId,
    pageKey: pageKey ?? this.pageKey,
    roleNumber: roleNumber ?? this.roleNumber,
    roleTitle: roleTitle ?? this.roleTitle,
    signerName: signerName ?? this.signerName,
  );
  DocumentSignature copyWithCompanion(DocumentSignaturesCompanion data) {
    return DocumentSignature(
      id: data.id.present ? data.id.value : this.id,
      documentId: data.documentId.present
          ? data.documentId.value
          : this.documentId,
      roleId: data.roleId.present ? data.roleId.value : this.roleId,
      signerId: data.signerId.present ? data.signerId.value : this.signerId,
      pageKey: data.pageKey.present ? data.pageKey.value : this.pageKey,
      roleNumber: data.roleNumber.present
          ? data.roleNumber.value
          : this.roleNumber,
      roleTitle: data.roleTitle.present ? data.roleTitle.value : this.roleTitle,
      signerName: data.signerName.present
          ? data.signerName.value
          : this.signerName,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DocumentSignature(')
          ..write('id: $id, ')
          ..write('documentId: $documentId, ')
          ..write('roleId: $roleId, ')
          ..write('signerId: $signerId, ')
          ..write('pageKey: $pageKey, ')
          ..write('roleNumber: $roleNumber, ')
          ..write('roleTitle: $roleTitle, ')
          ..write('signerName: $signerName')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    documentId,
    roleId,
    signerId,
    pageKey,
    roleNumber,
    roleTitle,
    signerName,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DocumentSignature &&
          other.id == this.id &&
          other.documentId == this.documentId &&
          other.roleId == this.roleId &&
          other.signerId == this.signerId &&
          other.pageKey == this.pageKey &&
          other.roleNumber == this.roleNumber &&
          other.roleTitle == this.roleTitle &&
          other.signerName == this.signerName);
}

class DocumentSignaturesCompanion extends UpdateCompanion<DocumentSignature> {
  final Value<int> id;
  final Value<int> documentId;
  final Value<int?> roleId;
  final Value<int?> signerId;
  final Value<String> pageKey;
  final Value<int> roleNumber;
  final Value<String> roleTitle;
  final Value<String> signerName;
  const DocumentSignaturesCompanion({
    this.id = const Value.absent(),
    this.documentId = const Value.absent(),
    this.roleId = const Value.absent(),
    this.signerId = const Value.absent(),
    this.pageKey = const Value.absent(),
    this.roleNumber = const Value.absent(),
    this.roleTitle = const Value.absent(),
    this.signerName = const Value.absent(),
  });
  DocumentSignaturesCompanion.insert({
    this.id = const Value.absent(),
    required int documentId,
    this.roleId = const Value.absent(),
    this.signerId = const Value.absent(),
    required String pageKey,
    required int roleNumber,
    required String roleTitle,
    required String signerName,
  }) : documentId = Value(documentId),
       pageKey = Value(pageKey),
       roleNumber = Value(roleNumber),
       roleTitle = Value(roleTitle),
       signerName = Value(signerName);
  static Insertable<DocumentSignature> custom({
    Expression<int>? id,
    Expression<int>? documentId,
    Expression<int>? roleId,
    Expression<int>? signerId,
    Expression<String>? pageKey,
    Expression<int>? roleNumber,
    Expression<String>? roleTitle,
    Expression<String>? signerName,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (documentId != null) 'document_id': documentId,
      if (roleId != null) 'role_id': roleId,
      if (signerId != null) 'signer_id': signerId,
      if (pageKey != null) 'page_key': pageKey,
      if (roleNumber != null) 'role_number': roleNumber,
      if (roleTitle != null) 'role_title': roleTitle,
      if (signerName != null) 'signer_name': signerName,
    });
  }

  DocumentSignaturesCompanion copyWith({
    Value<int>? id,
    Value<int>? documentId,
    Value<int?>? roleId,
    Value<int?>? signerId,
    Value<String>? pageKey,
    Value<int>? roleNumber,
    Value<String>? roleTitle,
    Value<String>? signerName,
  }) {
    return DocumentSignaturesCompanion(
      id: id ?? this.id,
      documentId: documentId ?? this.documentId,
      roleId: roleId ?? this.roleId,
      signerId: signerId ?? this.signerId,
      pageKey: pageKey ?? this.pageKey,
      roleNumber: roleNumber ?? this.roleNumber,
      roleTitle: roleTitle ?? this.roleTitle,
      signerName: signerName ?? this.signerName,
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
    if (roleId.present) {
      map['role_id'] = Variable<int>(roleId.value);
    }
    if (signerId.present) {
      map['signer_id'] = Variable<int>(signerId.value);
    }
    if (pageKey.present) {
      map['page_key'] = Variable<String>(pageKey.value);
    }
    if (roleNumber.present) {
      map['role_number'] = Variable<int>(roleNumber.value);
    }
    if (roleTitle.present) {
      map['role_title'] = Variable<String>(roleTitle.value);
    }
    if (signerName.present) {
      map['signer_name'] = Variable<String>(signerName.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DocumentSignaturesCompanion(')
          ..write('id: $id, ')
          ..write('documentId: $documentId, ')
          ..write('roleId: $roleId, ')
          ..write('signerId: $signerId, ')
          ..write('pageKey: $pageKey, ')
          ..write('roleNumber: $roleNumber, ')
          ..write('roleTitle: $roleTitle, ')
          ..write('signerName: $signerName')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $FiscalYearsTable fiscalYears = $FiscalYearsTable(this);
  late final $DesignsTable designs = $DesignsTable(this);
  late final $ProjectsTable projects = $ProjectsTable(this);
  late final $ResourcesTable resources = $ResourcesTable(this);
  late final $FaslsTable fasls = $FaslsTable(this);
  late final $PaymentTypesTable paymentTypes = $PaymentTypesTable(this);
  late final $AllocationsTable allocations = $AllocationsTable(this);
  late final $PersonsTable persons = $PersonsTable(this);
  late final $AccountsTable accounts = $AccountsTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $SignersTable signers = $SignersTable(this);
  late final $SignatureRolesTable signatureRoles = $SignatureRolesTable(this);
  late final $RoleSignersTable roleSigners = $RoleSignersTable(this);
  late final $WorkItemsTable workItems = $WorkItemsTable(this);
  late final $DocumentsTable documents = $DocumentsTable(this);
  late final $DocumentItemsTable documentItems = $DocumentItemsTable(this);
  late final $DocumentSignaturesTable documentSignatures =
      $DocumentSignaturesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    fiscalYears,
    designs,
    projects,
    resources,
    fasls,
    paymentTypes,
    allocations,
    persons,
    accounts,
    appSettings,
    signers,
    signatureRoles,
    roleSigners,
    workItems,
    documents,
    documentItems,
    documentSignatures,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'persons',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('accounts', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'signers',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('signature_roles', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'signature_roles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('role_signers', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'signers',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('role_signers', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'documents',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('document_items', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'documents',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('document_signatures', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'signature_roles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('document_signatures', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'signers',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('document_signatures', kind: UpdateKind.update)],
    ),
  ]);
}

typedef $$FiscalYearsTableCreateCompanionBuilder =
    FiscalYearsCompanion Function({
      Value<int> id,
      required String title,
      Value<int> isActive,
    });
typedef $$FiscalYearsTableUpdateCompanionBuilder =
    FiscalYearsCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<int> isActive,
    });

final class $$FiscalYearsTableReferences
    extends BaseReferences<_$AppDatabase, $FiscalYearsTable, FiscalYear> {
  $$FiscalYearsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$DesignsTable, List<Design>> _designsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.designs,
    aliasName: 'fiscal_years__id__designs__fiscal_year_id',
  );

  $$DesignsTableProcessedTableManager get designsRefs {
    final manager = $$DesignsTableTableManager(
      $_db,
      $_db.designs,
    ).filter((f) => f.fiscalYearId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_designsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$WorkItemsTable, List<WorkItem>>
  _workItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.workItems,
    aliasName: 'fiscal_years__id__work_items__fiscal_year_id',
  );

  $$WorkItemsTableProcessedTableManager get workItemsRefs {
    final manager = $$WorkItemsTableTableManager(
      $_db,
      $_db.workItems,
    ).filter((f) => f.fiscalYearId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_workItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DocumentsTable, List<Document>>
  _documentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.documents,
    aliasName: 'fiscal_years__id__documents__fiscal_year_id',
  );

  $$DocumentsTableProcessedTableManager get documentsRefs {
    final manager = $$DocumentsTableTableManager(
      $_db,
      $_db.documents,
    ).filter((f) => f.fiscalYearId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_documentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$FiscalYearsTableFilterComposer
    extends Composer<_$AppDatabase, $FiscalYearsTable> {
  $$FiscalYearsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> designsRefs(
    Expression<bool> Function($$DesignsTableFilterComposer f) f,
  ) {
    final $$DesignsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.designs,
      getReferencedColumn: (t) => t.fiscalYearId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DesignsTableFilterComposer(
            $db: $db,
            $table: $db.designs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> workItemsRefs(
    Expression<bool> Function($$WorkItemsTableFilterComposer f) f,
  ) {
    final $$WorkItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workItems,
      getReferencedColumn: (t) => t.fiscalYearId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkItemsTableFilterComposer(
            $db: $db,
            $table: $db.workItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> documentsRefs(
    Expression<bool> Function($$DocumentsTableFilterComposer f) f,
  ) {
    final $$DocumentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documents,
      getReferencedColumn: (t) => t.fiscalYearId,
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
    return f(composer);
  }
}

class $$FiscalYearsTableOrderingComposer
    extends Composer<_$AppDatabase, $FiscalYearsTable> {
  $$FiscalYearsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FiscalYearsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FiscalYearsTable> {
  $$FiscalYearsTableAnnotationComposer({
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

  GeneratedColumn<int> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  Expression<T> designsRefs<T extends Object>(
    Expression<T> Function($$DesignsTableAnnotationComposer a) f,
  ) {
    final $$DesignsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.designs,
      getReferencedColumn: (t) => t.fiscalYearId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DesignsTableAnnotationComposer(
            $db: $db,
            $table: $db.designs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> workItemsRefs<T extends Object>(
    Expression<T> Function($$WorkItemsTableAnnotationComposer a) f,
  ) {
    final $$WorkItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workItems,
      getReferencedColumn: (t) => t.fiscalYearId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.workItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> documentsRefs<T extends Object>(
    Expression<T> Function($$DocumentsTableAnnotationComposer a) f,
  ) {
    final $$DocumentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documents,
      getReferencedColumn: (t) => t.fiscalYearId,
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
    return f(composer);
  }
}

class $$FiscalYearsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FiscalYearsTable,
          FiscalYear,
          $$FiscalYearsTableFilterComposer,
          $$FiscalYearsTableOrderingComposer,
          $$FiscalYearsTableAnnotationComposer,
          $$FiscalYearsTableCreateCompanionBuilder,
          $$FiscalYearsTableUpdateCompanionBuilder,
          (FiscalYear, $$FiscalYearsTableReferences),
          FiscalYear,
          PrefetchHooks Function({
            bool designsRefs,
            bool workItemsRefs,
            bool documentsRefs,
          })
        > {
  $$FiscalYearsTableTableManager(_$AppDatabase db, $FiscalYearsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FiscalYearsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FiscalYearsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FiscalYearsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<int> isActive = const Value.absent(),
          }) => FiscalYearsCompanion(id: id, title: title, isActive: isActive),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                Value<int> isActive = const Value.absent(),
              }) => FiscalYearsCompanion.insert(
                id: id,
                title: title,
                isActive: isActive,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FiscalYearsTable, FiscalYear>(table),
                  $$FiscalYearsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                designsRefs = false,
                workItemsRefs = false,
                documentsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (designsRefs) db.designs,
                    if (workItemsRefs) db.workItems,
                    if (documentsRefs) db.documents,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (designsRefs)
                        await $_getPrefetchedDataByColumns<
                          FiscalYear,
                          $FiscalYearsTable,
                          Design,
                          $DesignsTable
                        >(
                          currentTable: table,
                          referencedTable: $$FiscalYearsTableReferences
                              ._designsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FiscalYearsTableReferences(
                                db,
                                table,
                                p0,
                              ).designsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'fiscal_year_id',
                          typedResults: items,
                        ),
                      if (workItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          FiscalYear,
                          $FiscalYearsTable,
                          WorkItem,
                          $WorkItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$FiscalYearsTableReferences
                              ._workItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FiscalYearsTableReferences(
                                db,
                                table,
                                p0,
                              ).workItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'fiscal_year_id',
                          typedResults: items,
                        ),
                      if (documentsRefs)
                        await $_getPrefetchedDataByColumns<
                          FiscalYear,
                          $FiscalYearsTable,
                          Document,
                          $DocumentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$FiscalYearsTableReferences
                              ._documentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FiscalYearsTableReferences(
                                db,
                                table,
                                p0,
                              ).documentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'fiscal_year_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$FiscalYearsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FiscalYearsTable,
      FiscalYear,
      $$FiscalYearsTableFilterComposer,
      $$FiscalYearsTableOrderingComposer,
      $$FiscalYearsTableAnnotationComposer,
      $$FiscalYearsTableCreateCompanionBuilder,
      $$FiscalYearsTableUpdateCompanionBuilder,
      (FiscalYear, $$FiscalYearsTableReferences),
      FiscalYear,
      PrefetchHooks Function({
        bool designsRefs,
        bool workItemsRefs,
        bool documentsRefs,
      })
    >;
typedef $$DesignsTableCreateCompanionBuilder = DesignsCompanion Function({
  Value<int> id,
  required int fiscalYearId,
  Value<String?> code,
  required String title,
  Value<String?> shortTitle,
});
typedef $$DesignsTableUpdateCompanionBuilder = DesignsCompanion Function({
  Value<int> id,
  Value<int> fiscalYearId,
  Value<String?> code,
  Value<String> title,
  Value<String?> shortTitle,
});

final class $$DesignsTableReferences
    extends BaseReferences<_$AppDatabase, $DesignsTable, Design> {
  $$DesignsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $FiscalYearsTable _fiscalYearIdTable(_$AppDatabase db) =>
      db.fiscalYears.createAlias('designs__fiscal_year_id__fiscal_years__id');

  $$FiscalYearsTableProcessedTableManager get fiscalYearId {
    final $_column = $_itemColumn<int>('fiscal_year_id')!;

    final manager = $$FiscalYearsTableTableManager(
      $_db,
      $_db.fiscalYears,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_fiscalYearIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ProjectsTable, List<Project>> _projectsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.projects,
    aliasName: 'designs__id__projects__design_id',
  );

  $$ProjectsTableProcessedTableManager get projectsRefs {
    final manager = $$ProjectsTableTableManager(
      $_db,
      $_db.projects,
    ).filter((f) => f.designId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_projectsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DesignsTableFilterComposer
    extends Composer<_$AppDatabase, $DesignsTable> {
  $$DesignsTableFilterComposer({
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

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shortTitle => $composableBuilder(
    column: $table.shortTitle,
    builder: (column) => ColumnFilters(column),
  );

  $$FiscalYearsTableFilterComposer get fiscalYearId {
    final $$FiscalYearsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fiscalYearId,
      referencedTable: $db.fiscalYears,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FiscalYearsTableFilterComposer(
            $db: $db,
            $table: $db.fiscalYears,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> projectsRefs(
    Expression<bool> Function($$ProjectsTableFilterComposer f) f,
  ) {
    final $$ProjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.designId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableFilterComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DesignsTableOrderingComposer
    extends Composer<_$AppDatabase, $DesignsTable> {
  $$DesignsTableOrderingComposer({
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

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shortTitle => $composableBuilder(
    column: $table.shortTitle,
    builder: (column) => ColumnOrderings(column),
  );

  $$FiscalYearsTableOrderingComposer get fiscalYearId {
    final $$FiscalYearsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fiscalYearId,
      referencedTable: $db.fiscalYears,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FiscalYearsTableOrderingComposer(
            $db: $db,
            $table: $db.fiscalYears,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DesignsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DesignsTable> {
  $$DesignsTableAnnotationComposer({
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

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get shortTitle => $composableBuilder(
    column: $table.shortTitle,
    builder: (column) => column,
  );

  $$FiscalYearsTableAnnotationComposer get fiscalYearId {
    final $$FiscalYearsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fiscalYearId,
      referencedTable: $db.fiscalYears,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FiscalYearsTableAnnotationComposer(
            $db: $db,
            $table: $db.fiscalYears,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> projectsRefs<T extends Object>(
    Expression<T> Function($$ProjectsTableAnnotationComposer a) f,
  ) {
    final $$ProjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.designId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DesignsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DesignsTable,
          Design,
          $$DesignsTableFilterComposer,
          $$DesignsTableOrderingComposer,
          $$DesignsTableAnnotationComposer,
          $$DesignsTableCreateCompanionBuilder,
          $$DesignsTableUpdateCompanionBuilder,
          (Design, $$DesignsTableReferences),
          Design,
          PrefetchHooks Function({bool fiscalYearId, bool projectsRefs})
        > {
  $$DesignsTableTableManager(_$AppDatabase db, $DesignsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DesignsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DesignsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DesignsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> fiscalYearId = const Value.absent(),
                Value<String?> code = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> shortTitle = const Value.absent(),
              }) => DesignsCompanion(
                id: id,
                fiscalYearId: fiscalYearId,
                code: code,
                title: title,
                shortTitle: shortTitle,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int fiscalYearId,
                Value<String?> code = const Value.absent(),
                required String title,
                Value<String?> shortTitle = const Value.absent(),
              }) => DesignsCompanion.insert(
                id: id,
                fiscalYearId: fiscalYearId,
                code: code,
                title: title,
                shortTitle: shortTitle,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DesignsTable, Design>(table),
                  $$DesignsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({fiscalYearId = false, projectsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [if (projectsRefs) db.projects],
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
                        if (fiscalYearId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.fiscalYearId,
                            referencedTable: $$DesignsTableReferences
                                ._fiscalYearIdTable(db),
                            referencedColumn: $$DesignsTableReferences
                                ._fiscalYearIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (projectsRefs)
                        await $_getPrefetchedDataByColumns<
                          Design,
                          $DesignsTable,
                          Project,
                          $ProjectsTable
                        >(
                          currentTable: table,
                          referencedTable: $$DesignsTableReferences
                              ._projectsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DesignsTableReferences(
                                db,
                                table,
                                p0,
                              ).projectsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'design_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$DesignsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DesignsTable,
      Design,
      $$DesignsTableFilterComposer,
      $$DesignsTableOrderingComposer,
      $$DesignsTableAnnotationComposer,
      $$DesignsTableCreateCompanionBuilder,
      $$DesignsTableUpdateCompanionBuilder,
      (Design, $$DesignsTableReferences),
      Design,
      PrefetchHooks Function({bool fiscalYearId, bool projectsRefs})
    >;
typedef $$ProjectsTableCreateCompanionBuilder = ProjectsCompanion Function({
  Value<int> id,
  required int designId,
  Value<String?> code,
  required String title,
  Value<String?> shortTitle,
  Value<String?> projectType,
  Value<String?> executionMethod,
});
typedef $$ProjectsTableUpdateCompanionBuilder = ProjectsCompanion Function({
  Value<int> id,
  Value<int> designId,
  Value<String?> code,
  Value<String> title,
  Value<String?> shortTitle,
  Value<String?> projectType,
  Value<String?> executionMethod,
});

final class $$ProjectsTableReferences
    extends BaseReferences<_$AppDatabase, $ProjectsTable, Project> {
  $$ProjectsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $DesignsTable _designIdTable(_$AppDatabase db) =>
      db.designs.createAlias('projects__design_id__designs__id');

  $$DesignsTableProcessedTableManager get designId {
    final $_column = $_itemColumn<int>('design_id')!;

    final manager = $$DesignsTableTableManager(
      $_db,
      $_db.designs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_designIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$AllocationsTable, List<Allocation>>
  _allocationsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.allocations,
    aliasName: 'projects__id__allocations__project_id',
  );

  $$AllocationsTableProcessedTableManager get allocationsRefs {
    final manager = $$AllocationsTableTableManager(
      $_db,
      $_db.allocations,
    ).filter((f) => f.projectId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_allocationsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DocumentItemsTable, List<DocumentItem>>
  _documentItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.documentItems,
    aliasName: 'projects__id__document_items__project_id',
  );

  $$DocumentItemsTableProcessedTableManager get documentItemsRefs {
    final manager = $$DocumentItemsTableTableManager(
      $_db,
      $_db.documentItems,
    ).filter((f) => f.projectId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_documentItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProjectsTableFilterComposer
    extends Composer<_$AppDatabase, $ProjectsTable> {
  $$ProjectsTableFilterComposer({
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

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shortTitle => $composableBuilder(
    column: $table.shortTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectType => $composableBuilder(
    column: $table.projectType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get executionMethod => $composableBuilder(
    column: $table.executionMethod,
    builder: (column) => ColumnFilters(column),
  );

  $$DesignsTableFilterComposer get designId {
    final $$DesignsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.designId,
      referencedTable: $db.designs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DesignsTableFilterComposer(
            $db: $db,
            $table: $db.designs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> allocationsRefs(
    Expression<bool> Function($$AllocationsTableFilterComposer f) f,
  ) {
    final $$AllocationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.allocations,
      getReferencedColumn: (t) => t.projectId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AllocationsTableFilterComposer(
            $db: $db,
            $table: $db.allocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> documentItemsRefs(
    Expression<bool> Function($$DocumentItemsTableFilterComposer f) f,
  ) {
    final $$DocumentItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documentItems,
      getReferencedColumn: (t) => t.projectId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentItemsTableFilterComposer(
            $db: $db,
            $table: $db.documentItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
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
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shortTitle => $composableBuilder(
    column: $table.shortTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectType => $composableBuilder(
    column: $table.projectType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get executionMethod => $composableBuilder(
    column: $table.executionMethod,
    builder: (column) => ColumnOrderings(column),
  );

  $$DesignsTableOrderingComposer get designId {
    final $$DesignsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.designId,
      referencedTable: $db.designs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DesignsTableOrderingComposer(
            $db: $db,
            $table: $db.designs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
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
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get shortTitle => $composableBuilder(
    column: $table.shortTitle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get projectType => $composableBuilder(
    column: $table.projectType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get executionMethod => $composableBuilder(
    column: $table.executionMethod,
    builder: (column) => column,
  );

  $$DesignsTableAnnotationComposer get designId {
    final $$DesignsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.designId,
      referencedTable: $db.designs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DesignsTableAnnotationComposer(
            $db: $db,
            $table: $db.designs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> allocationsRefs<T extends Object>(
    Expression<T> Function($$AllocationsTableAnnotationComposer a) f,
  ) {
    final $$AllocationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.allocations,
      getReferencedColumn: (t) => t.projectId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AllocationsTableAnnotationComposer(
            $db: $db,
            $table: $db.allocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> documentItemsRefs<T extends Object>(
    Expression<T> Function($$DocumentItemsTableAnnotationComposer a) f,
  ) {
    final $$DocumentItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documentItems,
      getReferencedColumn: (t) => t.projectId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.documentItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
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
          (Project, $$ProjectsTableReferences),
          Project,
          PrefetchHooks Function({
            bool designId,
            bool allocationsRefs,
            bool documentItemsRefs,
          })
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
                Value<int> id = const Value.absent(),
                Value<int> designId = const Value.absent(),
                Value<String?> code = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> shortTitle = const Value.absent(),
                Value<String?> projectType = const Value.absent(),
                Value<String?> executionMethod = const Value.absent(),
              }) => ProjectsCompanion(
                id: id,
                designId: designId,
                code: code,
                title: title,
                shortTitle: shortTitle,
                projectType: projectType,
                executionMethod: executionMethod,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int designId,
                Value<String?> code = const Value.absent(),
                required String title,
                Value<String?> shortTitle = const Value.absent(),
                Value<String?> projectType = const Value.absent(),
                Value<String?> executionMethod = const Value.absent(),
              }) => ProjectsCompanion.insert(
                id: id,
                designId: designId,
                code: code,
                title: title,
                shortTitle: shortTitle,
                projectType: projectType,
                executionMethod: executionMethod,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProjectsTable, Project>(table),
                  $$ProjectsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                designId = false,
                allocationsRefs = false,
                documentItemsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (allocationsRefs) db.allocations,
                    if (documentItemsRefs) db.documentItems,
                  ],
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
                        if (designId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.designId,
                            referencedTable: $$ProjectsTableReferences
                                ._designIdTable(db),
                            referencedColumn: $$ProjectsTableReferences
                                ._designIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (allocationsRefs)
                        await $_getPrefetchedDataByColumns<
                          Project,
                          $ProjectsTable,
                          Allocation,
                          $AllocationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProjectsTableReferences
                              ._allocationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProjectsTableReferences(
                                db,
                                table,
                                p0,
                              ).allocationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'project_id',
                          typedResults: items,
                        ),
                      if (documentItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          Project,
                          $ProjectsTable,
                          DocumentItem,
                          $DocumentItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProjectsTableReferences
                              ._documentItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProjectsTableReferences(
                                db,
                                table,
                                p0,
                              ).documentItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'project_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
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
      (Project, $$ProjectsTableReferences),
      Project,
      PrefetchHooks Function({
        bool designId,
        bool allocationsRefs,
        bool documentItemsRefs,
      })
    >;
typedef $$ResourcesTableCreateCompanionBuilder = ResourcesCompanion Function({
  Value<int> id,
  Value<String?> code,
  required String title,
  Value<String?> shortTitle,
});
typedef $$ResourcesTableUpdateCompanionBuilder = ResourcesCompanion Function({
  Value<int> id,
  Value<String?> code,
  Value<String> title,
  Value<String?> shortTitle,
});

final class $$ResourcesTableReferences
    extends BaseReferences<_$AppDatabase, $ResourcesTable, Resource> {
  $$ResourcesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$FaslsTable, List<Fasl>> _faslsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.fasls,
    aliasName: 'resources__id__fasls__resource_id',
  );

  $$FaslsTableProcessedTableManager get faslsRefs {
    final manager = $$FaslsTableTableManager(
      $_db,
      $_db.fasls,
    ).filter((f) => f.resourceId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_faslsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AllocationsTable, List<Allocation>>
  _allocationsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.allocations,
    aliasName: 'resources__id__allocations__resource_id',
  );

  $$AllocationsTableProcessedTableManager get allocationsRefs {
    final manager = $$AllocationsTableTableManager(
      $_db,
      $_db.allocations,
    ).filter((f) => f.resourceId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_allocationsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DocumentItemsTable, List<DocumentItem>>
  _documentItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.documentItems,
    aliasName: 'resources__id__document_items__resource_id',
  );

  $$DocumentItemsTableProcessedTableManager get documentItemsRefs {
    final manager = $$DocumentItemsTableTableManager(
      $_db,
      $_db.documentItems,
    ).filter((f) => f.resourceId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_documentItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ResourcesTableFilterComposer
    extends Composer<_$AppDatabase, $ResourcesTable> {
  $$ResourcesTableFilterComposer({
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

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shortTitle => $composableBuilder(
    column: $table.shortTitle,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> faslsRefs(
    Expression<bool> Function($$FaslsTableFilterComposer f) f,
  ) {
    final $$FaslsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fasls,
      getReferencedColumn: (t) => t.resourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FaslsTableFilterComposer(
            $db: $db,
            $table: $db.fasls,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> allocationsRefs(
    Expression<bool> Function($$AllocationsTableFilterComposer f) f,
  ) {
    final $$AllocationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.allocations,
      getReferencedColumn: (t) => t.resourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AllocationsTableFilterComposer(
            $db: $db,
            $table: $db.allocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> documentItemsRefs(
    Expression<bool> Function($$DocumentItemsTableFilterComposer f) f,
  ) {
    final $$DocumentItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documentItems,
      getReferencedColumn: (t) => t.resourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentItemsTableFilterComposer(
            $db: $db,
            $table: $db.documentItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ResourcesTableOrderingComposer
    extends Composer<_$AppDatabase, $ResourcesTable> {
  $$ResourcesTableOrderingComposer({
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

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shortTitle => $composableBuilder(
    column: $table.shortTitle,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ResourcesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ResourcesTable> {
  $$ResourcesTableAnnotationComposer({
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

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get shortTitle => $composableBuilder(
    column: $table.shortTitle,
    builder: (column) => column,
  );

  Expression<T> faslsRefs<T extends Object>(
    Expression<T> Function($$FaslsTableAnnotationComposer a) f,
  ) {
    final $$FaslsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fasls,
      getReferencedColumn: (t) => t.resourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FaslsTableAnnotationComposer(
            $db: $db,
            $table: $db.fasls,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> allocationsRefs<T extends Object>(
    Expression<T> Function($$AllocationsTableAnnotationComposer a) f,
  ) {
    final $$AllocationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.allocations,
      getReferencedColumn: (t) => t.resourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AllocationsTableAnnotationComposer(
            $db: $db,
            $table: $db.allocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> documentItemsRefs<T extends Object>(
    Expression<T> Function($$DocumentItemsTableAnnotationComposer a) f,
  ) {
    final $$DocumentItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documentItems,
      getReferencedColumn: (t) => t.resourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.documentItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ResourcesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ResourcesTable,
          Resource,
          $$ResourcesTableFilterComposer,
          $$ResourcesTableOrderingComposer,
          $$ResourcesTableAnnotationComposer,
          $$ResourcesTableCreateCompanionBuilder,
          $$ResourcesTableUpdateCompanionBuilder,
          (Resource, $$ResourcesTableReferences),
          Resource,
          PrefetchHooks Function({
            bool faslsRefs,
            bool allocationsRefs,
            bool documentItemsRefs,
          })
        > {
  $$ResourcesTableTableManager(_$AppDatabase db, $ResourcesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ResourcesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ResourcesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ResourcesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> code = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> shortTitle = const Value.absent(),
              }) => ResourcesCompanion(
                id: id,
                code: code,
                title: title,
                shortTitle: shortTitle,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> code = const Value.absent(),
                required String title,
                Value<String?> shortTitle = const Value.absent(),
              }) => ResourcesCompanion.insert(
                id: id,
                code: code,
                title: title,
                shortTitle: shortTitle,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ResourcesTable, Resource>(table),
                  $$ResourcesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                faslsRefs = false,
                allocationsRefs = false,
                documentItemsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (faslsRefs) db.fasls,
                    if (allocationsRefs) db.allocations,
                    if (documentItemsRefs) db.documentItems,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (faslsRefs)
                        await $_getPrefetchedDataByColumns<
                          Resource,
                          $ResourcesTable,
                          Fasl,
                          $FaslsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ResourcesTableReferences
                              ._faslsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ResourcesTableReferences(
                                db,
                                table,
                                p0,
                              ).faslsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'resource_id',
                          typedResults: items,
                        ),
                      if (allocationsRefs)
                        await $_getPrefetchedDataByColumns<
                          Resource,
                          $ResourcesTable,
                          Allocation,
                          $AllocationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ResourcesTableReferences
                              ._allocationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ResourcesTableReferences(
                                db,
                                table,
                                p0,
                              ).allocationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'resource_id',
                          typedResults: items,
                        ),
                      if (documentItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          Resource,
                          $ResourcesTable,
                          DocumentItem,
                          $DocumentItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ResourcesTableReferences
                              ._documentItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ResourcesTableReferences(
                                db,
                                table,
                                p0,
                              ).documentItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'resource_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ResourcesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ResourcesTable,
      Resource,
      $$ResourcesTableFilterComposer,
      $$ResourcesTableOrderingComposer,
      $$ResourcesTableAnnotationComposer,
      $$ResourcesTableCreateCompanionBuilder,
      $$ResourcesTableUpdateCompanionBuilder,
      (Resource, $$ResourcesTableReferences),
      Resource,
      PrefetchHooks Function({
        bool faslsRefs,
        bool allocationsRefs,
        bool documentItemsRefs,
      })
    >;
typedef $$FaslsTableCreateCompanionBuilder = FaslsCompanion Function({
  Value<int> id,
  Value<int?> resourceId,
  Value<String?> code,
  required String title,
  Value<String?> shortTitle,
});
typedef $$FaslsTableUpdateCompanionBuilder = FaslsCompanion Function({
  Value<int> id,
  Value<int?> resourceId,
  Value<String?> code,
  Value<String> title,
  Value<String?> shortTitle,
});

final class $$FaslsTableReferences
    extends BaseReferences<_$AppDatabase, $FaslsTable, Fasl> {
  $$FaslsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ResourcesTable _resourceIdTable(_$AppDatabase db) =>
      db.resources.createAlias('fasls__resource_id__resources__id');

  $$ResourcesTableProcessedTableManager? get resourceId {
    final $_column = $_itemColumn<int>('resource_id');
    if ($_column == null) return null;
    final manager = $$ResourcesTableTableManager(
      $_db,
      $_db.resources,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_resourceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$AllocationsTable, List<Allocation>>
  _allocationsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.allocations,
    aliasName: 'fasls__id__allocations__fasl_id',
  );

  $$AllocationsTableProcessedTableManager get allocationsRefs {
    final manager = $$AllocationsTableTableManager(
      $_db,
      $_db.allocations,
    ).filter((f) => f.faslId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_allocationsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DocumentItemsTable, List<DocumentItem>>
  _documentItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.documentItems,
    aliasName: 'fasls__id__document_items__fasl_id',
  );

  $$DocumentItemsTableProcessedTableManager get documentItemsRefs {
    final manager = $$DocumentItemsTableTableManager(
      $_db,
      $_db.documentItems,
    ).filter((f) => f.faslId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_documentItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$FaslsTableFilterComposer extends Composer<_$AppDatabase, $FaslsTable> {
  $$FaslsTableFilterComposer({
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

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shortTitle => $composableBuilder(
    column: $table.shortTitle,
    builder: (column) => ColumnFilters(column),
  );

  $$ResourcesTableFilterComposer get resourceId {
    final $$ResourcesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.resourceId,
      referencedTable: $db.resources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ResourcesTableFilterComposer(
            $db: $db,
            $table: $db.resources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> allocationsRefs(
    Expression<bool> Function($$AllocationsTableFilterComposer f) f,
  ) {
    final $$AllocationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.allocations,
      getReferencedColumn: (t) => t.faslId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AllocationsTableFilterComposer(
            $db: $db,
            $table: $db.allocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> documentItemsRefs(
    Expression<bool> Function($$DocumentItemsTableFilterComposer f) f,
  ) {
    final $$DocumentItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documentItems,
      getReferencedColumn: (t) => t.faslId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentItemsTableFilterComposer(
            $db: $db,
            $table: $db.documentItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FaslsTableOrderingComposer
    extends Composer<_$AppDatabase, $FaslsTable> {
  $$FaslsTableOrderingComposer({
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

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shortTitle => $composableBuilder(
    column: $table.shortTitle,
    builder: (column) => ColumnOrderings(column),
  );

  $$ResourcesTableOrderingComposer get resourceId {
    final $$ResourcesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.resourceId,
      referencedTable: $db.resources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ResourcesTableOrderingComposer(
            $db: $db,
            $table: $db.resources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FaslsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FaslsTable> {
  $$FaslsTableAnnotationComposer({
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

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get shortTitle => $composableBuilder(
    column: $table.shortTitle,
    builder: (column) => column,
  );

  $$ResourcesTableAnnotationComposer get resourceId {
    final $$ResourcesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.resourceId,
      referencedTable: $db.resources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ResourcesTableAnnotationComposer(
            $db: $db,
            $table: $db.resources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> allocationsRefs<T extends Object>(
    Expression<T> Function($$AllocationsTableAnnotationComposer a) f,
  ) {
    final $$AllocationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.allocations,
      getReferencedColumn: (t) => t.faslId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AllocationsTableAnnotationComposer(
            $db: $db,
            $table: $db.allocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> documentItemsRefs<T extends Object>(
    Expression<T> Function($$DocumentItemsTableAnnotationComposer a) f,
  ) {
    final $$DocumentItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documentItems,
      getReferencedColumn: (t) => t.faslId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.documentItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FaslsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FaslsTable,
          Fasl,
          $$FaslsTableFilterComposer,
          $$FaslsTableOrderingComposer,
          $$FaslsTableAnnotationComposer,
          $$FaslsTableCreateCompanionBuilder,
          $$FaslsTableUpdateCompanionBuilder,
          (Fasl, $$FaslsTableReferences),
          Fasl,
          PrefetchHooks Function({
            bool resourceId,
            bool allocationsRefs,
            bool documentItemsRefs,
          })
        > {
  $$FaslsTableTableManager(_$AppDatabase db, $FaslsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FaslsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FaslsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FaslsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> resourceId = const Value.absent(),
                Value<String?> code = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> shortTitle = const Value.absent(),
              }) => FaslsCompanion(
                id: id,
                resourceId: resourceId,
                code: code,
                title: title,
                shortTitle: shortTitle,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> resourceId = const Value.absent(),
                Value<String?> code = const Value.absent(),
                required String title,
                Value<String?> shortTitle = const Value.absent(),
              }) => FaslsCompanion.insert(
                id: id,
                resourceId: resourceId,
                code: code,
                title: title,
                shortTitle: shortTitle,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FaslsTable, Fasl>(table),
                  $$FaslsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                resourceId = false,
                allocationsRefs = false,
                documentItemsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (allocationsRefs) db.allocations,
                    if (documentItemsRefs) db.documentItems,
                  ],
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
                        if (resourceId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.resourceId,
                            referencedTable: $$FaslsTableReferences
                                ._resourceIdTable(db),
                            referencedColumn: $$FaslsTableReferences
                                ._resourceIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (allocationsRefs)
                        await $_getPrefetchedDataByColumns<
                          Fasl,
                          $FaslsTable,
                          Allocation,
                          $AllocationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$FaslsTableReferences
                              ._allocationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FaslsTableReferences(
                                db,
                                table,
                                p0,
                              ).allocationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'fasl_id',
                          typedResults: items,
                        ),
                      if (documentItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          Fasl,
                          $FaslsTable,
                          DocumentItem,
                          $DocumentItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$FaslsTableReferences
                              ._documentItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FaslsTableReferences(
                                db,
                                table,
                                p0,
                              ).documentItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'fasl_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$FaslsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FaslsTable,
      Fasl,
      $$FaslsTableFilterComposer,
      $$FaslsTableOrderingComposer,
      $$FaslsTableAnnotationComposer,
      $$FaslsTableCreateCompanionBuilder,
      $$FaslsTableUpdateCompanionBuilder,
      (Fasl, $$FaslsTableReferences),
      Fasl,
      PrefetchHooks Function({
        bool resourceId,
        bool allocationsRefs,
        bool documentItemsRefs,
      })
    >;
typedef $$PaymentTypesTableCreateCompanionBuilder =
    PaymentTypesCompanion Function({Value<int> id, required String title});
typedef $$PaymentTypesTableUpdateCompanionBuilder =
    PaymentTypesCompanion Function({Value<int> id, Value<String> title});

final class $$PaymentTypesTableReferences
    extends BaseReferences<_$AppDatabase, $PaymentTypesTable, PaymentType> {
  $$PaymentTypesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$AllocationsTable, List<Allocation>>
  _allocationsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.allocations,
    aliasName: 'payment_types__id__allocations__payment_type_id',
  );

  $$AllocationsTableProcessedTableManager get allocationsRefs {
    final manager = $$AllocationsTableTableManager(
      $_db,
      $_db.allocations,
    ).filter((f) => f.paymentTypeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_allocationsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DocumentItemsTable, List<DocumentItem>>
  _documentItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.documentItems,
    aliasName: 'payment_types__id__document_items__payment_type_id',
  );

  $$DocumentItemsTableProcessedTableManager get documentItemsRefs {
    final manager = $$DocumentItemsTableTableManager(
      $_db,
      $_db.documentItems,
    ).filter((f) => f.paymentTypeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_documentItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PaymentTypesTableFilterComposer
    extends Composer<_$AppDatabase, $PaymentTypesTable> {
  $$PaymentTypesTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> allocationsRefs(
    Expression<bool> Function($$AllocationsTableFilterComposer f) f,
  ) {
    final $$AllocationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.allocations,
      getReferencedColumn: (t) => t.paymentTypeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AllocationsTableFilterComposer(
            $db: $db,
            $table: $db.allocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> documentItemsRefs(
    Expression<bool> Function($$DocumentItemsTableFilterComposer f) f,
  ) {
    final $$DocumentItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documentItems,
      getReferencedColumn: (t) => t.paymentTypeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentItemsTableFilterComposer(
            $db: $db,
            $table: $db.documentItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PaymentTypesTableOrderingComposer
    extends Composer<_$AppDatabase, $PaymentTypesTable> {
  $$PaymentTypesTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PaymentTypesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PaymentTypesTable> {
  $$PaymentTypesTableAnnotationComposer({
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

  Expression<T> allocationsRefs<T extends Object>(
    Expression<T> Function($$AllocationsTableAnnotationComposer a) f,
  ) {
    final $$AllocationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.allocations,
      getReferencedColumn: (t) => t.paymentTypeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AllocationsTableAnnotationComposer(
            $db: $db,
            $table: $db.allocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> documentItemsRefs<T extends Object>(
    Expression<T> Function($$DocumentItemsTableAnnotationComposer a) f,
  ) {
    final $$DocumentItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documentItems,
      getReferencedColumn: (t) => t.paymentTypeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.documentItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PaymentTypesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PaymentTypesTable,
          PaymentType,
          $$PaymentTypesTableFilterComposer,
          $$PaymentTypesTableOrderingComposer,
          $$PaymentTypesTableAnnotationComposer,
          $$PaymentTypesTableCreateCompanionBuilder,
          $$PaymentTypesTableUpdateCompanionBuilder,
          (PaymentType, $$PaymentTypesTableReferences),
          PaymentType,
          PrefetchHooks Function({bool allocationsRefs, bool documentItemsRefs})
        > {
  $$PaymentTypesTableTableManager(_$AppDatabase db, $PaymentTypesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PaymentTypesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PaymentTypesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PaymentTypesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> title = const Value.absent(),
          }) => PaymentTypesCompanion(id: id, title: title),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String title,
          }) => PaymentTypesCompanion.insert(id: id, title: title),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PaymentTypesTable, PaymentType>(table),
                  $$PaymentTypesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({allocationsRefs = false, documentItemsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (allocationsRefs) db.allocations,
                    if (documentItemsRefs) db.documentItems,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (allocationsRefs)
                        await $_getPrefetchedDataByColumns<
                          PaymentType,
                          $PaymentTypesTable,
                          Allocation,
                          $AllocationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PaymentTypesTableReferences
                              ._allocationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PaymentTypesTableReferences(
                                db,
                                table,
                                p0,
                              ).allocationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'payment_type_id',
                          typedResults: items,
                        ),
                      if (documentItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          PaymentType,
                          $PaymentTypesTable,
                          DocumentItem,
                          $DocumentItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PaymentTypesTableReferences
                              ._documentItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PaymentTypesTableReferences(
                                db,
                                table,
                                p0,
                              ).documentItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'payment_type_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PaymentTypesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PaymentTypesTable,
      PaymentType,
      $$PaymentTypesTableFilterComposer,
      $$PaymentTypesTableOrderingComposer,
      $$PaymentTypesTableAnnotationComposer,
      $$PaymentTypesTableCreateCompanionBuilder,
      $$PaymentTypesTableUpdateCompanionBuilder,
      (PaymentType, $$PaymentTypesTableReferences),
      PaymentType,
      PrefetchHooks Function({bool allocationsRefs, bool documentItemsRefs})
    >;
typedef $$AllocationsTableCreateCompanionBuilder =
    AllocationsCompanion Function({
      Value<int> id,
      required int projectId,
      required int resourceId,
      required int faslId,
      required int paymentTypeId,
      required String allocationDate,
      Value<String?> letterNumber,
      required double amount,
      Value<int> isAmendment,
      Value<String?> description,
    });
typedef $$AllocationsTableUpdateCompanionBuilder =
    AllocationsCompanion Function({
      Value<int> id,
      Value<int> projectId,
      Value<int> resourceId,
      Value<int> faslId,
      Value<int> paymentTypeId,
      Value<String> allocationDate,
      Value<String?> letterNumber,
      Value<double> amount,
      Value<int> isAmendment,
      Value<String?> description,
    });

final class $$AllocationsTableReferences
    extends BaseReferences<_$AppDatabase, $AllocationsTable, Allocation> {
  $$AllocationsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProjectsTable _projectIdTable(_$AppDatabase db) =>
      db.projects.createAlias('allocations__project_id__projects__id');

  $$ProjectsTableProcessedTableManager get projectId {
    final $_column = $_itemColumn<int>('project_id')!;

    final manager = $$ProjectsTableTableManager(
      $_db,
      $_db.projects,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_projectIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ResourcesTable _resourceIdTable(_$AppDatabase db) =>
      db.resources.createAlias('allocations__resource_id__resources__id');

  $$ResourcesTableProcessedTableManager get resourceId {
    final $_column = $_itemColumn<int>('resource_id')!;

    final manager = $$ResourcesTableTableManager(
      $_db,
      $_db.resources,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_resourceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $FaslsTable _faslIdTable(_$AppDatabase db) =>
      db.fasls.createAlias('allocations__fasl_id__fasls__id');

  $$FaslsTableProcessedTableManager get faslId {
    final $_column = $_itemColumn<int>('fasl_id')!;

    final manager = $$FaslsTableTableManager(
      $_db,
      $_db.fasls,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_faslIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PaymentTypesTable _paymentTypeIdTable(_$AppDatabase db) => db
      .paymentTypes
      .createAlias('allocations__payment_type_id__payment_types__id');

  $$PaymentTypesTableProcessedTableManager get paymentTypeId {
    final $_column = $_itemColumn<int>('payment_type_id')!;

    final manager = $$PaymentTypesTableTableManager(
      $_db,
      $_db.paymentTypes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_paymentTypeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AllocationsTableFilterComposer
    extends Composer<_$AppDatabase, $AllocationsTable> {
  $$AllocationsTableFilterComposer({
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

  ColumnFilters<String> get allocationDate => $composableBuilder(
    column: $table.allocationDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get letterNumber => $composableBuilder(
    column: $table.letterNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isAmendment => $composableBuilder(
    column: $table.isAmendment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  $$ProjectsTableFilterComposer get projectId {
    final $$ProjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableFilterComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ResourcesTableFilterComposer get resourceId {
    final $$ResourcesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.resourceId,
      referencedTable: $db.resources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ResourcesTableFilterComposer(
            $db: $db,
            $table: $db.resources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FaslsTableFilterComposer get faslId {
    final $$FaslsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.faslId,
      referencedTable: $db.fasls,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FaslsTableFilterComposer(
            $db: $db,
            $table: $db.fasls,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PaymentTypesTableFilterComposer get paymentTypeId {
    final $$PaymentTypesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.paymentTypeId,
      referencedTable: $db.paymentTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentTypesTableFilterComposer(
            $db: $db,
            $table: $db.paymentTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AllocationsTableOrderingComposer
    extends Composer<_$AppDatabase, $AllocationsTable> {
  $$AllocationsTableOrderingComposer({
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

  ColumnOrderings<String> get allocationDate => $composableBuilder(
    column: $table.allocationDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get letterNumber => $composableBuilder(
    column: $table.letterNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isAmendment => $composableBuilder(
    column: $table.isAmendment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProjectsTableOrderingComposer get projectId {
    final $$ProjectsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableOrderingComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ResourcesTableOrderingComposer get resourceId {
    final $$ResourcesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.resourceId,
      referencedTable: $db.resources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ResourcesTableOrderingComposer(
            $db: $db,
            $table: $db.resources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FaslsTableOrderingComposer get faslId {
    final $$FaslsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.faslId,
      referencedTable: $db.fasls,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FaslsTableOrderingComposer(
            $db: $db,
            $table: $db.fasls,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PaymentTypesTableOrderingComposer get paymentTypeId {
    final $$PaymentTypesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.paymentTypeId,
      referencedTable: $db.paymentTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentTypesTableOrderingComposer(
            $db: $db,
            $table: $db.paymentTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AllocationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AllocationsTable> {
  $$AllocationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get allocationDate => $composableBuilder(
    column: $table.allocationDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get letterNumber => $composableBuilder(
    column: $table.letterNumber,
    builder: (column) => column,
  );

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<int> get isAmendment => $composableBuilder(
    column: $table.isAmendment,
    builder: (column) => column,
  );

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  $$ProjectsTableAnnotationComposer get projectId {
    final $$ProjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ResourcesTableAnnotationComposer get resourceId {
    final $$ResourcesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.resourceId,
      referencedTable: $db.resources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ResourcesTableAnnotationComposer(
            $db: $db,
            $table: $db.resources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FaslsTableAnnotationComposer get faslId {
    final $$FaslsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.faslId,
      referencedTable: $db.fasls,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FaslsTableAnnotationComposer(
            $db: $db,
            $table: $db.fasls,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PaymentTypesTableAnnotationComposer get paymentTypeId {
    final $$PaymentTypesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.paymentTypeId,
      referencedTable: $db.paymentTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentTypesTableAnnotationComposer(
            $db: $db,
            $table: $db.paymentTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AllocationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AllocationsTable,
          Allocation,
          $$AllocationsTableFilterComposer,
          $$AllocationsTableOrderingComposer,
          $$AllocationsTableAnnotationComposer,
          $$AllocationsTableCreateCompanionBuilder,
          $$AllocationsTableUpdateCompanionBuilder,
          (Allocation, $$AllocationsTableReferences),
          Allocation,
          PrefetchHooks Function({
            bool projectId,
            bool resourceId,
            bool faslId,
            bool paymentTypeId,
          })
        > {
  $$AllocationsTableTableManager(_$AppDatabase db, $AllocationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AllocationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AllocationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AllocationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> projectId = const Value.absent(),
                Value<int> resourceId = const Value.absent(),
                Value<int> faslId = const Value.absent(),
                Value<int> paymentTypeId = const Value.absent(),
                Value<String> allocationDate = const Value.absent(),
                Value<String?> letterNumber = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<int> isAmendment = const Value.absent(),
                Value<String?> description = const Value.absent(),
              }) => AllocationsCompanion(
                id: id,
                projectId: projectId,
                resourceId: resourceId,
                faslId: faslId,
                paymentTypeId: paymentTypeId,
                allocationDate: allocationDate,
                letterNumber: letterNumber,
                amount: amount,
                isAmendment: isAmendment,
                description: description,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int projectId,
                required int resourceId,
                required int faslId,
                required int paymentTypeId,
                required String allocationDate,
                Value<String?> letterNumber = const Value.absent(),
                required double amount,
                Value<int> isAmendment = const Value.absent(),
                Value<String?> description = const Value.absent(),
              }) => AllocationsCompanion.insert(
                id: id,
                projectId: projectId,
                resourceId: resourceId,
                faslId: faslId,
                paymentTypeId: paymentTypeId,
                allocationDate: allocationDate,
                letterNumber: letterNumber,
                amount: amount,
                isAmendment: isAmendment,
                description: description,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AllocationsTable, Allocation>(table),
                  $$AllocationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                projectId = false,
                resourceId = false,
                faslId = false,
                paymentTypeId = false,
              }) {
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
                        if (projectId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.projectId,
                            referencedTable: $$AllocationsTableReferences
                                ._projectIdTable(db),
                            referencedColumn: $$AllocationsTableReferences
                                ._projectIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (resourceId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.resourceId,
                            referencedTable: $$AllocationsTableReferences
                                ._resourceIdTable(db),
                            referencedColumn: $$AllocationsTableReferences
                                ._resourceIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (faslId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.faslId,
                            referencedTable: $$AllocationsTableReferences
                                ._faslIdTable(db),
                            referencedColumn: $$AllocationsTableReferences
                                ._faslIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (paymentTypeId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.paymentTypeId,
                            referencedTable: $$AllocationsTableReferences
                                ._paymentTypeIdTable(db),
                            referencedColumn: $$AllocationsTableReferences
                                ._paymentTypeIdTable(db)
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

typedef $$AllocationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AllocationsTable,
      Allocation,
      $$AllocationsTableFilterComposer,
      $$AllocationsTableOrderingComposer,
      $$AllocationsTableAnnotationComposer,
      $$AllocationsTableCreateCompanionBuilder,
      $$AllocationsTableUpdateCompanionBuilder,
      (Allocation, $$AllocationsTableReferences),
      Allocation,
      PrefetchHooks Function({
        bool projectId,
        bool resourceId,
        bool faslId,
        bool paymentTypeId,
      })
    >;
typedef $$PersonsTableCreateCompanionBuilder = PersonsCompanion Function({
  Value<int> id,
  required String fullName,
  Value<String?> nationalId,
  Value<String?> personType,
  Value<String?> comments,
});
typedef $$PersonsTableUpdateCompanionBuilder = PersonsCompanion Function({
  Value<int> id,
  Value<String> fullName,
  Value<String?> nationalId,
  Value<String?> personType,
  Value<String?> comments,
});

final class $$PersonsTableReferences
    extends BaseReferences<_$AppDatabase, $PersonsTable, Person> {
  $$PersonsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$AccountsTable, List<Account>> _accountsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.accounts,
    aliasName: 'persons__id__accounts__person_id',
  );

  $$AccountsTableProcessedTableManager get accountsRefs {
    final manager = $$AccountsTableTableManager(
      $_db,
      $_db.accounts,
    ).filter((f) => f.personId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_accountsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$WorkItemsTable, List<WorkItem>>
  _workItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.workItems,
    aliasName: 'persons__id__work_items__person_id',
  );

  $$WorkItemsTableProcessedTableManager get workItemsRefs {
    final manager = $$WorkItemsTableTableManager(
      $_db,
      $_db.workItems,
    ).filter((f) => f.personId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_workItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DocumentsTable, List<Document>>
  _documentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.documents,
    aliasName: 'persons__id__documents__person_id',
  );

  $$DocumentsTableProcessedTableManager get documentsRefs {
    final manager = $$DocumentsTableTableManager(
      $_db,
      $_db.documents,
    ).filter((f) => f.personId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_documentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PersonsTableFilterComposer
    extends Composer<_$AppDatabase, $PersonsTable> {
  $$PersonsTableFilterComposer({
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

  ColumnFilters<String> get fullName => $composableBuilder(
    column: $table.fullName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nationalId => $composableBuilder(
    column: $table.nationalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get personType => $composableBuilder(
    column: $table.personType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get comments => $composableBuilder(
    column: $table.comments,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> accountsRefs(
    Expression<bool> Function($$AccountsTableFilterComposer f) f,
  ) {
    final $$AccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.personId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> workItemsRefs(
    Expression<bool> Function($$WorkItemsTableFilterComposer f) f,
  ) {
    final $$WorkItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workItems,
      getReferencedColumn: (t) => t.personId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkItemsTableFilterComposer(
            $db: $db,
            $table: $db.workItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> documentsRefs(
    Expression<bool> Function($$DocumentsTableFilterComposer f) f,
  ) {
    final $$DocumentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documents,
      getReferencedColumn: (t) => t.personId,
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
    return f(composer);
  }
}

class $$PersonsTableOrderingComposer
    extends Composer<_$AppDatabase, $PersonsTable> {
  $$PersonsTableOrderingComposer({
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

  ColumnOrderings<String> get fullName => $composableBuilder(
    column: $table.fullName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nationalId => $composableBuilder(
    column: $table.nationalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get personType => $composableBuilder(
    column: $table.personType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get comments => $composableBuilder(
    column: $table.comments,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PersonsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PersonsTable> {
  $$PersonsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fullName =>
      $composableBuilder(column: $table.fullName, builder: (column) => column);

  GeneratedColumn<String> get nationalId => $composableBuilder(
    column: $table.nationalId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get personType => $composableBuilder(
    column: $table.personType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get comments =>
      $composableBuilder(column: $table.comments, builder: (column) => column);

  Expression<T> accountsRefs<T extends Object>(
    Expression<T> Function($$AccountsTableAnnotationComposer a) f,
  ) {
    final $$AccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.personId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> workItemsRefs<T extends Object>(
    Expression<T> Function($$WorkItemsTableAnnotationComposer a) f,
  ) {
    final $$WorkItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workItems,
      getReferencedColumn: (t) => t.personId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.workItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> documentsRefs<T extends Object>(
    Expression<T> Function($$DocumentsTableAnnotationComposer a) f,
  ) {
    final $$DocumentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documents,
      getReferencedColumn: (t) => t.personId,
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
    return f(composer);
  }
}

class $$PersonsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PersonsTable,
          Person,
          $$PersonsTableFilterComposer,
          $$PersonsTableOrderingComposer,
          $$PersonsTableAnnotationComposer,
          $$PersonsTableCreateCompanionBuilder,
          $$PersonsTableUpdateCompanionBuilder,
          (Person, $$PersonsTableReferences),
          Person,
          PrefetchHooks Function({
            bool accountsRefs,
            bool workItemsRefs,
            bool documentsRefs,
          })
        > {
  $$PersonsTableTableManager(_$AppDatabase db, $PersonsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PersonsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PersonsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PersonsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> fullName = const Value.absent(),
                Value<String?> nationalId = const Value.absent(),
                Value<String?> personType = const Value.absent(),
                Value<String?> comments = const Value.absent(),
              }) => PersonsCompanion(
                id: id,
                fullName: fullName,
                nationalId: nationalId,
                personType: personType,
                comments: comments,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String fullName,
                Value<String?> nationalId = const Value.absent(),
                Value<String?> personType = const Value.absent(),
                Value<String?> comments = const Value.absent(),
              }) => PersonsCompanion.insert(
                id: id,
                fullName: fullName,
                nationalId: nationalId,
                personType: personType,
                comments: comments,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PersonsTable, Person>(table),
                  $$PersonsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                accountsRefs = false,
                workItemsRefs = false,
                documentsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (accountsRefs) db.accounts,
                    if (workItemsRefs) db.workItems,
                    if (documentsRefs) db.documents,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (accountsRefs)
                        await $_getPrefetchedDataByColumns<
                          Person,
                          $PersonsTable,
                          Account,
                          $AccountsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PersonsTableReferences
                              ._accountsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PersonsTableReferences(
                                db,
                                table,
                                p0,
                              ).accountsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'person_id',
                          typedResults: items,
                        ),
                      if (workItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          Person,
                          $PersonsTable,
                          WorkItem,
                          $WorkItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PersonsTableReferences
                              ._workItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PersonsTableReferences(
                                db,
                                table,
                                p0,
                              ).workItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'person_id',
                          typedResults: items,
                        ),
                      if (documentsRefs)
                        await $_getPrefetchedDataByColumns<
                          Person,
                          $PersonsTable,
                          Document,
                          $DocumentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PersonsTableReferences
                              ._documentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PersonsTableReferences(
                                db,
                                table,
                                p0,
                              ).documentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'person_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PersonsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PersonsTable,
      Person,
      $$PersonsTableFilterComposer,
      $$PersonsTableOrderingComposer,
      $$PersonsTableAnnotationComposer,
      $$PersonsTableCreateCompanionBuilder,
      $$PersonsTableUpdateCompanionBuilder,
      (Person, $$PersonsTableReferences),
      Person,
      PrefetchHooks Function({
        bool accountsRefs,
        bool workItemsRefs,
        bool documentsRefs,
      })
    >;
typedef $$AccountsTableCreateCompanionBuilder = AccountsCompanion Function({
  Value<int> id,
  required int personId,
  required String bankName,
  Value<String?> accountNumber,
  required String shebaNumber,
  Value<String?> comments,
});
typedef $$AccountsTableUpdateCompanionBuilder = AccountsCompanion Function({
  Value<int> id,
  Value<int> personId,
  Value<String> bankName,
  Value<String?> accountNumber,
  Value<String> shebaNumber,
  Value<String?> comments,
});

final class $$AccountsTableReferences
    extends BaseReferences<_$AppDatabase, $AccountsTable, Account> {
  $$AccountsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PersonsTable _personIdTable(_$AppDatabase db) =>
      db.persons.createAlias('accounts__person_id__persons__id');

  $$PersonsTableProcessedTableManager get personId {
    final $_column = $_itemColumn<int>('person_id')!;

    final manager = $$PersonsTableTableManager(
      $_db,
      $_db.persons,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_personIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$DocumentsTable, List<Document>>
  _documentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.documents,
    aliasName: 'accounts__id__documents__account_id',
  );

  $$DocumentsTableProcessedTableManager get documentsRefs {
    final manager = $$DocumentsTableTableManager(
      $_db,
      $_db.documents,
    ).filter((f) => f.accountId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_documentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AccountsTableFilterComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableFilterComposer({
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

  ColumnFilters<String> get bankName => $composableBuilder(
    column: $table.bankName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountNumber => $composableBuilder(
    column: $table.accountNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shebaNumber => $composableBuilder(
    column: $table.shebaNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get comments => $composableBuilder(
    column: $table.comments,
    builder: (column) => ColumnFilters(column),
  );

  $$PersonsTableFilterComposer get personId {
    final $$PersonsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.persons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PersonsTableFilterComposer(
            $db: $db,
            $table: $db.persons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> documentsRefs(
    Expression<bool> Function($$DocumentsTableFilterComposer f) f,
  ) {
    final $$DocumentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documents,
      getReferencedColumn: (t) => t.accountId,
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
    return f(composer);
  }
}

class $$AccountsTableOrderingComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableOrderingComposer({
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

  ColumnOrderings<String> get bankName => $composableBuilder(
    column: $table.bankName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountNumber => $composableBuilder(
    column: $table.accountNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shebaNumber => $composableBuilder(
    column: $table.shebaNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get comments => $composableBuilder(
    column: $table.comments,
    builder: (column) => ColumnOrderings(column),
  );

  $$PersonsTableOrderingComposer get personId {
    final $$PersonsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.persons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PersonsTableOrderingComposer(
            $db: $db,
            $table: $db.persons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AccountsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get bankName =>
      $composableBuilder(column: $table.bankName, builder: (column) => column);

  GeneratedColumn<String> get accountNumber => $composableBuilder(
    column: $table.accountNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get shebaNumber => $composableBuilder(
    column: $table.shebaNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get comments =>
      $composableBuilder(column: $table.comments, builder: (column) => column);

  $$PersonsTableAnnotationComposer get personId {
    final $$PersonsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.persons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PersonsTableAnnotationComposer(
            $db: $db,
            $table: $db.persons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> documentsRefs<T extends Object>(
    Expression<T> Function($$DocumentsTableAnnotationComposer a) f,
  ) {
    final $$DocumentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documents,
      getReferencedColumn: (t) => t.accountId,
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
    return f(composer);
  }
}

class $$AccountsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AccountsTable,
          Account,
          $$AccountsTableFilterComposer,
          $$AccountsTableOrderingComposer,
          $$AccountsTableAnnotationComposer,
          $$AccountsTableCreateCompanionBuilder,
          $$AccountsTableUpdateCompanionBuilder,
          (Account, $$AccountsTableReferences),
          Account,
          PrefetchHooks Function({bool personId, bool documentsRefs})
        > {
  $$AccountsTableTableManager(_$AppDatabase db, $AccountsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AccountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> personId = const Value.absent(),
                Value<String> bankName = const Value.absent(),
                Value<String?> accountNumber = const Value.absent(),
                Value<String> shebaNumber = const Value.absent(),
                Value<String?> comments = const Value.absent(),
              }) => AccountsCompanion(
                id: id,
                personId: personId,
                bankName: bankName,
                accountNumber: accountNumber,
                shebaNumber: shebaNumber,
                comments: comments,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int personId,
                required String bankName,
                Value<String?> accountNumber = const Value.absent(),
                required String shebaNumber,
                Value<String?> comments = const Value.absent(),
              }) => AccountsCompanion.insert(
                id: id,
                personId: personId,
                bankName: bankName,
                accountNumber: accountNumber,
                shebaNumber: shebaNumber,
                comments: comments,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AccountsTable, Account>(table),
                  $$AccountsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({personId = false, documentsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (documentsRefs) db.documents],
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
                    if (personId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.personId,
                        referencedTable: $$AccountsTableReferences
                            ._personIdTable(db),
                        referencedColumn: $$AccountsTableReferences
                            ._personIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (documentsRefs)
                    await $_getPrefetchedDataByColumns<
                      Account,
                      $AccountsTable,
                      Document,
                      $DocumentsTable
                    >(
                      currentTable: table,
                      referencedTable: $$AccountsTableReferences
                          ._documentsRefsTable(db),
                      managerFromTypedResult: (p0) => $$AccountsTableReferences(
                        db,
                        table,
                        p0,
                      ).documentsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'account_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$AccountsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AccountsTable,
      Account,
      $$AccountsTableFilterComposer,
      $$AccountsTableOrderingComposer,
      $$AccountsTableAnnotationComposer,
      $$AccountsTableCreateCompanionBuilder,
      $$AccountsTableUpdateCompanionBuilder,
      (Account, $$AccountsTableReferences),
      Account,
      PrefetchHooks Function({bool personId, bool documentsRefs})
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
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
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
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
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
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

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSetting,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSetting,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
          ),
          AppSetting,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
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
          }) => AppSettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, AppSetting>(table),
                  BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSetting,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSetting,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
      ),
      AppSetting,
      PrefetchHooks Function()
    >;
typedef $$SignersTableCreateCompanionBuilder = SignersCompanion Function({
  Value<int> id,
  required String fullName,
  Value<String?> unit,
  Value<String?> description,
});
typedef $$SignersTableUpdateCompanionBuilder = SignersCompanion Function({
  Value<int> id,
  Value<String> fullName,
  Value<String?> unit,
  Value<String?> description,
});

final class $$SignersTableReferences
    extends BaseReferences<_$AppDatabase, $SignersTable, Signer> {
  $$SignersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SignatureRolesTable, List<SignatureRole>>
  _signatureRolesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.signatureRoles,
    aliasName: 'signers__id__signature_roles__last_signer_id',
  );

  $$SignatureRolesTableProcessedTableManager get signatureRolesRefs {
    final manager = $$SignatureRolesTableTableManager(
      $_db,
      $_db.signatureRoles,
    ).filter((f) => f.lastSignerId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_signatureRolesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RoleSignersTable, List<RoleSigner>>
  _roleSignersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.roleSigners,
    aliasName: 'signers__id__role_signers__signer_id',
  );

  $$RoleSignersTableProcessedTableManager get roleSignersRefs {
    final manager = $$RoleSignersTableTableManager(
      $_db,
      $_db.roleSigners,
    ).filter((f) => f.signerId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_roleSignersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$WorkItemsTable, List<WorkItem>>
  _workItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.workItems,
    aliasName: 'signers__id__work_items__unit_signer_id',
  );

  $$WorkItemsTableProcessedTableManager get workItemsRefs {
    final manager = $$WorkItemsTableTableManager(
      $_db,
      $_db.workItems,
    ).filter((f) => f.unitSignerId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_workItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DocumentSignaturesTable, List<DocumentSignature>>
  _documentSignaturesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.documentSignatures,
        aliasName: 'signers__id__document_signatures__signer_id',
      );

  $$DocumentSignaturesTableProcessedTableManager get documentSignaturesRefs {
    final manager = $$DocumentSignaturesTableTableManager(
      $_db,
      $_db.documentSignatures,
    ).filter((f) => f.signerId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _documentSignaturesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SignersTableFilterComposer
    extends Composer<_$AppDatabase, $SignersTable> {
  $$SignersTableFilterComposer({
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

  ColumnFilters<String> get fullName => $composableBuilder(
    column: $table.fullName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> signatureRolesRefs(
    Expression<bool> Function($$SignatureRolesTableFilterComposer f) f,
  ) {
    final $$SignatureRolesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.signatureRoles,
      getReferencedColumn: (t) => t.lastSignerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SignatureRolesTableFilterComposer(
            $db: $db,
            $table: $db.signatureRoles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> roleSignersRefs(
    Expression<bool> Function($$RoleSignersTableFilterComposer f) f,
  ) {
    final $$RoleSignersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.roleSigners,
      getReferencedColumn: (t) => t.signerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoleSignersTableFilterComposer(
            $db: $db,
            $table: $db.roleSigners,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> workItemsRefs(
    Expression<bool> Function($$WorkItemsTableFilterComposer f) f,
  ) {
    final $$WorkItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workItems,
      getReferencedColumn: (t) => t.unitSignerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkItemsTableFilterComposer(
            $db: $db,
            $table: $db.workItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> documentSignaturesRefs(
    Expression<bool> Function($$DocumentSignaturesTableFilterComposer f) f,
  ) {
    final $$DocumentSignaturesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documentSignatures,
      getReferencedColumn: (t) => t.signerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentSignaturesTableFilterComposer(
            $db: $db,
            $table: $db.documentSignatures,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SignersTableOrderingComposer
    extends Composer<_$AppDatabase, $SignersTable> {
  $$SignersTableOrderingComposer({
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

  ColumnOrderings<String> get fullName => $composableBuilder(
    column: $table.fullName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SignersTableAnnotationComposer
    extends Composer<_$AppDatabase, $SignersTable> {
  $$SignersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fullName =>
      $composableBuilder(column: $table.fullName, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  Expression<T> signatureRolesRefs<T extends Object>(
    Expression<T> Function($$SignatureRolesTableAnnotationComposer a) f,
  ) {
    final $$SignatureRolesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.signatureRoles,
      getReferencedColumn: (t) => t.lastSignerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SignatureRolesTableAnnotationComposer(
            $db: $db,
            $table: $db.signatureRoles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> roleSignersRefs<T extends Object>(
    Expression<T> Function($$RoleSignersTableAnnotationComposer a) f,
  ) {
    final $$RoleSignersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.roleSigners,
      getReferencedColumn: (t) => t.signerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoleSignersTableAnnotationComposer(
            $db: $db,
            $table: $db.roleSigners,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> workItemsRefs<T extends Object>(
    Expression<T> Function($$WorkItemsTableAnnotationComposer a) f,
  ) {
    final $$WorkItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workItems,
      getReferencedColumn: (t) => t.unitSignerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.workItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> documentSignaturesRefs<T extends Object>(
    Expression<T> Function($$DocumentSignaturesTableAnnotationComposer a) f,
  ) {
    final $$DocumentSignaturesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.documentSignatures,
          getReferencedColumn: (t) => t.signerId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$DocumentSignaturesTableAnnotationComposer(
                $db: $db,
                $table: $db.documentSignatures,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$SignersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SignersTable,
          Signer,
          $$SignersTableFilterComposer,
          $$SignersTableOrderingComposer,
          $$SignersTableAnnotationComposer,
          $$SignersTableCreateCompanionBuilder,
          $$SignersTableUpdateCompanionBuilder,
          (Signer, $$SignersTableReferences),
          Signer,
          PrefetchHooks Function({
            bool signatureRolesRefs,
            bool roleSignersRefs,
            bool workItemsRefs,
            bool documentSignaturesRefs,
          })
        > {
  $$SignersTableTableManager(_$AppDatabase db, $SignersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SignersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SignersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SignersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> fullName = const Value.absent(),
                Value<String?> unit = const Value.absent(),
                Value<String?> description = const Value.absent(),
              }) => SignersCompanion(
                id: id,
                fullName: fullName,
                unit: unit,
                description: description,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String fullName,
                Value<String?> unit = const Value.absent(),
                Value<String?> description = const Value.absent(),
              }) => SignersCompanion.insert(
                id: id,
                fullName: fullName,
                unit: unit,
                description: description,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SignersTable, Signer>(table),
                  $$SignersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                signatureRolesRefs = false,
                roleSignersRefs = false,
                workItemsRefs = false,
                documentSignaturesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (signatureRolesRefs) db.signatureRoles,
                    if (roleSignersRefs) db.roleSigners,
                    if (workItemsRefs) db.workItems,
                    if (documentSignaturesRefs) db.documentSignatures,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (signatureRolesRefs)
                        await $_getPrefetchedDataByColumns<
                          Signer,
                          $SignersTable,
                          SignatureRole,
                          $SignatureRolesTable
                        >(
                          currentTable: table,
                          referencedTable: $$SignersTableReferences
                              ._signatureRolesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SignersTableReferences(
                                db,
                                table,
                                p0,
                              ).signatureRolesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'last_signer_id',
                          typedResults: items,
                        ),
                      if (roleSignersRefs)
                        await $_getPrefetchedDataByColumns<
                          Signer,
                          $SignersTable,
                          RoleSigner,
                          $RoleSignersTable
                        >(
                          currentTable: table,
                          referencedTable: $$SignersTableReferences
                              ._roleSignersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SignersTableReferences(
                                db,
                                table,
                                p0,
                              ).roleSignersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'signer_id',
                          typedResults: items,
                        ),
                      if (workItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          Signer,
                          $SignersTable,
                          WorkItem,
                          $WorkItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SignersTableReferences
                              ._workItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SignersTableReferences(
                                db,
                                table,
                                p0,
                              ).workItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'unit_signer_id',
                          typedResults: items,
                        ),
                      if (documentSignaturesRefs)
                        await $_getPrefetchedDataByColumns<
                          Signer,
                          $SignersTable,
                          DocumentSignature,
                          $DocumentSignaturesTable
                        >(
                          currentTable: table,
                          referencedTable: $$SignersTableReferences
                              ._documentSignaturesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SignersTableReferences(
                                db,
                                table,
                                p0,
                              ).documentSignaturesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'signer_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SignersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SignersTable,
      Signer,
      $$SignersTableFilterComposer,
      $$SignersTableOrderingComposer,
      $$SignersTableAnnotationComposer,
      $$SignersTableCreateCompanionBuilder,
      $$SignersTableUpdateCompanionBuilder,
      (Signer, $$SignersTableReferences),
      Signer,
      PrefetchHooks Function({
        bool signatureRolesRefs,
        bool roleSignersRefs,
        bool workItemsRefs,
        bool documentSignaturesRefs,
      })
    >;
typedef $$SignatureRolesTableCreateCompanionBuilder =
    SignatureRolesCompanion Function({
      Value<int> id,
      required String pageKey,
      required int roleNumber,
      required String title,
      Value<int> rememberLastSelection,
      Value<int?> lastSignerId,
    });
typedef $$SignatureRolesTableUpdateCompanionBuilder =
    SignatureRolesCompanion Function({
      Value<int> id,
      Value<String> pageKey,
      Value<int> roleNumber,
      Value<String> title,
      Value<int> rememberLastSelection,
      Value<int?> lastSignerId,
    });

final class $$SignatureRolesTableReferences
    extends BaseReferences<_$AppDatabase, $SignatureRolesTable, SignatureRole> {
  $$SignatureRolesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SignersTable _lastSignerIdTable(_$AppDatabase db) =>
      db.signers.createAlias('signature_roles__last_signer_id__signers__id');

  $$SignersTableProcessedTableManager? get lastSignerId {
    final $_column = $_itemColumn<int>('last_signer_id');
    if ($_column == null) return null;
    final manager = $$SignersTableTableManager(
      $_db,
      $_db.signers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_lastSignerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$RoleSignersTable, List<RoleSigner>>
  _roleSignersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.roleSigners,
    aliasName: 'signature_roles__id__role_signers__role_id',
  );

  $$RoleSignersTableProcessedTableManager get roleSignersRefs {
    final manager = $$RoleSignersTableTableManager(
      $_db,
      $_db.roleSigners,
    ).filter((f) => f.roleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_roleSignersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DocumentSignaturesTable, List<DocumentSignature>>
  _documentSignaturesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.documentSignatures,
        aliasName: 'signature_roles__id__document_signatures__role_id',
      );

  $$DocumentSignaturesTableProcessedTableManager get documentSignaturesRefs {
    final manager = $$DocumentSignaturesTableTableManager(
      $_db,
      $_db.documentSignatures,
    ).filter((f) => f.roleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _documentSignaturesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SignatureRolesTableFilterComposer
    extends Composer<_$AppDatabase, $SignatureRolesTable> {
  $$SignatureRolesTableFilterComposer({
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

  ColumnFilters<String> get pageKey => $composableBuilder(
    column: $table.pageKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get roleNumber => $composableBuilder(
    column: $table.roleNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rememberLastSelection => $composableBuilder(
    column: $table.rememberLastSelection,
    builder: (column) => ColumnFilters(column),
  );

  $$SignersTableFilterComposer get lastSignerId {
    final $$SignersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lastSignerId,
      referencedTable: $db.signers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SignersTableFilterComposer(
            $db: $db,
            $table: $db.signers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> roleSignersRefs(
    Expression<bool> Function($$RoleSignersTableFilterComposer f) f,
  ) {
    final $$RoleSignersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.roleSigners,
      getReferencedColumn: (t) => t.roleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoleSignersTableFilterComposer(
            $db: $db,
            $table: $db.roleSigners,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> documentSignaturesRefs(
    Expression<bool> Function($$DocumentSignaturesTableFilterComposer f) f,
  ) {
    final $$DocumentSignaturesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documentSignatures,
      getReferencedColumn: (t) => t.roleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentSignaturesTableFilterComposer(
            $db: $db,
            $table: $db.documentSignatures,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SignatureRolesTableOrderingComposer
    extends Composer<_$AppDatabase, $SignatureRolesTable> {
  $$SignatureRolesTableOrderingComposer({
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

  ColumnOrderings<String> get pageKey => $composableBuilder(
    column: $table.pageKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get roleNumber => $composableBuilder(
    column: $table.roleNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rememberLastSelection => $composableBuilder(
    column: $table.rememberLastSelection,
    builder: (column) => ColumnOrderings(column),
  );

  $$SignersTableOrderingComposer get lastSignerId {
    final $$SignersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lastSignerId,
      referencedTable: $db.signers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SignersTableOrderingComposer(
            $db: $db,
            $table: $db.signers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SignatureRolesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SignatureRolesTable> {
  $$SignatureRolesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get pageKey =>
      $composableBuilder(column: $table.pageKey, builder: (column) => column);

  GeneratedColumn<int> get roleNumber => $composableBuilder(
    column: $table.roleNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get rememberLastSelection => $composableBuilder(
    column: $table.rememberLastSelection,
    builder: (column) => column,
  );

  $$SignersTableAnnotationComposer get lastSignerId {
    final $$SignersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lastSignerId,
      referencedTable: $db.signers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SignersTableAnnotationComposer(
            $db: $db,
            $table: $db.signers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> roleSignersRefs<T extends Object>(
    Expression<T> Function($$RoleSignersTableAnnotationComposer a) f,
  ) {
    final $$RoleSignersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.roleSigners,
      getReferencedColumn: (t) => t.roleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoleSignersTableAnnotationComposer(
            $db: $db,
            $table: $db.roleSigners,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> documentSignaturesRefs<T extends Object>(
    Expression<T> Function($$DocumentSignaturesTableAnnotationComposer a) f,
  ) {
    final $$DocumentSignaturesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.documentSignatures,
          getReferencedColumn: (t) => t.roleId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$DocumentSignaturesTableAnnotationComposer(
                $db: $db,
                $table: $db.documentSignatures,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$SignatureRolesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SignatureRolesTable,
          SignatureRole,
          $$SignatureRolesTableFilterComposer,
          $$SignatureRolesTableOrderingComposer,
          $$SignatureRolesTableAnnotationComposer,
          $$SignatureRolesTableCreateCompanionBuilder,
          $$SignatureRolesTableUpdateCompanionBuilder,
          (SignatureRole, $$SignatureRolesTableReferences),
          SignatureRole,
          PrefetchHooks Function({
            bool lastSignerId,
            bool roleSignersRefs,
            bool documentSignaturesRefs,
          })
        > {
  $$SignatureRolesTableTableManager(
    _$AppDatabase db,
    $SignatureRolesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SignatureRolesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SignatureRolesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SignatureRolesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> pageKey = const Value.absent(),
                Value<int> roleNumber = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> rememberLastSelection = const Value.absent(),
                Value<int?> lastSignerId = const Value.absent(),
              }) => SignatureRolesCompanion(
                id: id,
                pageKey: pageKey,
                roleNumber: roleNumber,
                title: title,
                rememberLastSelection: rememberLastSelection,
                lastSignerId: lastSignerId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String pageKey,
                required int roleNumber,
                required String title,
                Value<int> rememberLastSelection = const Value.absent(),
                Value<int?> lastSignerId = const Value.absent(),
              }) => SignatureRolesCompanion.insert(
                id: id,
                pageKey: pageKey,
                roleNumber: roleNumber,
                title: title,
                rememberLastSelection: rememberLastSelection,
                lastSignerId: lastSignerId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SignatureRolesTable, SignatureRole>(table),
                  $$SignatureRolesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                lastSignerId = false,
                roleSignersRefs = false,
                documentSignaturesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (roleSignersRefs) db.roleSigners,
                    if (documentSignaturesRefs) db.documentSignatures,
                  ],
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
                        if (lastSignerId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.lastSignerId,
                            referencedTable: $$SignatureRolesTableReferences
                                ._lastSignerIdTable(db),
                            referencedColumn: $$SignatureRolesTableReferences
                                ._lastSignerIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (roleSignersRefs)
                        await $_getPrefetchedDataByColumns<
                          SignatureRole,
                          $SignatureRolesTable,
                          RoleSigner,
                          $RoleSignersTable
                        >(
                          currentTable: table,
                          referencedTable: $$SignatureRolesTableReferences
                              ._roleSignersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SignatureRolesTableReferences(
                                db,
                                table,
                                p0,
                              ).roleSignersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'role_id',
                          typedResults: items,
                        ),
                      if (documentSignaturesRefs)
                        await $_getPrefetchedDataByColumns<
                          SignatureRole,
                          $SignatureRolesTable,
                          DocumentSignature,
                          $DocumentSignaturesTable
                        >(
                          currentTable: table,
                          referencedTable: $$SignatureRolesTableReferences
                              ._documentSignaturesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SignatureRolesTableReferences(
                                db,
                                table,
                                p0,
                              ).documentSignaturesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'role_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SignatureRolesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SignatureRolesTable,
      SignatureRole,
      $$SignatureRolesTableFilterComposer,
      $$SignatureRolesTableOrderingComposer,
      $$SignatureRolesTableAnnotationComposer,
      $$SignatureRolesTableCreateCompanionBuilder,
      $$SignatureRolesTableUpdateCompanionBuilder,
      (SignatureRole, $$SignatureRolesTableReferences),
      SignatureRole,
      PrefetchHooks Function({
        bool lastSignerId,
        bool roleSignersRefs,
        bool documentSignaturesRefs,
      })
    >;
typedef $$RoleSignersTableCreateCompanionBuilder =
    RoleSignersCompanion Function({
      required int roleId,
      required int signerId,
      Value<int> rowid,
    });
typedef $$RoleSignersTableUpdateCompanionBuilder =
    RoleSignersCompanion Function({
      Value<int> roleId,
      Value<int> signerId,
      Value<int> rowid,
    });

final class $$RoleSignersTableReferences
    extends BaseReferences<_$AppDatabase, $RoleSignersTable, RoleSigner> {
  $$RoleSignersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SignatureRolesTable _roleIdTable(_$AppDatabase db) => db
      .signatureRoles
      .createAlias('role_signers__role_id__signature_roles__id');

  $$SignatureRolesTableProcessedTableManager get roleId {
    final $_column = $_itemColumn<int>('role_id')!;

    final manager = $$SignatureRolesTableTableManager(
      $_db,
      $_db.signatureRoles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_roleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SignersTable _signerIdTable(_$AppDatabase db) =>
      db.signers.createAlias('role_signers__signer_id__signers__id');

  $$SignersTableProcessedTableManager get signerId {
    final $_column = $_itemColumn<int>('signer_id')!;

    final manager = $$SignersTableTableManager(
      $_db,
      $_db.signers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_signerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RoleSignersTableFilterComposer
    extends Composer<_$AppDatabase, $RoleSignersTable> {
  $$RoleSignersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$SignatureRolesTableFilterComposer get roleId {
    final $$SignatureRolesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.roleId,
      referencedTable: $db.signatureRoles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SignatureRolesTableFilterComposer(
            $db: $db,
            $table: $db.signatureRoles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SignersTableFilterComposer get signerId {
    final $$SignersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.signerId,
      referencedTable: $db.signers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SignersTableFilterComposer(
            $db: $db,
            $table: $db.signers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RoleSignersTableOrderingComposer
    extends Composer<_$AppDatabase, $RoleSignersTable> {
  $$RoleSignersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$SignatureRolesTableOrderingComposer get roleId {
    final $$SignatureRolesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.roleId,
      referencedTable: $db.signatureRoles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SignatureRolesTableOrderingComposer(
            $db: $db,
            $table: $db.signatureRoles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SignersTableOrderingComposer get signerId {
    final $$SignersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.signerId,
      referencedTable: $db.signers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SignersTableOrderingComposer(
            $db: $db,
            $table: $db.signers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RoleSignersTableAnnotationComposer
    extends Composer<_$AppDatabase, $RoleSignersTable> {
  $$RoleSignersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$SignatureRolesTableAnnotationComposer get roleId {
    final $$SignatureRolesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.roleId,
      referencedTable: $db.signatureRoles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SignatureRolesTableAnnotationComposer(
            $db: $db,
            $table: $db.signatureRoles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SignersTableAnnotationComposer get signerId {
    final $$SignersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.signerId,
      referencedTable: $db.signers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SignersTableAnnotationComposer(
            $db: $db,
            $table: $db.signers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RoleSignersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RoleSignersTable,
          RoleSigner,
          $$RoleSignersTableFilterComposer,
          $$RoleSignersTableOrderingComposer,
          $$RoleSignersTableAnnotationComposer,
          $$RoleSignersTableCreateCompanionBuilder,
          $$RoleSignersTableUpdateCompanionBuilder,
          (RoleSigner, $$RoleSignersTableReferences),
          RoleSigner,
          PrefetchHooks Function({bool roleId, bool signerId})
        > {
  $$RoleSignersTableTableManager(_$AppDatabase db, $RoleSignersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoleSignersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RoleSignersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RoleSignersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> roleId = const Value.absent(),
                Value<int> signerId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoleSignersCompanion(
                roleId: roleId,
                signerId: signerId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int roleId,
                required int signerId,
                Value<int> rowid = const Value.absent(),
              }) => RoleSignersCompanion.insert(
                roleId: roleId,
                signerId: signerId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RoleSignersTable, RoleSigner>(table),
                  $$RoleSignersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({roleId = false, signerId = false}) {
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
                    if (roleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.roleId,
                        referencedTable: $$RoleSignersTableReferences
                            ._roleIdTable(db),
                        referencedColumn: $$RoleSignersTableReferences
                            ._roleIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (signerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.signerId,
                        referencedTable: $$RoleSignersTableReferences
                            ._signerIdTable(db),
                        referencedColumn: $$RoleSignersTableReferences
                            ._signerIdTable(db)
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

typedef $$RoleSignersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RoleSignersTable,
      RoleSigner,
      $$RoleSignersTableFilterComposer,
      $$RoleSignersTableOrderingComposer,
      $$RoleSignersTableAnnotationComposer,
      $$RoleSignersTableCreateCompanionBuilder,
      $$RoleSignersTableUpdateCompanionBuilder,
      (RoleSigner, $$RoleSignersTableReferences),
      RoleSigner,
      PrefetchHooks Function({bool roleId, bool signerId})
    >;
typedef $$WorkItemsTableCreateCompanionBuilder = WorkItemsCompanion Function({
  Value<int> id,
  required int personId,
  Value<int?> fiscalYearId,
  Value<int?> unitSignerId,
  required String title,
  required String description,
  Value<String?> detailsJson,
  required double totalAmount,
});
typedef $$WorkItemsTableUpdateCompanionBuilder = WorkItemsCompanion Function({
  Value<int> id,
  Value<int> personId,
  Value<int?> fiscalYearId,
  Value<int?> unitSignerId,
  Value<String> title,
  Value<String> description,
  Value<String?> detailsJson,
  Value<double> totalAmount,
});

final class $$WorkItemsTableReferences
    extends BaseReferences<_$AppDatabase, $WorkItemsTable, WorkItem> {
  $$WorkItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PersonsTable _personIdTable(_$AppDatabase db) =>
      db.persons.createAlias('work_items__person_id__persons__id');

  $$PersonsTableProcessedTableManager get personId {
    final $_column = $_itemColumn<int>('person_id')!;

    final manager = $$PersonsTableTableManager(
      $_db,
      $_db.persons,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_personIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $FiscalYearsTable _fiscalYearIdTable(_$AppDatabase db) => db
      .fiscalYears
      .createAlias('work_items__fiscal_year_id__fiscal_years__id');

  $$FiscalYearsTableProcessedTableManager? get fiscalYearId {
    final $_column = $_itemColumn<int>('fiscal_year_id');
    if ($_column == null) return null;
    final manager = $$FiscalYearsTableTableManager(
      $_db,
      $_db.fiscalYears,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_fiscalYearIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SignersTable _unitSignerIdTable(_$AppDatabase db) =>
      db.signers.createAlias('work_items__unit_signer_id__signers__id');

  $$SignersTableProcessedTableManager? get unitSignerId {
    final $_column = $_itemColumn<int>('unit_signer_id');
    if ($_column == null) return null;
    final manager = $$SignersTableTableManager(
      $_db,
      $_db.signers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_unitSignerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$DocumentItemsTable, List<DocumentItem>>
  _documentItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.documentItems,
    aliasName: 'work_items__id__document_items__work_item_id',
  );

  $$DocumentItemsTableProcessedTableManager get documentItemsRefs {
    final manager = $$DocumentItemsTableTableManager(
      $_db,
      $_db.documentItems,
    ).filter((f) => f.workItemId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_documentItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WorkItemsTableFilterComposer
    extends Composer<_$AppDatabase, $WorkItemsTable> {
  $$WorkItemsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detailsJson => $composableBuilder(
    column: $table.detailsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => ColumnFilters(column),
  );

  $$PersonsTableFilterComposer get personId {
    final $$PersonsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.persons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PersonsTableFilterComposer(
            $db: $db,
            $table: $db.persons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FiscalYearsTableFilterComposer get fiscalYearId {
    final $$FiscalYearsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fiscalYearId,
      referencedTable: $db.fiscalYears,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FiscalYearsTableFilterComposer(
            $db: $db,
            $table: $db.fiscalYears,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SignersTableFilterComposer get unitSignerId {
    final $$SignersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.unitSignerId,
      referencedTable: $db.signers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SignersTableFilterComposer(
            $db: $db,
            $table: $db.signers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> documentItemsRefs(
    Expression<bool> Function($$DocumentItemsTableFilterComposer f) f,
  ) {
    final $$DocumentItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documentItems,
      getReferencedColumn: (t) => t.workItemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentItemsTableFilterComposer(
            $db: $db,
            $table: $db.documentItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkItemsTable> {
  $$WorkItemsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detailsJson => $composableBuilder(
    column: $table.detailsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => ColumnOrderings(column),
  );

  $$PersonsTableOrderingComposer get personId {
    final $$PersonsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.persons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PersonsTableOrderingComposer(
            $db: $db,
            $table: $db.persons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FiscalYearsTableOrderingComposer get fiscalYearId {
    final $$FiscalYearsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fiscalYearId,
      referencedTable: $db.fiscalYears,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FiscalYearsTableOrderingComposer(
            $db: $db,
            $table: $db.fiscalYears,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SignersTableOrderingComposer get unitSignerId {
    final $$SignersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.unitSignerId,
      referencedTable: $db.signers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SignersTableOrderingComposer(
            $db: $db,
            $table: $db.signers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WorkItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkItemsTable> {
  $$WorkItemsTableAnnotationComposer({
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

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get detailsJson => $composableBuilder(
    column: $table.detailsJson,
    builder: (column) => column,
  );

  GeneratedColumn<double> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => column,
  );

  $$PersonsTableAnnotationComposer get personId {
    final $$PersonsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.persons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PersonsTableAnnotationComposer(
            $db: $db,
            $table: $db.persons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FiscalYearsTableAnnotationComposer get fiscalYearId {
    final $$FiscalYearsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fiscalYearId,
      referencedTable: $db.fiscalYears,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FiscalYearsTableAnnotationComposer(
            $db: $db,
            $table: $db.fiscalYears,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SignersTableAnnotationComposer get unitSignerId {
    final $$SignersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.unitSignerId,
      referencedTable: $db.signers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SignersTableAnnotationComposer(
            $db: $db,
            $table: $db.signers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> documentItemsRefs<T extends Object>(
    Expression<T> Function($$DocumentItemsTableAnnotationComposer a) f,
  ) {
    final $$DocumentItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documentItems,
      getReferencedColumn: (t) => t.workItemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.documentItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkItemsTable,
          WorkItem,
          $$WorkItemsTableFilterComposer,
          $$WorkItemsTableOrderingComposer,
          $$WorkItemsTableAnnotationComposer,
          $$WorkItemsTableCreateCompanionBuilder,
          $$WorkItemsTableUpdateCompanionBuilder,
          (WorkItem, $$WorkItemsTableReferences),
          WorkItem,
          PrefetchHooks Function({
            bool personId,
            bool fiscalYearId,
            bool unitSignerId,
            bool documentItemsRefs,
          })
        > {
  $$WorkItemsTableTableManager(_$AppDatabase db, $WorkItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> personId = const Value.absent(),
                Value<int?> fiscalYearId = const Value.absent(),
                Value<int?> unitSignerId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String?> detailsJson = const Value.absent(),
                Value<double> totalAmount = const Value.absent(),
              }) => WorkItemsCompanion(
                id: id,
                personId: personId,
                fiscalYearId: fiscalYearId,
                unitSignerId: unitSignerId,
                title: title,
                description: description,
                detailsJson: detailsJson,
                totalAmount: totalAmount,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int personId,
                Value<int?> fiscalYearId = const Value.absent(),
                Value<int?> unitSignerId = const Value.absent(),
                required String title,
                required String description,
                Value<String?> detailsJson = const Value.absent(),
                required double totalAmount,
              }) => WorkItemsCompanion.insert(
                id: id,
                personId: personId,
                fiscalYearId: fiscalYearId,
                unitSignerId: unitSignerId,
                title: title,
                description: description,
                detailsJson: detailsJson,
                totalAmount: totalAmount,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkItemsTable, WorkItem>(table),
                  $$WorkItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                personId = false,
                fiscalYearId = false,
                unitSignerId = false,
                documentItemsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (documentItemsRefs) db.documentItems,
                  ],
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
                        if (personId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.personId,
                            referencedTable: $$WorkItemsTableReferences
                                ._personIdTable(db),
                            referencedColumn: $$WorkItemsTableReferences
                                ._personIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (fiscalYearId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.fiscalYearId,
                            referencedTable: $$WorkItemsTableReferences
                                ._fiscalYearIdTable(db),
                            referencedColumn: $$WorkItemsTableReferences
                                ._fiscalYearIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (unitSignerId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.unitSignerId,
                            referencedTable: $$WorkItemsTableReferences
                                ._unitSignerIdTable(db),
                            referencedColumn: $$WorkItemsTableReferences
                                ._unitSignerIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (documentItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          WorkItem,
                          $WorkItemsTable,
                          DocumentItem,
                          $DocumentItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$WorkItemsTableReferences
                              ._documentItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorkItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).documentItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'work_item_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$WorkItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkItemsTable,
      WorkItem,
      $$WorkItemsTableFilterComposer,
      $$WorkItemsTableOrderingComposer,
      $$WorkItemsTableAnnotationComposer,
      $$WorkItemsTableCreateCompanionBuilder,
      $$WorkItemsTableUpdateCompanionBuilder,
      (WorkItem, $$WorkItemsTableReferences),
      WorkItem,
      PrefetchHooks Function({
        bool personId,
        bool fiscalYearId,
        bool unitSignerId,
        bool documentItemsRefs,
      })
    >;
typedef $$DocumentsTableCreateCompanionBuilder = DocumentsCompanion Function({
  Value<int> id,
  required int fiscalYearId,
  required String documentNumber,
  Value<String?> accountingDocumentNumber,
  required String documentDate,
  required int personId,
  required int accountId,
  required double totalAmount,
  Value<String?> description,
  Value<String?> personName,
  Value<String?> nationalId,
  Value<String?> bankName,
  Value<String?> accountNumber,
  Value<String?> shebaNumber,
  Value<String?> paymentTrackingCode,
  Value<String?> paymentDate,
  Value<String?> paymentNotes,
});
typedef $$DocumentsTableUpdateCompanionBuilder = DocumentsCompanion Function({
  Value<int> id,
  Value<int> fiscalYearId,
  Value<String> documentNumber,
  Value<String?> accountingDocumentNumber,
  Value<String> documentDate,
  Value<int> personId,
  Value<int> accountId,
  Value<double> totalAmount,
  Value<String?> description,
  Value<String?> personName,
  Value<String?> nationalId,
  Value<String?> bankName,
  Value<String?> accountNumber,
  Value<String?> shebaNumber,
  Value<String?> paymentTrackingCode,
  Value<String?> paymentDate,
  Value<String?> paymentNotes,
});

final class $$DocumentsTableReferences
    extends BaseReferences<_$AppDatabase, $DocumentsTable, Document> {
  $$DocumentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $FiscalYearsTable _fiscalYearIdTable(_$AppDatabase db) =>
      db.fiscalYears.createAlias('documents__fiscal_year_id__fiscal_years__id');

  $$FiscalYearsTableProcessedTableManager get fiscalYearId {
    final $_column = $_itemColumn<int>('fiscal_year_id')!;

    final manager = $$FiscalYearsTableTableManager(
      $_db,
      $_db.fiscalYears,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_fiscalYearIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PersonsTable _personIdTable(_$AppDatabase db) =>
      db.persons.createAlias('documents__person_id__persons__id');

  $$PersonsTableProcessedTableManager get personId {
    final $_column = $_itemColumn<int>('person_id')!;

    final manager = $$PersonsTableTableManager(
      $_db,
      $_db.persons,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_personIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $AccountsTable _accountIdTable(_$AppDatabase db) =>
      db.accounts.createAlias('documents__account_id__accounts__id');

  $$AccountsTableProcessedTableManager get accountId {
    final $_column = $_itemColumn<int>('account_id')!;

    final manager = $$AccountsTableTableManager(
      $_db,
      $_db.accounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$DocumentItemsTable, List<DocumentItem>>
  _documentItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.documentItems,
    aliasName: 'documents__id__document_items__document_id',
  );

  $$DocumentItemsTableProcessedTableManager get documentItemsRefs {
    final manager = $$DocumentItemsTableTableManager(
      $_db,
      $_db.documentItems,
    ).filter((f) => f.documentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_documentItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DocumentSignaturesTable, List<DocumentSignature>>
  _documentSignaturesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.documentSignatures,
        aliasName: 'documents__id__document_signatures__document_id',
      );

  $$DocumentSignaturesTableProcessedTableManager get documentSignaturesRefs {
    final manager = $$DocumentSignaturesTableTableManager(
      $_db,
      $_db.documentSignatures,
    ).filter((f) => f.documentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _documentSignaturesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DocumentsTableFilterComposer
    extends Composer<_$AppDatabase, $DocumentsTable> {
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

  ColumnFilters<String> get documentNumber => $composableBuilder(
    column: $table.documentNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountingDocumentNumber => $composableBuilder(
    column: $table.accountingDocumentNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get documentDate => $composableBuilder(
    column: $table.documentDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get personName => $composableBuilder(
    column: $table.personName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nationalId => $composableBuilder(
    column: $table.nationalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bankName => $composableBuilder(
    column: $table.bankName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountNumber => $composableBuilder(
    column: $table.accountNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shebaNumber => $composableBuilder(
    column: $table.shebaNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paymentTrackingCode => $composableBuilder(
    column: $table.paymentTrackingCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paymentDate => $composableBuilder(
    column: $table.paymentDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paymentNotes => $composableBuilder(
    column: $table.paymentNotes,
    builder: (column) => ColumnFilters(column),
  );

  $$FiscalYearsTableFilterComposer get fiscalYearId {
    final $$FiscalYearsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fiscalYearId,
      referencedTable: $db.fiscalYears,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FiscalYearsTableFilterComposer(
            $db: $db,
            $table: $db.fiscalYears,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PersonsTableFilterComposer get personId {
    final $$PersonsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.persons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PersonsTableFilterComposer(
            $db: $db,
            $table: $db.persons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AccountsTableFilterComposer get accountId {
    final $$AccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> documentItemsRefs(
    Expression<bool> Function($$DocumentItemsTableFilterComposer f) f,
  ) {
    final $$DocumentItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documentItems,
      getReferencedColumn: (t) => t.documentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentItemsTableFilterComposer(
            $db: $db,
            $table: $db.documentItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> documentSignaturesRefs(
    Expression<bool> Function($$DocumentSignaturesTableFilterComposer f) f,
  ) {
    final $$DocumentSignaturesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documentSignatures,
      getReferencedColumn: (t) => t.documentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentSignaturesTableFilterComposer(
            $db: $db,
            $table: $db.documentSignatures,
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
    extends Composer<_$AppDatabase, $DocumentsTable> {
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

  ColumnOrderings<String> get documentNumber => $composableBuilder(
    column: $table.documentNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountingDocumentNumber => $composableBuilder(
    column: $table.accountingDocumentNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get documentDate => $composableBuilder(
    column: $table.documentDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get personName => $composableBuilder(
    column: $table.personName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nationalId => $composableBuilder(
    column: $table.nationalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bankName => $composableBuilder(
    column: $table.bankName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountNumber => $composableBuilder(
    column: $table.accountNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shebaNumber => $composableBuilder(
    column: $table.shebaNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentTrackingCode => $composableBuilder(
    column: $table.paymentTrackingCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentDate => $composableBuilder(
    column: $table.paymentDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentNotes => $composableBuilder(
    column: $table.paymentNotes,
    builder: (column) => ColumnOrderings(column),
  );

  $$FiscalYearsTableOrderingComposer get fiscalYearId {
    final $$FiscalYearsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fiscalYearId,
      referencedTable: $db.fiscalYears,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FiscalYearsTableOrderingComposer(
            $db: $db,
            $table: $db.fiscalYears,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PersonsTableOrderingComposer get personId {
    final $$PersonsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.persons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PersonsTableOrderingComposer(
            $db: $db,
            $table: $db.persons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AccountsTableOrderingComposer get accountId {
    final $$AccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableOrderingComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DocumentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DocumentsTable> {
  $$DocumentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get documentNumber => $composableBuilder(
    column: $table.documentNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get accountingDocumentNumber => $composableBuilder(
    column: $table.accountingDocumentNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get documentDate => $composableBuilder(
    column: $table.documentDate,
    builder: (column) => column,
  );

  GeneratedColumn<double> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get personName => $composableBuilder(
    column: $table.personName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nationalId => $composableBuilder(
    column: $table.nationalId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bankName =>
      $composableBuilder(column: $table.bankName, builder: (column) => column);

  GeneratedColumn<String> get accountNumber => $composableBuilder(
    column: $table.accountNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get shebaNumber => $composableBuilder(
    column: $table.shebaNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get paymentTrackingCode => $composableBuilder(
    column: $table.paymentTrackingCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get paymentDate => $composableBuilder(
    column: $table.paymentDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get paymentNotes => $composableBuilder(
    column: $table.paymentNotes,
    builder: (column) => column,
  );

  $$FiscalYearsTableAnnotationComposer get fiscalYearId {
    final $$FiscalYearsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fiscalYearId,
      referencedTable: $db.fiscalYears,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FiscalYearsTableAnnotationComposer(
            $db: $db,
            $table: $db.fiscalYears,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PersonsTableAnnotationComposer get personId {
    final $$PersonsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.persons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PersonsTableAnnotationComposer(
            $db: $db,
            $table: $db.persons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AccountsTableAnnotationComposer get accountId {
    final $$AccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> documentItemsRefs<T extends Object>(
    Expression<T> Function($$DocumentItemsTableAnnotationComposer a) f,
  ) {
    final $$DocumentItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documentItems,
      getReferencedColumn: (t) => t.documentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.documentItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> documentSignaturesRefs<T extends Object>(
    Expression<T> Function($$DocumentSignaturesTableAnnotationComposer a) f,
  ) {
    final $$DocumentSignaturesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.documentSignatures,
          getReferencedColumn: (t) => t.documentId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$DocumentSignaturesTableAnnotationComposer(
                $db: $db,
                $table: $db.documentSignatures,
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
          _$AppDatabase,
          $DocumentsTable,
          Document,
          $$DocumentsTableFilterComposer,
          $$DocumentsTableOrderingComposer,
          $$DocumentsTableAnnotationComposer,
          $$DocumentsTableCreateCompanionBuilder,
          $$DocumentsTableUpdateCompanionBuilder,
          (Document, $$DocumentsTableReferences),
          Document,
          PrefetchHooks Function({
            bool fiscalYearId,
            bool personId,
            bool accountId,
            bool documentItemsRefs,
            bool documentSignaturesRefs,
          })
        > {
  $$DocumentsTableTableManager(_$AppDatabase db, $DocumentsTable table)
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
                Value<int> fiscalYearId = const Value.absent(),
                Value<String> documentNumber = const Value.absent(),
                Value<String?> accountingDocumentNumber = const Value.absent(),
                Value<String> documentDate = const Value.absent(),
                Value<int> personId = const Value.absent(),
                Value<int> accountId = const Value.absent(),
                Value<double> totalAmount = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> personName = const Value.absent(),
                Value<String?> nationalId = const Value.absent(),
                Value<String?> bankName = const Value.absent(),
                Value<String?> accountNumber = const Value.absent(),
                Value<String?> shebaNumber = const Value.absent(),
                Value<String?> paymentTrackingCode = const Value.absent(),
                Value<String?> paymentDate = const Value.absent(),
                Value<String?> paymentNotes = const Value.absent(),
              }) => DocumentsCompanion(
                id: id,
                fiscalYearId: fiscalYearId,
                documentNumber: documentNumber,
                accountingDocumentNumber: accountingDocumentNumber,
                documentDate: documentDate,
                personId: personId,
                accountId: accountId,
                totalAmount: totalAmount,
                description: description,
                personName: personName,
                nationalId: nationalId,
                bankName: bankName,
                accountNumber: accountNumber,
                shebaNumber: shebaNumber,
                paymentTrackingCode: paymentTrackingCode,
                paymentDate: paymentDate,
                paymentNotes: paymentNotes,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int fiscalYearId,
                required String documentNumber,
                Value<String?> accountingDocumentNumber = const Value.absent(),
                required String documentDate,
                required int personId,
                required int accountId,
                required double totalAmount,
                Value<String?> description = const Value.absent(),
                Value<String?> personName = const Value.absent(),
                Value<String?> nationalId = const Value.absent(),
                Value<String?> bankName = const Value.absent(),
                Value<String?> accountNumber = const Value.absent(),
                Value<String?> shebaNumber = const Value.absent(),
                Value<String?> paymentTrackingCode = const Value.absent(),
                Value<String?> paymentDate = const Value.absent(),
                Value<String?> paymentNotes = const Value.absent(),
              }) => DocumentsCompanion.insert(
                id: id,
                fiscalYearId: fiscalYearId,
                documentNumber: documentNumber,
                accountingDocumentNumber: accountingDocumentNumber,
                documentDate: documentDate,
                personId: personId,
                accountId: accountId,
                totalAmount: totalAmount,
                description: description,
                personName: personName,
                nationalId: nationalId,
                bankName: bankName,
                accountNumber: accountNumber,
                shebaNumber: shebaNumber,
                paymentTrackingCode: paymentTrackingCode,
                paymentDate: paymentDate,
                paymentNotes: paymentNotes,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DocumentsTable, Document>(table),
                  $$DocumentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                fiscalYearId = false,
                personId = false,
                accountId = false,
                documentItemsRefs = false,
                documentSignaturesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (documentItemsRefs) db.documentItems,
                    if (documentSignaturesRefs) db.documentSignatures,
                  ],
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
                        if (fiscalYearId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.fiscalYearId,
                            referencedTable: $$DocumentsTableReferences
                                ._fiscalYearIdTable(db),
                            referencedColumn: $$DocumentsTableReferences
                                ._fiscalYearIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (personId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.personId,
                            referencedTable: $$DocumentsTableReferences
                                ._personIdTable(db),
                            referencedColumn: $$DocumentsTableReferences
                                ._personIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (accountId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.accountId,
                            referencedTable: $$DocumentsTableReferences
                                ._accountIdTable(db),
                            referencedColumn: $$DocumentsTableReferences
                                ._accountIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (documentItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          Document,
                          $DocumentsTable,
                          DocumentItem,
                          $DocumentItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$DocumentsTableReferences
                              ._documentItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DocumentsTableReferences(
                                db,
                                table,
                                p0,
                              ).documentItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'document_id',
                          typedResults: items,
                        ),
                      if (documentSignaturesRefs)
                        await $_getPrefetchedDataByColumns<
                          Document,
                          $DocumentsTable,
                          DocumentSignature,
                          $DocumentSignaturesTable
                        >(
                          currentTable: table,
                          referencedTable: $$DocumentsTableReferences
                              ._documentSignaturesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DocumentsTableReferences(
                                db,
                                table,
                                p0,
                              ).documentSignaturesRefs,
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
      _$AppDatabase,
      $DocumentsTable,
      Document,
      $$DocumentsTableFilterComposer,
      $$DocumentsTableOrderingComposer,
      $$DocumentsTableAnnotationComposer,
      $$DocumentsTableCreateCompanionBuilder,
      $$DocumentsTableUpdateCompanionBuilder,
      (Document, $$DocumentsTableReferences),
      Document,
      PrefetchHooks Function({
        bool fiscalYearId,
        bool personId,
        bool accountId,
        bool documentItemsRefs,
        bool documentSignaturesRefs,
      })
    >;
typedef $$DocumentItemsTableCreateCompanionBuilder =
    DocumentItemsCompanion Function({
      Value<int> id,
      required int documentId,
      required int projectId,
      required int resourceId,
      required int faslId,
      required int paymentTypeId,
      Value<int?> workItemId,
      Value<String?> workItemTitle,
      Value<String?> workDescription,
      Value<double?> workTotalAmount,
      Value<double?> workPaidBeforeAmount,
      required double amount,
      Value<String?> description,
    });
typedef $$DocumentItemsTableUpdateCompanionBuilder =
    DocumentItemsCompanion Function({
      Value<int> id,
      Value<int> documentId,
      Value<int> projectId,
      Value<int> resourceId,
      Value<int> faslId,
      Value<int> paymentTypeId,
      Value<int?> workItemId,
      Value<String?> workItemTitle,
      Value<String?> workDescription,
      Value<double?> workTotalAmount,
      Value<double?> workPaidBeforeAmount,
      Value<double> amount,
      Value<String?> description,
    });

final class $$DocumentItemsTableReferences
    extends BaseReferences<_$AppDatabase, $DocumentItemsTable, DocumentItem> {
  $$DocumentItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $DocumentsTable _documentIdTable(_$AppDatabase db) =>
      db.documents.createAlias('document_items__document_id__documents__id');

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

  static $ProjectsTable _projectIdTable(_$AppDatabase db) =>
      db.projects.createAlias('document_items__project_id__projects__id');

  $$ProjectsTableProcessedTableManager get projectId {
    final $_column = $_itemColumn<int>('project_id')!;

    final manager = $$ProjectsTableTableManager(
      $_db,
      $_db.projects,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_projectIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ResourcesTable _resourceIdTable(_$AppDatabase db) =>
      db.resources.createAlias('document_items__resource_id__resources__id');

  $$ResourcesTableProcessedTableManager get resourceId {
    final $_column = $_itemColumn<int>('resource_id')!;

    final manager = $$ResourcesTableTableManager(
      $_db,
      $_db.resources,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_resourceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $FaslsTable _faslIdTable(_$AppDatabase db) =>
      db.fasls.createAlias('document_items__fasl_id__fasls__id');

  $$FaslsTableProcessedTableManager get faslId {
    final $_column = $_itemColumn<int>('fasl_id')!;

    final manager = $$FaslsTableTableManager(
      $_db,
      $_db.fasls,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_faslIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PaymentTypesTable _paymentTypeIdTable(_$AppDatabase db) => db
      .paymentTypes
      .createAlias('document_items__payment_type_id__payment_types__id');

  $$PaymentTypesTableProcessedTableManager get paymentTypeId {
    final $_column = $_itemColumn<int>('payment_type_id')!;

    final manager = $$PaymentTypesTableTableManager(
      $_db,
      $_db.paymentTypes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_paymentTypeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $WorkItemsTable _workItemIdTable(_$AppDatabase db) =>
      db.workItems.createAlias('document_items__work_item_id__work_items__id');

  $$WorkItemsTableProcessedTableManager? get workItemId {
    final $_column = $_itemColumn<int>('work_item_id');
    if ($_column == null) return null;
    final manager = $$WorkItemsTableTableManager(
      $_db,
      $_db.workItems,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workItemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DocumentItemsTableFilterComposer
    extends Composer<_$AppDatabase, $DocumentItemsTable> {
  $$DocumentItemsTableFilterComposer({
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

  ColumnFilters<String> get workItemTitle => $composableBuilder(
    column: $table.workItemTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get workDescription => $composableBuilder(
    column: $table.workDescription,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get workTotalAmount => $composableBuilder(
    column: $table.workTotalAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get workPaidBeforeAmount => $composableBuilder(
    column: $table.workPaidBeforeAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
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

  $$ProjectsTableFilterComposer get projectId {
    final $$ProjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableFilterComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ResourcesTableFilterComposer get resourceId {
    final $$ResourcesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.resourceId,
      referencedTable: $db.resources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ResourcesTableFilterComposer(
            $db: $db,
            $table: $db.resources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FaslsTableFilterComposer get faslId {
    final $$FaslsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.faslId,
      referencedTable: $db.fasls,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FaslsTableFilterComposer(
            $db: $db,
            $table: $db.fasls,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PaymentTypesTableFilterComposer get paymentTypeId {
    final $$PaymentTypesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.paymentTypeId,
      referencedTable: $db.paymentTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentTypesTableFilterComposer(
            $db: $db,
            $table: $db.paymentTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WorkItemsTableFilterComposer get workItemId {
    final $$WorkItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workItemId,
      referencedTable: $db.workItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkItemsTableFilterComposer(
            $db: $db,
            $table: $db.workItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DocumentItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $DocumentItemsTable> {
  $$DocumentItemsTableOrderingComposer({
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

  ColumnOrderings<String> get workItemTitle => $composableBuilder(
    column: $table.workItemTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get workDescription => $composableBuilder(
    column: $table.workDescription,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get workTotalAmount => $composableBuilder(
    column: $table.workTotalAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get workPaidBeforeAmount => $composableBuilder(
    column: $table.workPaidBeforeAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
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

  $$ProjectsTableOrderingComposer get projectId {
    final $$ProjectsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableOrderingComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ResourcesTableOrderingComposer get resourceId {
    final $$ResourcesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.resourceId,
      referencedTable: $db.resources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ResourcesTableOrderingComposer(
            $db: $db,
            $table: $db.resources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FaslsTableOrderingComposer get faslId {
    final $$FaslsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.faslId,
      referencedTable: $db.fasls,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FaslsTableOrderingComposer(
            $db: $db,
            $table: $db.fasls,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PaymentTypesTableOrderingComposer get paymentTypeId {
    final $$PaymentTypesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.paymentTypeId,
      referencedTable: $db.paymentTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentTypesTableOrderingComposer(
            $db: $db,
            $table: $db.paymentTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WorkItemsTableOrderingComposer get workItemId {
    final $$WorkItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workItemId,
      referencedTable: $db.workItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkItemsTableOrderingComposer(
            $db: $db,
            $table: $db.workItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DocumentItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DocumentItemsTable> {
  $$DocumentItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get workItemTitle => $composableBuilder(
    column: $table.workItemTitle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get workDescription => $composableBuilder(
    column: $table.workDescription,
    builder: (column) => column,
  );

  GeneratedColumn<double> get workTotalAmount => $composableBuilder(
    column: $table.workTotalAmount,
    builder: (column) => column,
  );

  GeneratedColumn<double> get workPaidBeforeAmount => $composableBuilder(
    column: $table.workPaidBeforeAmount,
    builder: (column) => column,
  );

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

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

  $$ProjectsTableAnnotationComposer get projectId {
    final $$ProjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ResourcesTableAnnotationComposer get resourceId {
    final $$ResourcesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.resourceId,
      referencedTable: $db.resources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ResourcesTableAnnotationComposer(
            $db: $db,
            $table: $db.resources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FaslsTableAnnotationComposer get faslId {
    final $$FaslsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.faslId,
      referencedTable: $db.fasls,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FaslsTableAnnotationComposer(
            $db: $db,
            $table: $db.fasls,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PaymentTypesTableAnnotationComposer get paymentTypeId {
    final $$PaymentTypesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.paymentTypeId,
      referencedTable: $db.paymentTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentTypesTableAnnotationComposer(
            $db: $db,
            $table: $db.paymentTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WorkItemsTableAnnotationComposer get workItemId {
    final $$WorkItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workItemId,
      referencedTable: $db.workItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.workItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DocumentItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DocumentItemsTable,
          DocumentItem,
          $$DocumentItemsTableFilterComposer,
          $$DocumentItemsTableOrderingComposer,
          $$DocumentItemsTableAnnotationComposer,
          $$DocumentItemsTableCreateCompanionBuilder,
          $$DocumentItemsTableUpdateCompanionBuilder,
          (DocumentItem, $$DocumentItemsTableReferences),
          DocumentItem,
          PrefetchHooks Function({
            bool documentId,
            bool projectId,
            bool resourceId,
            bool faslId,
            bool paymentTypeId,
            bool workItemId,
          })
        > {
  $$DocumentItemsTableTableManager(_$AppDatabase db, $DocumentItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DocumentItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DocumentItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DocumentItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> documentId = const Value.absent(),
                Value<int> projectId = const Value.absent(),
                Value<int> resourceId = const Value.absent(),
                Value<int> faslId = const Value.absent(),
                Value<int> paymentTypeId = const Value.absent(),
                Value<int?> workItemId = const Value.absent(),
                Value<String?> workItemTitle = const Value.absent(),
                Value<String?> workDescription = const Value.absent(),
                Value<double?> workTotalAmount = const Value.absent(),
                Value<double?> workPaidBeforeAmount = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<String?> description = const Value.absent(),
              }) => DocumentItemsCompanion(
                id: id,
                documentId: documentId,
                projectId: projectId,
                resourceId: resourceId,
                faslId: faslId,
                paymentTypeId: paymentTypeId,
                workItemId: workItemId,
                workItemTitle: workItemTitle,
                workDescription: workDescription,
                workTotalAmount: workTotalAmount,
                workPaidBeforeAmount: workPaidBeforeAmount,
                amount: amount,
                description: description,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int documentId,
                required int projectId,
                required int resourceId,
                required int faslId,
                required int paymentTypeId,
                Value<int?> workItemId = const Value.absent(),
                Value<String?> workItemTitle = const Value.absent(),
                Value<String?> workDescription = const Value.absent(),
                Value<double?> workTotalAmount = const Value.absent(),
                Value<double?> workPaidBeforeAmount = const Value.absent(),
                required double amount,
                Value<String?> description = const Value.absent(),
              }) => DocumentItemsCompanion.insert(
                id: id,
                documentId: documentId,
                projectId: projectId,
                resourceId: resourceId,
                faslId: faslId,
                paymentTypeId: paymentTypeId,
                workItemId: workItemId,
                workItemTitle: workItemTitle,
                workDescription: workDescription,
                workTotalAmount: workTotalAmount,
                workPaidBeforeAmount: workPaidBeforeAmount,
                amount: amount,
                description: description,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DocumentItemsTable, DocumentItem>(table),
                  $$DocumentItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                documentId = false,
                projectId = false,
                resourceId = false,
                faslId = false,
                paymentTypeId = false,
                workItemId = false,
              }) {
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
                            referencedTable: $$DocumentItemsTableReferences
                                ._documentIdTable(db),
                            referencedColumn: $$DocumentItemsTableReferences
                                ._documentIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (projectId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.projectId,
                            referencedTable: $$DocumentItemsTableReferences
                                ._projectIdTable(db),
                            referencedColumn: $$DocumentItemsTableReferences
                                ._projectIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (resourceId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.resourceId,
                            referencedTable: $$DocumentItemsTableReferences
                                ._resourceIdTable(db),
                            referencedColumn: $$DocumentItemsTableReferences
                                ._resourceIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (faslId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.faslId,
                            referencedTable: $$DocumentItemsTableReferences
                                ._faslIdTable(db),
                            referencedColumn: $$DocumentItemsTableReferences
                                ._faslIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (paymentTypeId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.paymentTypeId,
                            referencedTable: $$DocumentItemsTableReferences
                                ._paymentTypeIdTable(db),
                            referencedColumn: $$DocumentItemsTableReferences
                                ._paymentTypeIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (workItemId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.workItemId,
                            referencedTable: $$DocumentItemsTableReferences
                                ._workItemIdTable(db),
                            referencedColumn: $$DocumentItemsTableReferences
                                ._workItemIdTable(db)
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

typedef $$DocumentItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DocumentItemsTable,
      DocumentItem,
      $$DocumentItemsTableFilterComposer,
      $$DocumentItemsTableOrderingComposer,
      $$DocumentItemsTableAnnotationComposer,
      $$DocumentItemsTableCreateCompanionBuilder,
      $$DocumentItemsTableUpdateCompanionBuilder,
      (DocumentItem, $$DocumentItemsTableReferences),
      DocumentItem,
      PrefetchHooks Function({
        bool documentId,
        bool projectId,
        bool resourceId,
        bool faslId,
        bool paymentTypeId,
        bool workItemId,
      })
    >;
typedef $$DocumentSignaturesTableCreateCompanionBuilder =
    DocumentSignaturesCompanion Function({
      Value<int> id,
      required int documentId,
      Value<int?> roleId,
      Value<int?> signerId,
      required String pageKey,
      required int roleNumber,
      required String roleTitle,
      required String signerName,
    });
typedef $$DocumentSignaturesTableUpdateCompanionBuilder =
    DocumentSignaturesCompanion Function({
      Value<int> id,
      Value<int> documentId,
      Value<int?> roleId,
      Value<int?> signerId,
      Value<String> pageKey,
      Value<int> roleNumber,
      Value<String> roleTitle,
      Value<String> signerName,
    });

final class $$DocumentSignaturesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $DocumentSignaturesTable,
          DocumentSignature
        > {
  $$DocumentSignaturesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $DocumentsTable _documentIdTable(_$AppDatabase db) => db.documents
      .createAlias('document_signatures__document_id__documents__id');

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

  static $SignatureRolesTable _roleIdTable(_$AppDatabase db) => db
      .signatureRoles
      .createAlias('document_signatures__role_id__signature_roles__id');

  $$SignatureRolesTableProcessedTableManager? get roleId {
    final $_column = $_itemColumn<int>('role_id');
    if ($_column == null) return null;
    final manager = $$SignatureRolesTableTableManager(
      $_db,
      $_db.signatureRoles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_roleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SignersTable _signerIdTable(_$AppDatabase db) =>
      db.signers.createAlias('document_signatures__signer_id__signers__id');

  $$SignersTableProcessedTableManager? get signerId {
    final $_column = $_itemColumn<int>('signer_id');
    if ($_column == null) return null;
    final manager = $$SignersTableTableManager(
      $_db,
      $_db.signers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_signerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DocumentSignaturesTableFilterComposer
    extends Composer<_$AppDatabase, $DocumentSignaturesTable> {
  $$DocumentSignaturesTableFilterComposer({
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

  ColumnFilters<String> get pageKey => $composableBuilder(
    column: $table.pageKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get roleNumber => $composableBuilder(
    column: $table.roleNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get roleTitle => $composableBuilder(
    column: $table.roleTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get signerName => $composableBuilder(
    column: $table.signerName,
    builder: (column) => ColumnFilters(column),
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

  $$SignatureRolesTableFilterComposer get roleId {
    final $$SignatureRolesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.roleId,
      referencedTable: $db.signatureRoles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SignatureRolesTableFilterComposer(
            $db: $db,
            $table: $db.signatureRoles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SignersTableFilterComposer get signerId {
    final $$SignersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.signerId,
      referencedTable: $db.signers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SignersTableFilterComposer(
            $db: $db,
            $table: $db.signers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DocumentSignaturesTableOrderingComposer
    extends Composer<_$AppDatabase, $DocumentSignaturesTable> {
  $$DocumentSignaturesTableOrderingComposer({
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

  ColumnOrderings<String> get pageKey => $composableBuilder(
    column: $table.pageKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get roleNumber => $composableBuilder(
    column: $table.roleNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get roleTitle => $composableBuilder(
    column: $table.roleTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get signerName => $composableBuilder(
    column: $table.signerName,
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

  $$SignatureRolesTableOrderingComposer get roleId {
    final $$SignatureRolesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.roleId,
      referencedTable: $db.signatureRoles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SignatureRolesTableOrderingComposer(
            $db: $db,
            $table: $db.signatureRoles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SignersTableOrderingComposer get signerId {
    final $$SignersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.signerId,
      referencedTable: $db.signers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SignersTableOrderingComposer(
            $db: $db,
            $table: $db.signers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DocumentSignaturesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DocumentSignaturesTable> {
  $$DocumentSignaturesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get pageKey =>
      $composableBuilder(column: $table.pageKey, builder: (column) => column);

  GeneratedColumn<int> get roleNumber => $composableBuilder(
    column: $table.roleNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get roleTitle =>
      $composableBuilder(column: $table.roleTitle, builder: (column) => column);

  GeneratedColumn<String> get signerName => $composableBuilder(
    column: $table.signerName,
    builder: (column) => column,
  );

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

  $$SignatureRolesTableAnnotationComposer get roleId {
    final $$SignatureRolesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.roleId,
      referencedTable: $db.signatureRoles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SignatureRolesTableAnnotationComposer(
            $db: $db,
            $table: $db.signatureRoles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SignersTableAnnotationComposer get signerId {
    final $$SignersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.signerId,
      referencedTable: $db.signers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SignersTableAnnotationComposer(
            $db: $db,
            $table: $db.signers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DocumentSignaturesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DocumentSignaturesTable,
          DocumentSignature,
          $$DocumentSignaturesTableFilterComposer,
          $$DocumentSignaturesTableOrderingComposer,
          $$DocumentSignaturesTableAnnotationComposer,
          $$DocumentSignaturesTableCreateCompanionBuilder,
          $$DocumentSignaturesTableUpdateCompanionBuilder,
          (DocumentSignature, $$DocumentSignaturesTableReferences),
          DocumentSignature,
          PrefetchHooks Function({bool documentId, bool roleId, bool signerId})
        > {
  $$DocumentSignaturesTableTableManager(
    _$AppDatabase db,
    $DocumentSignaturesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DocumentSignaturesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DocumentSignaturesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DocumentSignaturesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> documentId = const Value.absent(),
                Value<int?> roleId = const Value.absent(),
                Value<int?> signerId = const Value.absent(),
                Value<String> pageKey = const Value.absent(),
                Value<int> roleNumber = const Value.absent(),
                Value<String> roleTitle = const Value.absent(),
                Value<String> signerName = const Value.absent(),
              }) => DocumentSignaturesCompanion(
                id: id,
                documentId: documentId,
                roleId: roleId,
                signerId: signerId,
                pageKey: pageKey,
                roleNumber: roleNumber,
                roleTitle: roleTitle,
                signerName: signerName,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int documentId,
                Value<int?> roleId = const Value.absent(),
                Value<int?> signerId = const Value.absent(),
                required String pageKey,
                required int roleNumber,
                required String roleTitle,
                required String signerName,
              }) => DocumentSignaturesCompanion.insert(
                id: id,
                documentId: documentId,
                roleId: roleId,
                signerId: signerId,
                pageKey: pageKey,
                roleNumber: roleNumber,
                roleTitle: roleTitle,
                signerName: signerName,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DocumentSignaturesTable, DocumentSignature>(
                    table,
                  ),
                  $$DocumentSignaturesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({documentId = false, roleId = false, signerId = false}) {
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
                            referencedTable: $$DocumentSignaturesTableReferences
                                ._documentIdTable(db),
                            referencedColumn:
                                $$DocumentSignaturesTableReferences
                                    ._documentIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (roleId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.roleId,
                            referencedTable: $$DocumentSignaturesTableReferences
                                ._roleIdTable(db),
                            referencedColumn:
                                $$DocumentSignaturesTableReferences
                                    ._roleIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (signerId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.signerId,
                            referencedTable: $$DocumentSignaturesTableReferences
                                ._signerIdTable(db),
                            referencedColumn:
                                $$DocumentSignaturesTableReferences
                                    ._signerIdTable(db)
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

typedef $$DocumentSignaturesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DocumentSignaturesTable,
      DocumentSignature,
      $$DocumentSignaturesTableFilterComposer,
      $$DocumentSignaturesTableOrderingComposer,
      $$DocumentSignaturesTableAnnotationComposer,
      $$DocumentSignaturesTableCreateCompanionBuilder,
      $$DocumentSignaturesTableUpdateCompanionBuilder,
      (DocumentSignature, $$DocumentSignaturesTableReferences),
      DocumentSignature,
      PrefetchHooks Function({bool documentId, bool roleId, bool signerId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$FiscalYearsTableTableManager get fiscalYears =>
      $$FiscalYearsTableTableManager(_db, _db.fiscalYears);
  $$DesignsTableTableManager get designs =>
      $$DesignsTableTableManager(_db, _db.designs);
  $$ProjectsTableTableManager get projects =>
      $$ProjectsTableTableManager(_db, _db.projects);
  $$ResourcesTableTableManager get resources =>
      $$ResourcesTableTableManager(_db, _db.resources);
  $$FaslsTableTableManager get fasls =>
      $$FaslsTableTableManager(_db, _db.fasls);
  $$PaymentTypesTableTableManager get paymentTypes =>
      $$PaymentTypesTableTableManager(_db, _db.paymentTypes);
  $$AllocationsTableTableManager get allocations =>
      $$AllocationsTableTableManager(_db, _db.allocations);
  $$PersonsTableTableManager get persons =>
      $$PersonsTableTableManager(_db, _db.persons);
  $$AccountsTableTableManager get accounts =>
      $$AccountsTableTableManager(_db, _db.accounts);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$SignersTableTableManager get signers =>
      $$SignersTableTableManager(_db, _db.signers);
  $$SignatureRolesTableTableManager get signatureRoles =>
      $$SignatureRolesTableTableManager(_db, _db.signatureRoles);
  $$RoleSignersTableTableManager get roleSigners =>
      $$RoleSignersTableTableManager(_db, _db.roleSigners);
  $$WorkItemsTableTableManager get workItems =>
      $$WorkItemsTableTableManager(_db, _db.workItems);
  $$DocumentsTableTableManager get documents =>
      $$DocumentsTableTableManager(_db, _db.documents);
  $$DocumentItemsTableTableManager get documentItems =>
      $$DocumentItemsTableTableManager(_db, _db.documentItems);
  $$DocumentSignaturesTableTableManager get documentSignatures =>
      $$DocumentSignaturesTableTableManager(_db, _db.documentSignatures);
}
