import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'schema_sql.dart';

part 'app_database.g.dart';

class FiscalYears extends Table {
  @override
  String get tableName => 'fiscal_years';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  IntColumn get isActive => integer().withDefault(const Constant(1))();
}

class Designs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get fiscalYearId => integer().references(FiscalYears, #id)();
  TextColumn get code => text().nullable()();
  TextColumn get title => text()();
  TextColumn get shortTitle => text().nullable()();
}

class Projects extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get designId => integer().references(Designs, #id)();
  TextColumn get code => text().nullable()();
  TextColumn get title => text()();
  TextColumn get shortTitle => text().nullable()();
  TextColumn get projectType => text().nullable()();
  TextColumn get executionMethod => text().nullable()();
}

class Resources extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get code => text().nullable()();
  TextColumn get title => text()();
  TextColumn get shortTitle => text().nullable()();
}

class Fasls extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get resourceId => integer().nullable().references(Resources, #id)();
  TextColumn get code => text().nullable()();
  TextColumn get title => text()();
  TextColumn get shortTitle => text().nullable()();
}

class PaymentTypes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
}

class Allocations extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get projectId => integer().references(Projects, #id)();
  IntColumn get resourceId => integer().references(Resources, #id)();
  IntColumn get faslId => integer().references(Fasls, #id)();
  IntColumn get paymentTypeId => integer().references(PaymentTypes, #id)();
  TextColumn get allocationDate => text()();
  TextColumn get letterNumber => text().nullable()();
  RealColumn get amount => real()();
  IntColumn get isAmendment => integer().withDefault(const Constant(0))();
  TextColumn get description => text().nullable()();
}

class Persons extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get fullName => text()();
  TextColumn get nationalId => text().nullable()();
  TextColumn get personType => text().nullable()();
  TextColumn get comments => text().nullable()();
}

class Accounts extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get personId =>
      integer().references(Persons, #id, onDelete: KeyAction.cascade)();
  TextColumn get bankName => text()();
  TextColumn get accountNumber => text().nullable()();
  TextColumn get shebaNumber => text()();
  TextColumn get comments => text().nullable()();
}

class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

class Signers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get fullName => text()();
  TextColumn get unit => text().nullable()();
  TextColumn get description => text().nullable()();
}

class SignatureRoles extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get pageKey => text()();
  IntColumn get roleNumber => integer()();
  TextColumn get title => text()();
  IntColumn get rememberLastSelection =>
      integer().withDefault(const Constant(1))();
  IntColumn get lastSignerId =>
      integer().nullable().references(
        Signers,
        #id,
        onDelete: KeyAction.setNull,
      )();
}

