import 'dart:io';

import 'package:drift/drift.dart';

import 'app_database.dart';

class BudgetBalance {
  final int projectId;
  final String projectTitle;
  final String? projectShortTitle;
  final int resourceId;
  final String resourceTitle;
  final String? resourceShortTitle;
  final int faslId;
  final String faslTitle;
  final String? faslShortTitle;
  final int paymentTypeId;
  final String paymentTypeTitle;
  final double totalAllocated;
  final double totalConsumed;
  final double remainingBalance;

  BudgetBalance({
    required this.projectId,
    required this.projectTitle,
    this.projectShortTitle,
    required this.resourceId,
    required this.resourceTitle,
    this.resourceShortTitle,
    required this.faslId,
    required this.faslTitle,
    this.faslShortTitle,
    required this.paymentTypeId,
    required this.paymentTypeTitle,
    required this.totalAllocated,
    required this.totalConsumed,
    required this.remainingBalance,
  });

  factory BudgetBalance.fromMap(Map<String, dynamic> map) {
    return BudgetBalance(
      projectId: map['project_id'],
      projectTitle: map['project_title'],
      projectShortTitle: map['project_short_title']?.toString(),
      resourceId: map['resource_id'],
      resourceTitle: map['resource_title'],
      resourceShortTitle: map['resource_short_title']?.toString(),
      faslId: map['fasl_id'],
      faslTitle: map['fasl_title'],
      faslShortTitle: map['fasl_short_title']?.toString(),
      paymentTypeId: map['payment_type_id'],
      paymentTypeTitle: map['payment_type_title'],
      totalAllocated: (map['total_allocated'] as num).toDouble(),
      totalConsumed: (map['total_consumed'] as num).toDouble(),
      remainingBalance: (map['remaining_balance'] as num).toDouble(),
    );
  }
}

class DocumentItemInput {
  int projectId;
  int resourceId;
  int faslId;
  int paymentTypeId;
  int? workItemId;
  double amount;
  String description;

  DocumentItemInput({
    required this.projectId,
    required this.resourceId,
    required this.faslId,
    required this.paymentTypeId,
    this.workItemId,
    required this.amount,
    this.description = '',
  });
}

class DriftDatabaseAdapter {
  final AppDatabase _database;

  DriftDatabaseAdapter(this._database);

  List<Variable> _variables(List<Object?> values) {
    return values.map((value) => Variable(value)).toList();
  }

  String _identifier(String value) {
    if (!RegExp(r'^[A-Za-z_][A-Za-z0-9_]*$').hasMatch(value)) {
      throw ArgumentError.value(value, 'identifier', 'Invalid SQL identifier');
    }
    return '"$value"';
  }

  Future<List<Map<String, dynamic>>> query(
    String table, {
    String? where,
    List<Object?>? whereArgs,
    String? orderBy,
    List<String>? columns,
    int? limit,
  }) async {
    final selectedColumns = columns?.map(_identifier).join(', ') ?? '*';
    final sql = StringBuffer(
      'SELECT $selectedColumns FROM ${_identifier(table)}',
    );
    if (where != null) sql.write(' WHERE $where');
    if (orderBy != null) sql.write(' ORDER BY $orderBy');
    if (limit != null) sql.write(' LIMIT $limit');
    return rawQuery(sql.toString(), whereArgs);
  }

  Future<List<Map<String, dynamic>>> rawQuery(
    String sql, [
    List<Object?>? arguments,
  ]) async {
    final rows = await _database
        .customSelect(sql, variables: _variables(arguments ?? const []))
        .get();
    return rows.map((row) => Map<String, dynamic>.from(row.data)).toList();
  }

  Future<int> insert(String table, Map<String, Object?> values) {
    if (values.isEmpty) {
      throw ArgumentError.value(values, 'values', 'Cannot insert an empty row');
    }
    final columns = values.keys.map(_identifier).join(', ');
    final placeholders = List.filled(values.length, '?').join(', ');
    return _database.customInsert(
      'INSERT INTO ${_identifier(table)} ($columns) VALUES ($placeholders)',
      variables: _variables(values.values.toList()),
    );
  }

  Future<int> update(
    String table,
    Map<String, Object?> values, {
    String? where,
    List<Object?>? whereArgs,
  }) {
    if (values.isEmpty) {
      throw ArgumentError.value(values, 'values', 'Cannot update an empty row');
    }
    final assignments = values.keys.map(
      (column) => '${_identifier(column)} = ?',
    );
    final sql = StringBuffer(
      'UPDATE ${_identifier(table)} SET ${assignments.join(', ')}',
    );
    if (where != null) sql.write(' WHERE $where');
    return _database.customUpdate(
      sql.toString(),
      variables: [
        ..._variables(values.values.toList()),
        ..._variables(whereArgs ?? const []),
      ],
      updates: const {},
    );
  }

  Future<int> delete(String table, {String? where, List<Object?>? whereArgs}) {
    final sql = StringBuffer('DELETE FROM ${_identifier(table)}');
    if (where != null) sql.write(' WHERE $where');
    return _database.customUpdate(
      sql.toString(),
      variables: _variables(whereArgs ?? const []),
      updates: const {},
    );
  }