class RoleSigners extends Table {
  IntColumn get roleId =>
      integer().references(SignatureRoles, #id, onDelete: KeyAction.cascade)();
  IntColumn get signerId =>
      integer().references(Signers, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column<Object>> get primaryKey => {roleId, signerId};
}

class WorkItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get personId => integer().references(Persons, #id)();
  IntColumn get fiscalYearId => integer().nullable().references(FiscalYears, #id)();
  IntColumn get unitSignerId => integer().nullable().references(Signers, #id)();
  TextColumn get title => text()();
  TextColumn get description => text()();
  TextColumn get detailsJson => text().nullable()();
  RealColumn get totalAmount => real()();
}

class Documents extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get fiscalYearId => integer().references(FiscalYears, #id)();
  TextColumn get documentNumber => text()();
  TextColumn get accountingDocumentNumber => text().nullable()();
  TextColumn get documentDate => text()();
  IntColumn get personId => integer().references(Persons, #id)();
  IntColumn get accountId => integer().references(Accounts, #id)();
  RealColumn get totalAmount => real()();
  TextColumn get description => text().nullable()();
  TextColumn get personName => text().nullable()();
  TextColumn get nationalId => text().nullable()();
  TextColumn get bankName => text().nullable()();
  TextColumn get accountNumber => text().nullable()();
  TextColumn get shebaNumber => text().nullable()();
  TextColumn get paymentTrackingCode => text().nullable()();
  TextColumn get paymentDate => text().nullable()();
  TextColumn get paymentNotes => text().nullable()();
}

class DocumentItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get documentId =>
      integer().references(Documents, #id, onDelete: KeyAction.cascade)();
  IntColumn get projectId => integer().references(Projects, #id)();
  IntColumn get resourceId => integer().references(Resources, #id)();
  IntColumn get faslId => integer().references(Fasls, #id)();
  IntColumn get paymentTypeId => integer().references(PaymentTypes, #id)();
  IntColumn get workItemId => integer().nullable().references(WorkItems, #id)();
  TextColumn get workItemTitle => text().nullable()();
  TextColumn get workDescription => text().nullable()();
  RealColumn get workTotalAmount => real().nullable()();
  RealColumn get workPaidBeforeAmount => real().nullable()();
  RealColumn get amount => real()();
  TextColumn get description => text().nullable()();
}

class DocumentSignatures extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get documentId =>
      integer().references(Documents, #id, onDelete: KeyAction.cascade)();
  IntColumn get roleId =>
      integer().nullable().references(
        SignatureRoles,
        #id,
        onDelete: KeyAction.setNull,
      )();
  IntColumn get signerId =>
      integer().nullable().references(
        Signers,
        #id,
        onDelete: KeyAction.setNull,
      )();
  TextColumn get pageKey => text()();
  IntColumn get roleNumber => integer()();
  TextColumn get roleTitle => text()();
  TextColumn get signerName => text()();
}

@DriftDatabase(
  tables: [
    FiscalYears,
    Designs,
    Projects,
    Resources,
    Fasls,
    PaymentTypes,
    Allocations,
    Persons,
    Accounts,
    AppSettings,
    Signers,
    SignatureRoles,
    RoleSigners,
    WorkItems,
    Documents,
    DocumentItems,
    DocumentSignatures,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  // Keep the original sqflite folders so upgrades continue using existing data.
  static String databaseFilePathFor({
    required TargetPlatform platform,
    required String applicationSupportPath,
    String? documentsPath,
    String? workingDirectory,
  }) {
    if (platform == TargetPlatform.android) {
      return p.join(
        p.dirname(applicationSupportPath),
        'databases',
        'accounting_budget.db',
      );
    }
    if (platform == TargetPlatform.iOS) {
      if (documentsPath == null) throw ArgumentError.notNull('documentsPath');
      return p.join(documentsPath, 'accounting_budget.db');
    }
    if (platform == TargetPlatform.windows ||
        platform == TargetPlatform.linux ||
        platform == TargetPlatform.macOS) {
      if (workingDirectory == null) {
        throw ArgumentError.notNull('workingDirectory');
      }
      return p.absolute(
        p.join(
          workingDirectory,
          '.dart_tool',
          'sqflite_common_ffi',
          'databases',
          'accounting_budget.db',
        ),
      );
    }
    return p.join(applicationSupportPath, 'accounting_budget.db');
  }

  static Future<String> getDatabaseFilePath() async {
    late final String databasePath;
    if (Platform.isAndroid) {
      final supportDirectory = await getApplicationSupportDirectory();
      databasePath = databaseFilePathFor(
        platform: TargetPlatform.android,
        applicationSupportPath: supportDirectory.path,
      );
    } else if (Platform.isIOS) {
      final documentsDirectory = await getApplicationDocumentsDirectory();
      databasePath = databaseFilePathFor(
        platform: TargetPlatform.iOS,
        applicationSupportPath: documentsDirectory.path,
        documentsPath: documentsDirectory.path,
      );
    } else if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      databasePath = databaseFilePathFor(
        platform:
            Platform.isWindows
                ? TargetPlatform.windows
                : Platform.isLinux
                ? TargetPlatform.linux
                : TargetPlatform.macOS,
        applicationSupportPath: Directory.current.path,
        workingDirectory: Directory.current.path,
      );
    } else {
      final supportDirectory = await getApplicationSupportDirectory();
      databasePath = databaseFilePathFor(
        platform: TargetPlatform.fuchsia,
        applicationSupportPath: supportDirectory.path,
      );
    }

    await Directory(p.dirname(databasePath)).create(recursive: true);
    return databasePath;
  }

  @override
  int get schemaVersion => 12;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
      await customStatement(
        'CREATE INDEX document_items_work_item_id '
        'ON document_items (work_item_id)',
      );
      await customStatement(budgetBalancesViewSql);
      await customStatement(workItemBalancesViewSql);
      await _seedDefaultSignatureRoles();
      await customStatement(
        'CREATE UNIQUE INDEX signature_roles_role_number '
        'ON signature_roles (role_number)',
      );
      await customStatement(
        'CREATE INDEX document_signatures_document_id '
        'ON document_signatures (document_id)',
      );
      await _createDocumentNumberTriggers();
      await _createPersonContactsTable();
    },
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await customStatement('DROP VIEW IF EXISTS budget_balances');
        await customStatement('DROP VIEW IF EXISTS work_item_balances');
        await migrator.createTable(workItems);
        await migrator.addColumn(documentItems, documentItems.workItemId);
        await customStatement(
          'CREATE INDEX document_items_work_item_id '
          'ON document_items (work_item_id)',
        );
        await customStatement(budgetBalancesViewSql);
        await customStatement(workItemBalancesViewSql);
      }
      if (from < 3) {
        await migrator.addColumn(documents, documents.personName);
        await migrator.addColumn(documents, documents.nationalId);
        await migrator.addColumn(documents, documents.bankName);
        await migrator.addColumn(documents, documents.accountNumber);
        await migrator.addColumn(documents, documents.shebaNumber);
      }
      if (from < 4) {
        await migrator.addColumn(documentItems, documentItems.workItemTitle);
        await migrator.addColumn(documentItems, documentItems.workDescription);
      }
      if (from < 5) {
        await migrator.addColumn(documentItems, documentItems.workTotalAmount);
        await migrator.addColumn(
          documentItems,
          documentItems.workPaidBeforeAmount,
        );
      }
      if (from < 6) {
        await migrator.addColumn(designs, designs.shortTitle);
        await migrator.addColumn(projects, projects.shortTitle);
        await migrator.addColumn(resources, resources.shortTitle);
        await migrator.addColumn(fasls, fasls.shortTitle);
        await migrator.addColumn(documents, documents.paymentTrackingCode);
        await migrator.addColumn(documents, documents.paymentDate);
        await migrator.addColumn(documents, documents.paymentNotes);
        await migrator.createTable(appSettings);
        await migrator.createTable(signers);
        await migrator.createTable(signatureRoles);
        await migrator.createTable(roleSigners);
        await migrator.createTable(documentSignatures);
        await customStatement('DROP VIEW IF EXISTS budget_balances');
        await customStatement(budgetBalancesViewSql);
        await customStatement(
          'CREATE UNIQUE INDEX signature_roles_role_number '
          'ON signature_roles (role_number)',
        );
        await customStatement(
          'CREATE INDEX document_signatures_document_id '
          'ON document_signatures (document_id)',
        );
        await _seedDefaultSignatureRoles();
      }
      if (from < 7) {
        await _createDocumentNumberTriggers();
      }
      if (from < 8) {
        await _createPersonContactsTable();
      }
      if (from < 9) {
        if (from >= 2) {
          await migrator.addColumn(workItems, workItems.detailsJson);
        }
      }
      if (from < 10) {
        await migrator.addColumn(documents, documents.accountingDocumentNumber);
      }
      if (from >= 2 && from < 11) {
        await migrator.addColumn(workItems, workItems.fiscalYearId);
      }
      if (from >= 6 && from < 12) {
        await migrator.addColumn(signers, signers.unit);
      }
      if (from >= 2 && from < 12) {
        await migrator.addColumn(workItems, workItems.unitSignerId);
      }
      if (from < 12) {
        await customStatement(
          "UPDATE signature_roles SET title = 'مدیر واحد' "
          "WHERE page_key = 'cover' AND role_number = 1 "
          "AND title = 'تنظیم‌کننده'",
        );
        await customStatement('DROP VIEW IF EXISTS work_item_balances');
        await customStatement(workItemBalancesViewSql);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<void> _createPersonContactsTable() async {
    await customStatement('''
      CREATE TABLE IF NOT EXISTS person_contacts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        person_id INTEGER NOT NULL REFERENCES persons(id) ON DELETE CASCADE,
        label TEXT NOT NULL,
        phone_number TEXT NOT NULL
      )
    ''');
    await customStatement(
      'CREATE INDEX IF NOT EXISTS person_contacts_person_id '
      'ON person_contacts (person_id)',
    );
  }

  Future<void> _createDocumentNumberTriggers() async {
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS unique_document_number_on_insert
      BEFORE INSERT ON documents
      WHEN EXISTS (
        SELECT 1 FROM documents
        WHERE fiscal_year_id = NEW.fiscal_year_id
          AND document_number = NEW.document_number
      )
      BEGIN
        SELECT RAISE(ABORT, 'document number already exists in fiscal year');
      END
    ''');
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS unique_document_number_on_update
      BEFORE UPDATE OF fiscal_year_id, document_number ON documents
      WHEN EXISTS (
        SELECT 1 FROM documents
        WHERE fiscal_year_id = NEW.fiscal_year_id
          AND document_number = NEW.document_number
          AND id != OLD.id
      )
      BEGIN
        SELECT RAISE(ABORT, 'document number already exists in fiscal year');
      END
    ''');
  }

  Future<void> _seedDefaultSignatureRoles() async {
    const defaults = [
      ('cover', 1, 'مدیر واحد'),
      ('cover', 2, 'مسئول بودجه'),
      ('cover', 3, 'مدیر واحد'),
      ('cover', 4, 'کارشناس مالی'),
      ('cover', 5, 'مدیر امور مالی'),
      ('cover', 6, 'مقام مجاز'),
      ('estimate', 7, 'مدیر واحد'),
      ('estimate', 8, 'معاون'),
    ];
    for (final (pageKey, roleNumber, title) in defaults) {
      await customStatement(
        'INSERT INTO signature_roles '
        '(page_key, role_number, title) VALUES (?, ?, ?)',
        [pageKey, roleNumber, title],
      );
    }
  }

  static QueryExecutor _openConnection() {
    return LazyDatabase(() async {
      return NativeDatabase.createInBackground(
        File(await getDatabaseFilePath()),
      );
    });
  }
}