  Future<T> transaction<T>(
    Future<T> Function(DriftDatabaseAdapter transaction) action,
  ) {
    return _database.transaction(() => action(this));
  }
}

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();

  static const defaultAppSettings = <String, String>{
    'pdf.paper_size': 'a4',
    'backup.open_folder_after_export': 'false',
    'backup.share_file': 'false',
    'finance.service_auto_vat': 'false',
    'finance.service_vat_rate': '10',
    'finance.purchase_auto_vat': 'false',
    'finance.purchase_vat_rate': '10',
    'pdf.report.heading.font': 'vazirmatn',
    'pdf.report.heading.size': '16',
    'pdf.report.table.header.font': 'vazirmatn',
    'pdf.report.table.header.size': '8',
    'pdf.report.table.body.font': 'vazirmatn',
    'pdf.report.table.body.size': '8',
    'pdf.report.summary.font': 'vazirmatn',
    'pdf.report.summary.size': '10',
    'date_picker.header.font': 'vazirmatn',
    'date_picker.header.size': '20',
    'date_picker.weekday.font': 'vazirmatn',
    'date_picker.weekday.size': '12',
    'date_picker.day.font': 'vazirmatn',
    'date_picker.day.size': '14',
    'date_picker.year.font': 'vazirmatn',
    'date_picker.year.size': '14',
    'pdf.cover.addressee': 'مدیر محترم امور مالی',
    'pdf.cover.greeting': 'سلام علیکم',
    'pdf.cover.letter': 'احتراماً، پیوست مدارک مربوط به خدمات/خرید زیر جهت صدور سند و پرداخت ارسال می‌گردد.',
    'pdf.cover.document_heading': 'بسمه تعالی',
    'pdf.cover.person_heading': 'مشخصات ذینفع و حساب مقصد',
    'pdf.cover.description_heading': 'شرح سند',
    'pdf.cover.signature_caption': 'نام و امضا',
    'pdf.cover.signature_table': 'true',
    'pdf.cover.fiscal_year_label': 'سال مالی',
    'pdf.cover.document_number_label': 'شماره سند',
    'pdf.cover.document_date_label': 'تاریخ',
    'pdf.cover.amount_label': 'مبلغ سند (ریال)',
    'pdf.cover.budget.row': 'ردیف',
    'pdf.cover.budget.design.code': 'کد طرح',
    'pdf.cover.budget.design.title': 'عنوان طرح',
    'pdf.cover.budget.project': 'پروژه',
    'pdf.cover.budget.fasl_resource': 'فصل / منبع',
    'pdf.cover.budget.payment_type': 'نوع پرداخت',
    'pdf.cover.budget.amount': 'مبلغ (ریال)',
    'pdf.cover.person_name_label': 'نام شخص/شرکت',
    'pdf.cover.national_id_label': 'کد/شناسه ملی',
    'pdf.cover.bank_label': 'بانک',
    'pdf.cover.account_label': 'شماره حساب',
    'pdf.cover.sheba_label': 'شماره شبا',
    'pdf.estimate.heading': 'برآورد و صورت‌وضعیت پرداخت',
    'pdf.estimate.document_heading': 'بسمه تعالی',
    'pdf.estimate.addressee': 'مدیر محترم امور مالی',
    'pdf.estimate.greeting': 'سلام علیکم',
    'pdf.estimate.deputy_addressee': 'معاون محترم امور مالی',
    'pdf.estimate.deputy_greeting': 'سلام علیکم',
    'pdf.estimate.unit_letter':
        'مدیر محترم، برآورد خدمات/خرید فوق جهت بررسی و تأیید ارسال می‌گردد.',
    'pdf.estimate.deputy_letter':
        'معاون محترم، خواهشمند است دستور پرداخت صادر فرمایید.',
    'pdf.estimate.signature_caption': 'نام و امضا',
    'pdf.estimate.document_number_label': 'شماره سند',
    'pdf.estimate.document_date_label': 'تاریخ',
    'pdf.estimate.person_label': 'ذینفع',
    'pdf.estimate.description_label': 'شرح',
    'pdf.estimate.empty_description': 'پرداخت بابت خدمات/خریدهای مندرج در جدول',
    'pdf.estimate.budget.row': 'ردیف',
    'pdf.estimate.budget.work': 'خدمات/خرید',
    'pdf.estimate.budget.total': 'مبلغ کل',
    'pdf.estimate.budget.previous_payment': 'پرداخت قبلی',
    'pdf.estimate.budget.current_payment': 'پرداخت این سند',
    'pdf.estimate.budget.remaining': 'مانده',
    'pdf.estimate.payment_total_label': 'جمع پرداخت این سند',
    'pdf.cover.document_heading.font': 'vazirmatn',
    'pdf.cover.document_heading.size': '12',
    'pdf.cover.addressee.font': 'vazirmatn',
    'pdf.cover.addressee.size': '10',
    'pdf.cover.greeting.font': 'vazirmatn',
    'pdf.cover.greeting.size': '9',
    'pdf.cover.label.font': 'vazirmatn',
    'pdf.cover.label.size': '8',
    'pdf.cover.value.font': 'vazirmatn',
    'pdf.cover.value.size': '8',
    'pdf.cover.table.header.font': 'vazirmatn',
    'pdf.cover.table.header.size': '7',
    'pdf.cover.table.body.font': 'vazirmatn',
    'pdf.cover.table.body.size': '7',
    'pdf.estimate.document_heading.font': 'vazirmatn',
    'pdf.estimate.document_heading.size': '12',
    'pdf.estimate.heading.font': 'vazirmatn',
    'pdf.estimate.heading.size': '15',
    'pdf.estimate.addressee.font': 'vazirmatn',
    'pdf.estimate.addressee.size': '10',
    'pdf.estimate.greeting.font': 'vazirmatn',
    'pdf.estimate.greeting.size': '9',
    'pdf.estimate.deputy_addressee.font': 'vazirmatn',
    'pdf.estimate.deputy_addressee.size': '10',
    'pdf.estimate.deputy_greeting.font': 'vazirmatn',
    'pdf.estimate.deputy_greeting.size': '9',
    'pdf.estimate.label.font': 'vazirmatn',
    'pdf.estimate.label.size': '8',
    'pdf.estimate.value.font': 'vazirmatn',
    'pdf.estimate.value.size': '8',
    'pdf.estimate.table.header.font': 'vazirmatn',
    'pdf.estimate.table.header.size': '8',
    'pdf.estimate.table.body.font': 'vazirmatn',
    'pdf.estimate.table.body.size': '8',
    'validation.national_id_length': '10',
    'validation.sheba_digit_count': '24',
  };

  AppDatabase? _database;
  DriftDatabaseAdapter? _adapter;
  Future<DriftDatabaseAdapter>? _opening;

  DatabaseService._init();

  DatabaseService.forTesting(AppDatabase database)
    : _database = database,
      _adapter = DriftDatabaseAdapter(database);

  Future<DriftDatabaseAdapter> get database async {
    if (_adapter != null) return _adapter!;
    return _opening ??= _openDatabase();
  }

  Future<DriftDatabaseAdapter> _openDatabase() async {
    final database = AppDatabase();
    try {
      await database.customSelect('SELECT 1').get();
      _database = database;
      return _adapter = DriftDatabaseAdapter(database);
    } catch (_) {
      await database.close();
      _opening = null;
      rethrow;
    }
  }

  Future<List<BudgetBalance>> getAllBudgetBalances() async {
    final db = await database;
    final result = await db.query('budget_balances');
    return result.map((json) => BudgetBalance.fromMap(json)).toList();
  }

  Future<List<Map<String, dynamic>>> getBudgetReportRows() async {
    final db = await database;
    return db.rawQuery('''
      SELECT bb.*,
             p.code AS project_code,
             d.id AS design_id,
             d.title AS design_title,
             d.short_title AS design_short_title,
             d.fiscal_year_id,
             fy.title AS fiscal_year_title
      FROM budget_balances bb
      JOIN projects p ON p.id = bb.project_id
      JOIN designs d ON d.id = p.design_id
      JOIN fiscal_years fy ON fy.id = d.fiscal_year_id
      ORDER BY d.title, d.id, p.title, bb.resource_title,
               bb.fasl_title, bb.payment_type_title
    ''');
  }

  Future<Map<String, List<Map<String, dynamic>>>> getReportFilterData() async {
    final db = await database;
    final designs = await db.rawQuery('''
      SELECT
        d.id AS design_id,
        d.title AS design_title,
        d.short_title AS design_short_title,
        d.fiscal_year_id
      FROM designs d
      ORDER BY d.title, d.id
    ''');
    final projects = await db.rawQuery('''
      SELECT
        p.id AS project_id,
        p.title AS project_title,
        p.short_title AS project_short_title,
        d.id AS design_id,
        d.fiscal_year_id
      FROM projects p
      JOIN designs d ON d.id = p.design_id
      ORDER BY p.title, p.id
    ''');
    final assignments = await db.rawQuery('''
      SELECT DISTINCT
        a.project_id,
        a.resource_id,
        a.fasl_id,
        a.payment_type_id,
        d.id AS design_id,
        d.fiscal_year_id,
        r.title AS resource_title,
        r.short_title AS resource_short_title,
        f.title AS fasl_title,
        f.short_title AS fasl_short_title,
        pt.title AS payment_type_title
      FROM allocations a
      JOIN projects p ON a.project_id = p.id
      JOIN designs d ON p.design_id = d.id
      JOIN resources r ON a.resource_id = r.id
      JOIN fasls f ON a.fasl_id = f.id
      JOIN payment_types pt ON a.payment_type_id = pt.id
    ''');
    return {
      'designs': designs,
      'projects': projects,
      'assignments': assignments,
    };
  }

  Future<List<Map<String, dynamic>>> getWorkItemBudgetLinks() async {
    final db = await database;
    return db.rawQuery('''
      SELECT DISTINCT
        di.work_item_id,
        d.fiscal_year_id,
        di.project_id,
        p.design_id,
        di.resource_id,
        di.fasl_id,
        di.payment_type_id
      FROM document_items di
      JOIN work_items wi ON wi.id = di.work_item_id
      JOIN documents d ON d.id = di.document_id
      JOIN projects p ON p.id = di.project_id
      WHERE di.work_item_id IS NOT NULL
    ''');
  }

  Future<List<Map<String, dynamic>>> getFiscalYears() async {
    final db = await database;
    return db.query('fiscal_years', orderBy: 'id DESC');
  }

  Future<String> getNextDocumentNumber(int fiscalYearId) async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT document_number FROM documents '
      'WHERE fiscal_year_id = ? ORDER BY id DESC LIMIT 1',
      [fiscalYearId],
    );
    if (rows.isEmpty) return '1';
    final current = int.tryParse(
      rows.first['document_number'].toString().replaceAll(
        RegExp(r'[^0-9]'),
        '',
      ),
    );
    return current == null ? '1' : (current + 1).toString();
  }

  Future<List<Map<String, dynamic>>> getPersons() async {
    final db = await database;
    return db.query('persons', orderBy: 'full_name');
  }

  Future<Map<String, String>> getAppSettings() async {
    final db = await database;
    final rows = await db.query('app_settings');
    return {
      ...defaultAppSettings,
      for (final row in rows) row['key'] as String: row['value'] as String,
    };
  }

  Future<void> saveAppSettings(Map<String, String> settings) async {
    final db = await database;
    await db.transaction((transaction) async {
      for (final entry in settings.entries) {
        await transaction._database.customStatement(
          'INSERT INTO app_settings ("key", "value") VALUES (?, ?) '
          'ON CONFLICT("key") DO UPDATE SET "value" = excluded."value"',
          [entry.key, entry.value],
        );
      }
    });
  }

  Future<void> saveAllocation(
    Map<String, Object?> values, {
    int? allocationId,
  }) async {
    final db = await database;
    await db.transaction((transaction) async {
      final isAmendment = values['is_amendment'] == 1;
      if (!isAmendment) {
        final duplicate = await transaction.query(
          'allocations',
          where:
              'project_id = ? AND resource_id = ? AND fasl_id = ? '
              'AND payment_type_id = ? AND is_amendment = 0'
              '${allocationId == null ? '' : ' AND id != ?'}',
          whereArgs: [
            values['project_id'],
            values['resource_id'],
            values['fasl_id'],
            values['payment_type_id'],
            ?allocationId,
          ],
          limit: 1,
        );
        if (duplicate.isNotEmpty) {
          throw StateError(
            'برای این پروژه، منبع، فصل و نوع پرداخت قبلاً تخصیص اولیه ثبت شده است.',
          );
        }
      }

      if (allocationId == null) {
        await transaction.insert('allocations', values);
      } else {
        await transaction.update(
          'allocations',
          values,
          where: 'id = ?',
          whereArgs: [allocationId],
        );
      }
    });
  }

  Future<List<Map<String, dynamic>>> getSigners() async {
    final db = await database;
    return db.query('signers', orderBy: 'full_name');
  }

  Future<List<Map<String, dynamic>>> getSignatureRoles({
    String? pageKey,
  }) async {
    final db = await database;
    final roles = await db.query('signature_roles', orderBy: 'role_number');
    final estimateRoles =
        roles.where((role) => role['page_key'] == 'estimate').toList()..sort(
          (a, b) =>
              (a['role_number'] as int).compareTo(b['role_number'] as int),
        );
    final estimatePositions = <int, int>{
      for (var index = 0; index < estimateRoles.length; index++)
        estimateRoles[index]['role_number'] as int: index + 1,
    };
    final result = <Map<String, dynamic>>[];
    final coverRoles = <int, Map<String, dynamic>>{
      for (final role in roles)
        if (role['page_key'] == 'cover') role['role_number'] as int: role,
    };
    for (final role in roles) {
      final configuredRole = role['page_key'] == 'estimate'
          ? coverRoles[estimatePositions[role['role_number']]] ?? role
          : role;
      final configuredRoleId = configuredRole['id'];
      final unitSignersQuery =
          configuredRole['page_key'] == 'cover' &&
              configuredRole['role_number'] == 1
          ? 'UNION SELECT id, full_name, unit, description FROM signers '
                "WHERE unit IS NOT NULL AND TRIM(unit) != ''"
          : '';
      final signers = await db.rawQuery(
        '''
        SELECT s.id, s.full_name, s.unit, s.description
        FROM role_signers rs
        JOIN signers s ON s.id = rs.signer_id
        WHERE rs.role_id = ?
        $unitSignersQuery
        ORDER BY full_name
        ''',
        [configuredRoleId],
      );
      result.add({
        ...role,
        if (role['page_key'] == 'estimate')
          'last_signer_id': configuredRole['last_signer_id'],
        'signers': signers,
      });
    }
    return pageKey == null
        ? result
        : result.where((role) => role['page_key'] == pageKey).toList();
  }

  Future<int> saveSigner({
    int? signerId,
    required String fullName,
    String unit = '',
    String description = '',
  }) async {
    if (fullName.trim().isEmpty) {
      throw ArgumentError('نام امضاکننده الزامی است.');
    }
    final db = await database;
    if (signerId != null && unit.trim().isEmpty) {
      final workItems = await db.query(
        'work_items',
        where: 'unit_signer_id = ?',
        whereArgs: [signerId],
      );
      if (workItems.isNotEmpty) {
        throw StateError(
          'واحد امضاکننده‌ای که به خدمات/خرید متصل است قابل خالی‌کردن نیست.',
        );
      }
    }
    final values = {
      'full_name': fullName.trim(),
      'unit': unit.trim().isEmpty ? null : unit.trim(),
      'description': description.trim(),
    };
    if (signerId == null) return db.insert('signers', values);
    await db.update('signers', values, where: 'id = ?', whereArgs: [signerId]);
    return signerId;
  }

  Future<void> deleteSigner(int signerId) async {
    final db = await database;
    await db.delete('signers', where: 'id = ?', whereArgs: [signerId]);
  }

  Future<int> saveSignatureRole({
    int? roleId,
    required String pageKey,
    required int roleNumber,
    required String title,
    required bool rememberLastSelection,
  }) async {
    if (!{'cover', 'estimate'}.contains(pageKey) ||
        roleNumber <= 0 ||
        title.trim().isEmpty) {
      throw ArgumentError('صفحه، شماره یکتا و عنوان نقش امضا معتبر نیست.');
    }
    final db = await database;
    final existingRole = roleId == null
        ? <Map<String, dynamic>>[]
        : await db.query(
            'signature_roles',
            where: 'id = ?',
            whereArgs: [roleId],
          );
    if (roleId != null && existingRole.isEmpty) {
      throw StateError('عنوان جایگاه امضا پیدا نشد.');
    }
    if (existingRole.isNotEmpty &&
        existingRole.first['page_key'] == 'estimate' &&
        pageKey != 'estimate') {
      throw ArgumentError('دو جایگاه امضای برآورد باید مستقل باقی بمانند.');
    }
    if (existingRole.isNotEmpty &&
        existingRole.first['page_key'] == 'cover' &&
        existingRole.first['role_number'] == 1 &&
        (pageKey != 'cover' || roleNumber != 1)) {
      throw ArgumentError(
        'جایگاه اول روکش به‌صورت خودکار به واحد بهره‌بردار متصل است.',
      );
    }
    if (pageKey == 'estimate' &&
        (existingRole.isEmpty ||
            existingRole.first['page_key'] != 'estimate')) {
      final estimateRoles = await db.query(
        'signature_roles',
        where: 'page_key = ?',
        whereArgs: ['estimate'],
      );
      if (estimateRoles.length >= 2) {
        throw ArgumentError('صفحه برآورد دقیقاً دو جایگاه امضا دارد.');
      }
    }
    final values = {
      'page_key': pageKey,
      'role_number': roleNumber,
      'title': title.trim(),
      'remember_last_selection': rememberLastSelection ? 1 : 0,
    };
    if (roleId == null) return db.insert('signature_roles', values);
    await db.update(
      'signature_roles',
      values,
      where: 'id = ?',
      whereArgs: [roleId],
    );
    return roleId;
  }

  Future<void> setRoleSigners(int roleId, List<int> signerIds) async {
    final db = await database;
    await db.transaction((transaction) async {
      await transaction.delete(
        'role_signers',
        where: 'role_id = ?',
        whereArgs: [roleId],
      );
      for (final signerId in signerIds.toSet()) {
        await transaction.insert('role_signers', {
          'role_id': roleId,
          'signer_id': signerId,
        });
      }
      final role = await transaction.query(
        'signature_roles',
        where: 'id = ?',
        whereArgs: [roleId],
      );
      if (role.isNotEmpty &&
          role.first['last_signer_id'] != null &&
          !signerIds.contains(role.first['last_signer_id'])) {
        await transaction.update(
          'signature_roles',
          {'last_signer_id': null},
          where: 'id = ?',
          whereArgs: [roleId],
        );
      }
    });
  }

  Future<void> deleteSignatureRole(int roleId) async {
    final db = await database;
    final roles = await db.query(
      'signature_roles',
      where: 'id = ?',
      whereArgs: [roleId],
    );
    if (roles.isEmpty) throw StateError('عنوان جایگاه امضا پیدا نشد.');
    if (roles.first['page_key'] == 'cover' && roles.first['role_number'] == 1) {
      throw StateError(
        'جایگاه اول روکش به واحد بهره‌بردار متصل است و قابل حذف نیست.',
      );
    }
    if (roles.first['page_key'] == 'estimate') {
      throw StateError('دو جایگاه ثابت صفحه برآورد را نمی‌توان حذف کرد.');
    }
    await db.delete('signature_roles', where: 'id = ?', whereArgs: [roleId]);
  }

  Future<List<Map<String, dynamic>>> getWorkItems({
    int? personId,
    bool outstandingOnly = false,
  }) async {
    final db = await database;
    final conditions = <String>[];
    final arguments = <Object?>[];
    if (personId != null) {
      conditions.add('person_id = ?');
      arguments.add(personId);
    }
    if (outstandingOnly) conditions.add('remaining_amount > 0');
    final where = conditions.isEmpty ? '' : 'WHERE ${conditions.join(' AND ')}';
    return db.rawQuery('''
      SELECT * FROM work_item_balances
      $where
      ORDER BY remaining_amount DESC, work_item_id DESC
    ''', arguments);
  }

  Future<int> insertWorkItem({
    required int personId,
    required int fiscalYearId,
    required int unitSignerId,
    required String title,
    required String description,
    required double totalAmount,
    String? detailsJson,
  }) async {
    if (title.trim().isEmpty) {
      throw ArgumentError.value(title, 'title', 'عنوان کار الزامی است.');
    }
    if (!totalAmount.isFinite || totalAmount <= 0) {
      throw ArgumentError.value(
        totalAmount,
        'totalAmount',
        'مبلغ کل باید بیشتر از صفر باشد.',
      );
    }
    final db = await database;
    await _validateUnitSigner(db, unitSignerId);
    return db.insert('work_items', {
      'person_id': personId,
      'fiscal_year_id': fiscalYearId,
      'unit_signer_id': unitSignerId,
      'title': title.trim(),
      'description': description.trim(),
      'details_json': detailsJson,
      'total_amount': totalAmount,
    });
  }

  Future<void> updateWorkItem({
    required int workItemId,
    int? fiscalYearId,
    int? unitSignerId,
    required String title,
    required String description,
    required double totalAmount,
    String? detailsJson,
  }) async {
    if (title.trim().isEmpty || !totalAmount.isFinite || totalAmount <= 0) {
      throw ArgumentError('عنوان و مبلغ کل معتبر الزامی است.');
    }
    final db = await database;
    await db.transaction((transaction) async {
      if (unitSignerId != null) {
        await _validateUnitSigner(transaction, unitSignerId);
      }
      final workItem = await transaction.query(
        'work_item_balances',
        where: 'work_item_id = ?',
        whereArgs: [workItemId],
      );
      if (workItem.isEmpty) throw StateError('خدمات/خرید موردنظر پیدا نشد.');
      final paidAmount = (workItem.first['paid_amount'] as num).toDouble();
      if (totalAmount < paidAmount) {
        throw StateError(
          'مبلغ کل نمی‌تواند از پرداخت‌های ثبت‌شده ($paidAmount) کمتر باشد.',
        );
      }
      await transaction.update(
        'work_items',
        {
          'title': title.trim(),
          'description': description.trim(),
          'details_json': detailsJson,
          'total_amount': totalAmount,
          'fiscal_year_id': ?fiscalYearId,
          'unit_signer_id': ?unitSignerId,
        },
        where: 'id = ?',
        whereArgs: [workItemId],
      );
    });
  }

  Future<void> _validateUnitSigner(
    DriftDatabaseAdapter database,
    int signerId,
  ) async {
    final signers = await database.query(
      'signers',
      where: 'id = ? AND unit IS NOT NULL AND TRIM(unit) != ?',
      whereArgs: [signerId, ''],
    );
    if (signers.isEmpty) {
      throw ArgumentError('امضاکننده باید یک واحد بهره‌بردار داشته باشد.');
    }
  }

  Future<void> deleteWorkItem(int workItemId) async {
    final db = await database;
    await db.transaction((transaction) async {
      final workItem = await transaction.query(
        'work_item_balances',
        where: 'work_item_id = ?',
        whereArgs: [workItemId],
      );
      if (workItem.isEmpty) throw StateError('خدمات/خرید موردنظر پیدا نشد.');
      final paidAmount = (workItem.first['paid_amount'] as num).toDouble();
      if (paidAmount > 0) {
        throw StateError('خدمات/خریدی که پرداخت ثبت‌شده دارد قابل حذف نیست.');
      }
      await transaction.delete(
        'work_items',
        where: 'id = ?',
        whereArgs: [workItemId],
      );
    });
  }

  Future<int> insertDocumentWithValidation({
    required int fiscalYearId,
    required String docNumber,
    String accountingDocumentNumber = '',
    required String docDate,
    required int personId,
    required int accountId,
    required String description,
    required List<DocumentItemInput> items,
    Map<int, int> signerSelections = const {},
    int? documentId,
  }) async {
    if (items.isEmpty) throw Exception('سند باید دست‌کم یک ردیف داشته باشد.');
    final db = await database;

    return db.transaction((transaction) async {
      final duplicateNumbers = await transaction.query(
        'documents',
        where: 'fiscal_year_id = ? AND document_number = ? AND id != ?',
        whereArgs: [fiscalYearId, docNumber.trim(), documentId ?? -1],
      );
      if (duplicateNumbers.isNotEmpty) {
        throw StateError(
          'شماره سند «${docNumber.trim()}» قبلاً در این سال مالی ثبت شده است.',
        );
      }
      if (documentId != null) {
        final existing = await transaction.query(
          'documents',
          where: 'id = ?',
          whereArgs: [documentId],
        );
        if (existing.isEmpty) throw StateError('سند موردنظر پیدا نشد.');
        await transaction.delete(
          'document_items',
          where: 'document_id = ?',
          whereArgs: [documentId],
        );
        await transaction.delete(
          'document_signatures',
          where: 'document_id = ?',
          whereArgs: [documentId],
        );
      }

      final recipient = await transaction.rawQuery(
        '''
        SELECT p.full_name, p.national_id, a.bank_name,
          a.account_number, a.sheba_number
        FROM accounts a
        JOIN persons p ON p.id = a.person_id
        WHERE a.id = ? AND a.person_id = ?
        ''',
        [accountId, personId],
      );
      if (recipient.isEmpty) {
        throw Exception('حساب بانکی انتخاب‌شده متعلق به ذینفع سند نیست.');
      }

      final amountsByWorkItem = <int, double>{};
      final amountsByBudget = <String, double>{};
      final workItemsById = <int, Map<String, dynamic>>{};
      for (final item in items) {
        if (!item.amount.isFinite || item.amount <= 0) {
          throw Exception('مبلغ هر ردیف باید بیشتر از صفر باشد.');
        }

        final workItemId = item.workItemId;
        if (workItemId == null) {
          throw Exception('برای هر ردیف سند باید یک کار یا خرید انتخاب شود.');
        }
        amountsByWorkItem.update(
          workItemId,
          (amount) => amount + item.amount,
          ifAbsent: () => item.amount,
        );

        final budgetKey =
            '${item.projectId}:${item.resourceId}:${item.faslId}:${item.paymentTypeId}';
        amountsByBudget.update(
          budgetKey,
          (amount) => amount + item.amount,
          ifAbsent: () => item.amount,
        );
      }

      for (final entry in amountsByWorkItem.entries) {
        final workItemResult = await transaction.query(
          'work_item_balances',
          where: 'work_item_id = ? AND person_id = ?',
          whereArgs: [entry.key, personId],
        );
        if (workItemResult.isEmpty) {
          throw Exception('کار یا خرید انتخاب‌شده متعلق به ذینفع سند نیست.');
        }
        workItemsById[entry.key] = workItemResult.first;
        final remaining = (workItemResult.first['remaining_amount'] as num)
            .toDouble();
        if (entry.value > remaining) {
          throw Exception(
            'مبلغ پرداختی از مانده خدمات/خرید «${workItemResult.first['title']}» بیشتر است '
            '(مانده: $remaining).',
          );
        }
      }

      final unitSignerIds = workItemsById.values
          .map((workItem) => workItem['unit_signer_id'] as int?)
          .toSet();
      if (unitSignerIds.contains(null) || unitSignerIds.length != 1) {
        throw StateError(
          unitSignerIds.contains(null)
              ? 'برای همه خدمات/خریدهای سند باید واحد بهره‌بردار تعیین شده باشد.'
              : 'خدمات/خریدهای یک سند باید متعلق به یک واحد بهره‌بردار باشند.',
        );
      }
      final unitSignerId = unitSignerIds.single!;

      for (final entry in amountsByBudget.entries) {
        final values = entry.key.split(':').map(int.parse).toList();
        final balanceResult = await transaction.query(
          'budget_balances',
          where: 'project_id = ? AND resource_id = ? AND fasl_id = ? AND payment_type_id = ?',
          whereArgs: values,
        );
        if (balanceResult.isEmpty) {
          throw Exception(
            'برای این ترکیب پروژه/منبع/فصل هیچ تخصیصی ثبت نشده است!',
          );
        }
        final remaining = (balanceResult.first['remaining_balance'] as num)
            .toDouble();
        if (entry.value > remaining) {
          throw Exception(
            'مبلغ ردیف‌ها (${entry.value}) از مانده اعتبار ($remaining) بیشتر است!',
          );
        }
      }

      final totalAmount = items.fold<double>(
        0,
        (sum, item) => sum + item.amount,
      );
      if (!totalAmount.isFinite) {
        throw Exception('جمع مبالغ سند معتبر نیست.');
      }
      final documentValues = {
        'fiscal_year_id': fiscalYearId,
        'document_number': docNumber.trim(),
        'accounting_document_number': accountingDocumentNumber.trim().isEmpty
            ? null
            : accountingDocumentNumber.trim(),
        'document_date': docDate,
        'person_id': personId,
        'account_id': accountId,
        'total_amount': totalAmount,
        'description': description,
        'person_name': recipient.first['full_name'],
        'national_id': recipient.first['national_id'],
        'bank_name': recipient.first['bank_name'],
        'account_number': recipient.first['account_number'],
        'sheba_number': recipient.first['sheba_number'],
      };
      final docId = documentId == null
          ? await transaction.insert('documents', documentValues)
          : documentId;
      if (documentId != null) {
        await transaction.update(
          'documents',
          documentValues,
          where: 'id = ?',
          whereArgs: [documentId],
        );
      }

      for (final item in items) {
        final workItem = workItemsById[item.workItemId!]!;
        await transaction.insert('document_items', {
          'document_id': docId,
          'project_id': item.projectId,
          'resource_id': item.resourceId,
          'fasl_id': item.faslId,
          'payment_type_id': item.paymentTypeId,
          'work_item_id': item.workItemId,
          'work_item_title': workItem['title'],
          'work_description': workItem['description'],
          'work_total_amount': workItem['total_amount'],
          'work_paid_before_amount': workItem['paid_amount'],
          'amount': item.amount,
          'description': item.description,
        });
      }
      await _saveDocumentSignatures(
        transaction,
        documentId: docId,
        signerSelections: signerSelections,
        unitSignerId: unitSignerId,
      );
      return docId;
    });
  }

  Future<int> updateDocumentWithValidation({
    required int documentId,
    required int fiscalYearId,
    required String docNumber,
    String accountingDocumentNumber = '',
    required String docDate,
    required int personId,
    required int accountId,
    required String description,
    required List<DocumentItemInput> items,
    Map<int, int> signerSelections = const {},
  }) {
    return insertDocumentWithValidation(
      documentId: documentId,
      fiscalYearId: fiscalYearId,
      docNumber: docNumber,
      accountingDocumentNumber: accountingDocumentNumber,
      docDate: docDate,
      personId: personId,
      accountId: accountId,
      description: description,
      items: items,
      signerSelections: signerSelections,
    );
  }

  Future<void> _saveDocumentSignatures(
    DriftDatabaseAdapter transaction, {
    required int documentId,
    required Map<int, int> signerSelections,
    required int unitSignerId,
  }) async {
    final roles = await transaction.query(
      'signature_roles',
      orderBy: 'role_number',
    );
    final coverRoles = <int, Map<String, dynamic>>{
      for (final role in roles)
        if (role['page_key'] == 'cover') role['role_number'] as int: role,
    };
    final estimateRoles =
        roles.where((role) => role['page_key'] == 'estimate').toList()..sort(
          (a, b) =>
              (a['role_number'] as int).compareTo(b['role_number'] as int),
        );
    final estimatePositions = <int, int>{
      for (var index = 0; index < estimateRoles.length; index++)
        estimateRoles[index]['role_number'] as int: index + 1,
    };
    for (final role in roles) {
      final roleId = role['id'] as int;
      final selectionRole = role['page_key'] == 'estimate'
          ? coverRoles[estimatePositions[role['role_number']]] ?? role
          : role;
      final selectionRoleId = selectionRole['id'] as int;
      final configuredSigners = await transaction.query(
        'role_signers',
        where: 'role_id = ?',
        whereArgs: [selectionRoleId],
      );
      final allowedSignerIds = configuredSigners
          .map((row) => row['signer_id'] as int)
          .toSet();
      final isUnitManagerRole =
          selectionRole['page_key'] == 'cover' &&
          selectionRole['role_number'] == 1;
      var selectedSignerId = isUnitManagerRole
          ? unitSignerId
          : signerSelections[selectionRoleId];
      if (selectedSignerId == null &&
          !isUnitManagerRole &&
          selectionRole['remember_last_selection'] == 1 &&
          selectionRole['last_signer_id'] != null &&
          allowedSignerIds.contains(selectionRole['last_signer_id'])) {
        selectedSignerId = selectionRole['last_signer_id'] as int;
      }
      if (!isUnitManagerRole &&
          allowedSignerIds.isNotEmpty &&
          (selectedSignerId == null ||
              !allowedSignerIds.contains(selectedSignerId))) {
        throw StateError(
          'برای عنوان «${role['title']}» امضاکننده را انتخاب کنید.',
        );
      }
      final signer = selectedSignerId == null
          ? <Map<String, dynamic>>[]
          : await transaction.query(
              'signers',
              where: 'id = ?',
              whereArgs: [selectedSignerId],
            );
      final signerName = signer.isEmpty
          ? ''
          : signer.first['full_name'].toString();
      if (isUnitManagerRole &&
          (signer.isEmpty ||
              (signer.first['unit']?.toString().trim() ?? '').isEmpty)) {
        throw StateError(
          'امضاکنندهٔ واحد بهره‌بردار دیگر برای این خدمات/خرید معتبر نیست.',
        );
      }
      await transaction.insert('document_signatures', {
        'document_id': documentId,
        'role_id': roleId,
        'signer_id': selectedSignerId,
        'page_key': role['page_key'],
        'role_number': role['role_number'],
        'role_title': role['title'],
        'signer_name': signerName,
      });
      if (!isUnitManagerRole &&
          selectedSignerId != null &&
          selectionRole['remember_last_selection'] == 1) {
        await transaction.update(
          'signature_roles',
          {'last_signer_id': selectedSignerId},
          where: 'id = ?',
          whereArgs: [selectionRoleId],
        );
      }
    }
  }

  Future<void> updateDocumentPaymentDetails({
    required int documentId,
    required String trackingCode,
    required String paymentDate,
    required String notes,
  }) async {
    final db = await database;
    final updated = await db.update(
      'documents',
      {
        'payment_tracking_code': trackingCode.trim(),
        'payment_date': paymentDate.trim(),
        'payment_notes': notes.trim(),
      },
      where: 'id = ?',
      whereArgs: [documentId],
    );
    if (updated != 1) throw StateError('سند موردنظر پیدا نشد.');
  }

  Future<void> deleteDocument(int documentId) async {
    final db = await database;
    final deleted = await db.delete(
      'documents',
      where: 'id = ?',
      whereArgs: [documentId],
    );
    if (deleted != 1) throw StateError('سند موردنظر پیدا نشد.');
  }

  Future<List<Map<String, dynamic>>> getAccountsByPerson(int personId) async {
    final db = await database;
    return db.query('accounts', where: 'person_id = ?', whereArgs: [personId]);
  }

  Future<List<Map<String, dynamic>>> getDocuments() async {
    final db = await database;
    final documents = await db.rawQuery('''
      SELECT d.*, fy.title AS fiscal_year_title,
        COALESCE(d.person_name, p.full_name) AS person_name,
        COALESCE(d.national_id, p.national_id) AS national_id,
        COALESCE(d.bank_name, a.bank_name) AS bank_name,
        COALESCE(d.account_number, a.account_number) AS account_number,
        COALESCE(d.sheba_number, a.sheba_number) AS sheba_number,
        COALESCE((
          SELECT GROUP_CONCAT(
            COALESCE(di.work_item_title, wi.title, '') || ' ' ||
            COALESCE(di.work_description, wi.description, '') || ' ' ||
            COALESCE(wi.details_json, '') || ' ' ||
            COALESCE(s.unit, '') || ' ' || COALESCE(s.full_name, ''),
            ' '
          )
          FROM document_items di
          LEFT JOIN work_items wi ON wi.id = di.work_item_id
          LEFT JOIN signers s ON s.id = wi.unit_signer_id
          WHERE di.document_id = d.id
        ), '') AS item_search_text
      FROM documents d
      JOIN fiscal_years fy ON fy.id = d.fiscal_year_id
      JOIN persons p ON p.id = d.person_id
      JOIN accounts a ON a.id = d.account_id
      ORDER BY d.id DESC
    ''');
    if (documents.isEmpty) return documents;

    final linkedWorkItems = await db.rawQuery('''
      SELECT DISTINCT di.document_id, wi.id AS work_item_id, wi.title,
             wi.details_json, wi.unit_signer_id, s.unit AS operating_unit,
             s.full_name AS unit_manager_name, di.project_id,
             p.title AS project_title,
             p.design_id, designs.title AS design_title,
             designs.short_title AS design_short_title
      FROM document_items di
      JOIN work_items wi ON wi.id = di.work_item_id
      LEFT JOIN signers s ON s.id = wi.unit_signer_id
      LEFT JOIN projects p ON p.id = di.project_id
      LEFT JOIN designs ON designs.id = p.design_id
      WHERE di.document_id IN (SELECT id FROM documents)
    ''');
    final workItemsByDocument = <int, List<Map<String, dynamic>>>{};
    for (final workItem in linkedWorkItems) {
      final documentId = workItem['document_id'] as int;
      workItemsByDocument
          .putIfAbsent(documentId, () => <Map<String, dynamic>>[])
          .add(workItem);
    }
    for (final document in documents) {
      document['related_work_items'] =
          workItemsByDocument[document['id']] ?? <Map<String, dynamic>>[];
    }
    return documents;
  }

  Future<Map<String, dynamic>?> getDocumentForPdf(int documentId) async {
    final db = await database;
    final documents = await db.rawQuery(
      '''
      SELECT d.*, fy.title AS fiscal_year_title,
        COALESCE(d.person_name, p.full_name) AS person_name,
        COALESCE(d.national_id, p.national_id) AS national_id,
        COALESCE(d.bank_name, a.bank_name) AS bank_name,
        COALESCE(d.account_number, a.account_number) AS account_number,
        COALESCE(d.sheba_number, a.sheba_number) AS sheba_number
      FROM documents d
      JOIN fiscal_years fy ON fy.id = d.fiscal_year_id
      JOIN persons p ON p.id = d.person_id
      JOIN accounts a ON a.id = d.account_id
      WHERE d.id = ?
      ''',
      [documentId],
    );
    if (documents.isEmpty) return null;

    final signatures = await db.query(
      'document_signatures',
      where: 'document_id = ?',
      whereArgs: [documentId],
      orderBy: 'role_number',
    );
    final items = await db.rawQuery(
      '''
      SELECT di.*,
        COALESCE(di.work_item_title, wi.title) AS work_item_title,
        COALESCE(di.work_description, wi.description) AS work_description,
        COALESCE(di.work_total_amount, wi.total_amount) AS work_total_amount,
        wi.details_json AS work_item_details_json,
        COALESCE(
          di.work_paid_before_amount,
          (
            SELECT COALESCE(SUM(previous_item.amount), 0)
            FROM document_items previous_item
            JOIN documents previous_document
              ON previous_document.id = previous_item.document_id
            WHERE previous_item.work_item_id = di.work_item_id
              AND previous_document.id < current_document.id
          )
        ) AS work_paid_before_amount,
        d.code AS design_code, d.title AS design_title,
        p.title AS project_title, p.short_title AS project_short_title,
        r.title AS resource_title, r.short_title AS resource_short_title,
        f.title AS fasl_title, f.short_title AS fasl_short_title,
        pt.title AS payment_type_title
      FROM document_items di
      JOIN documents current_document ON current_document.id = di.document_id
      LEFT JOIN work_items wi ON wi.id = di.work_item_id
      JOIN projects p ON p.id = di.project_id
      JOIN designs d ON d.id = p.design_id
      JOIN resources r ON r.id = di.resource_id
      JOIN fasls f ON f.id = di.fasl_id
      JOIN payment_types pt ON pt.id = di.payment_type_id
      WHERE di.document_id = ?
      ORDER BY di.id
      ''',
      [documentId],
    );

    return {
      'document': documents.first,
      'items': items,
      'signatures': signatures,
    };
  }

  Future<String> getDatabaseFilePath() async {
    return AppDatabase.getDatabaseFilePath();
  }

  Future<void> closeDatabase() async {
    final database = _database;
    if (database == null) return;

    try {
      await database.customSelect('PRAGMA wal_checkpoint(TRUNCATE)').get();
    } finally {
      await database.close();
      _database = null;
      _adapter = null;
      _opening = null;
    }
  }

  Future<File> backupDatabaseTo(String destinationFilePath) async {
    final db = await database;
    await db.rawQuery('PRAGMA wal_checkpoint(TRUNCATE)');

    final sourceFile = File(await getDatabaseFilePath());
    if (!await sourceFile.exists()) {
      throw Exception('فایل دیتابیس اصلی پیدا نشد!');
    }

    return sourceFile.copy(destinationFilePath);
  }

  Future<void> restoreDatabaseFrom(String backupFilePath) async {
    final backupFile = File(backupFilePath);
    if (!await backupFile.exists()) {
      throw Exception('فایل پشتیبان انتخاب‌شده وجود ندارد!');
    }

    final headerBytes = await backupFile.openRead(0, 16).first;
    final headerString = String.fromCharCodes(headerBytes);
    if (!headerString.startsWith('SQLite format 3')) {
      throw Exception('فایل انتخاب‌شده یک فایل دیتابیس معتبر نیست!');
    }

    final targetPath = await getDatabaseFilePath();
    await closeDatabase();

    final walFile = File('$targetPath-wal');
    final shmFile = File('$targetPath-shm');
    if (await walFile.exists()) await walFile.delete();
    if (await shmFile.exists()) await shmFile.delete();

    await backupFile.copy(targetPath);
    await database;
  }
}
