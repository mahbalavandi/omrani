import 'package:flutter/material.dart';
import 'package:tankhah/core/database/database_service.dart';
import 'package:tankhah/core/utils/currency_formatter.dart';
import 'package:tankhah/core/utils/sheba_helper.dart';
import 'package:tankhah/core/widgets/alternating_border_card.dart';
import 'package:tankhah/core/widgets/app_navigation_drawer.dart';

class PersonsAccountsScreen extends StatefulWidget {
  const PersonsAccountsScreen({super.key});

  @override
  State<PersonsAccountsScreen> createState() => _PersonsAccountsScreenState();
}

class _PersonsAccountsScreenState extends State<PersonsAccountsScreen> {
  List<Map<String, dynamic>> _persons = [];
  List<Map<String, dynamic>> _accounts = [];
  List<Map<String, dynamic>> _contacts = [];
  int? _selectedPersonId;
  String _personSearchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadPersons();
  }

  void _showMessage(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
      ),
    );
  }

  Future<void> _loadPersons() async {
    final db = await DatabaseService.instance.database;
    final data = await db.query('persons', orderBy: 'id DESC');
    if (!mounted) return;

    int? nextSelectedId = _selectedPersonId;
    if (data.isEmpty) {
      nextSelectedId = null;
    } else if (nextSelectedId == null ||
        !data.any((p) => p['id'] == nextSelectedId)) {
      nextSelectedId = data.first['id'] as int;
    }

    setState(() {
      _persons = data;
      _selectedPersonId = nextSelectedId;
    });

    if (nextSelectedId != null) {
      await _loadAccounts(nextSelectedId);
    } else {
      setState(() {
        _accounts = [];
        _contacts = [];
      });
    }
  }

  Future<void> refreshData() => _loadPersons();

  Future<void> _loadAccounts(int personId) async {
    final db = await DatabaseService.instance.database;
    final results = await Future.wait([
      db.query(
        'accounts',
        where: 'person_id = ?',
        whereArgs: [personId],
        orderBy: 'id DESC',
      ),
      db.query(
        'person_contacts',
        where: 'person_id = ?',
        whereArgs: [personId],
        orderBy: 'label, id',
      ),
    ]);
    if (!mounted) return;
    setState(() {
      _selectedPersonId = personId;
      _accounts = results[0];
      _contacts = results[1];
    });
  }

  List<Map<String, dynamic>> get _filteredPersons {
    final query = _personSearchQuery.trim().toLowerCase();
    if (query.isEmpty) return _persons;

    return _persons.where((person) {
      return [
        person['full_name'],
        person['person_type'],
        person['national_id'],
      ].any(
        (value) => value?.toString().toLowerCase().contains(query) ?? false,
      );
    }).toList();
  }

  Future<void> _showContactDialog({Map<String, dynamic>? existing}) async {
    final personId = _selectedPersonId;
    if (personId == null) return;
    final label = TextEditingController(
      text: existing?['label']?.toString() ?? '',
    );
    final phone = TextEditingController(
      text: existing?['phone_number']?.toString() ?? '',
    );
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text(
            existing == null ? 'افزودن شماره تماس' : 'ویرایش شماره تماس',
          ),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: label,
                  decoration: const InputDecoration(labelText: 'عنوان شماره'),
                ),
                TextField(
                  controller: phone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'شماره تماس'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('انصراف'),
            ),
            FilledButton(
              onPressed: () async {
                if (label.text.trim().isEmpty || phone.text.trim().isEmpty) {
                  _showMessage('عنوان و شماره تماس الزامی است.', isError: true);
                  return;
                }
                final db = await DatabaseService.instance.database;
                final values = {
                  'person_id': personId,
                  'label': label.text.trim(),
                  'phone_number': phone.text.trim(),
                };
                if (existing == null) {
                  await db.insert('person_contacts', values);
                } else {
                  await db.update(
                    'person_contacts',
                    values,
                    where: 'id = ?',
                    whereArgs: [existing['id']],
                  );
                }
                if (dialogContext.mounted) Navigator.pop(dialogContext);
                await _loadAccounts(personId);
                _showMessage(
                  existing == null
                      ? 'شماره تماس ثبت شد.'
                      : 'شماره تماس ویرایش شد.',
                );
              },
              child: const Text('ذخیره'),
            ),
          ],
        ),
      ),
    );
    label.dispose();
    phone.dispose();
  }

  Future<void> _deleteContact(Map<String, dynamic> contact) async {
    final db = await DatabaseService.instance.database;
    await db.delete(
      'person_contacts',
      where: 'id = ?',
      whereArgs: [contact['id']],
    );
    if (_selectedPersonId != null) await _loadAccounts(_selectedPersonId!);
    _showMessage('شماره تماس حذف شد.');
  }

  Future<void> _showPersonDialog({Map<String, dynamic>? existing}) async {
    final isEdit = existing != null;
    final settings = await DatabaseService.instance.getAppSettings();
    if (!mounted) return;
    final nationalIdLength =
        int.tryParse(settings['validation.national_id_length'] ?? '') ?? 10;
    final nameCtrl = TextEditingController(
      text: existing?['full_name']?.toString() ?? '',
    );
    final nationalIdCtrl = TextEditingController(
      text: existing?['national_id']?.toString() ?? '',
    );
    final commentsCtrl = TextEditingController(
      text: existing?['comments']?.toString() ?? '',
    );
    String personType = existing?['person_type']?.toString() ?? 'حقیقی';
    if (personType != 'حقیقی' && personType != 'حقوقی') {
      personType = 'حقیقی';
    }

    await showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: Text(isEdit ? 'ویرایش شخص' : 'افزودن شخص جدید'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'نام و نام خانوادگی / نام شرکت',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: nationalIdCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'کد ملی / شناسه ملی',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: personType,
                    items: ['حقیقی', 'حقوقی']
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) =>
                        setDialogState(() => personType = v ?? 'حقیقی'),
                    decoration: const InputDecoration(
                      labelText: 'نوع شخص',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: commentsCtrl,
                    decoration: const InputDecoration(
                      labelText: 'توضیحات',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('انصراف'),
              ),
              FilledButton(
                onPressed: () async {
                  if (nameCtrl.text.trim().isEmpty) {
                    _showMessage('نام شخص نمی‌تواند خالی باشد.', isError: true);
                    return;
                  }
                  final nationalId = normalizeDigits(nationalIdCtrl.text)
                      .replaceAll(RegExp(r'\D'), '');
                  if (personType == 'حقیقی' &&
                      nationalId.length != nationalIdLength) {
                    _showMessage(
                      'کد ملی شخص حقیقی باید دقیقاً $nationalIdLength رقم باشد.',
                      isError: true,
                    );
                    return;
                  }
                  final db = await DatabaseService.instance.database;
                  final payload = {
                    'full_name': nameCtrl.text.trim(),
                    'national_id': nationalId,
                    'person_type': personType,
                    'comments': commentsCtrl.text.trim(),
                  };

                  if (isEdit) {
                    await db.update(
                      'persons',
                      payload,
                      where: 'id = ?',
                      whereArgs: [existing['id']],
                    );
                  } else {
                    final newId = await db.insert('persons', payload);
                    _selectedPersonId = newId;
                  }

                  if (ctx.mounted) Navigator.pop(ctx);
                  await _loadPersons();
                  _showMessage(
                    isEdit ? 'اطلاعات شخص ویرایش شد.' : 'شخص جدید ثبت شد.',
                  );
                },
                child: Text(isEdit ? 'ذخیره تغییرات' : 'ذخیره'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _deletePerson(Map<String, dynamic> person) async {
    final id = person['id'] as int;
    final name = person['full_name'].toString();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تأیید حذف شخص'),
          content: Text(
            'آیا از حذف «$name» و حساب‌های مرتبط با او مطمئن هستید؟',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('انصراف'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('حذف'),
            ),
          ],
        ),
      ),
    );

    if (confirmed != true) return;

    try {
      final db = await DatabaseService.instance.database;
      await db.delete('persons', where: 'id = ?', whereArgs: [id]);
      if (_selectedPersonId == id) {
        _selectedPersonId = null;
      }
      await _loadPersons();
      _showMessage('«$name» با موفقیت حذف شد.');
    } catch (e) {
      _showMessage(
        'امکان حذف این شخص وجود ندارد؛ احتمالاً برای او سند مالی یا کار/خرید ثبت شده است.',
        isError: true,
      );
    }
  }

  Future<void> _showAccountDialog({Map<String, dynamic>? existing}) async {
    if (_selectedPersonId == null) return;
    final isEdit = existing != null;
    final settings = await DatabaseService.instance.getAppSettings();
    if (!mounted) return;
    final shebaDigitCount =
        int.tryParse(settings['validation.sheba_digit_count'] ?? '') ?? 24;
    final shebaCtrl = TextEditingController(
      text: existing == null
          ? 'IR'
          : formatShebaForDisplay(existing['sheba_number']?.toString() ?? ''),
    );
    var autoDetectedBankName = bankNameFromSheba(shebaCtrl.text);
    final bankCtrl = TextEditingController(
      text: autoDetectedBankName ?? existing?['bank_name']?.toString() ?? '',
    );
    final accNumCtrl = TextEditingController(
      text: existing?['account_number']?.toString() ?? '',
    );
    final commentsCtrl = TextEditingController(
      text: existing?['comments']?.toString() ?? '',
    );
    void updateBankFromSheba(String value) {
      final bankName = bankNameFromSheba(value);
      if (bankName != null) {
        bankCtrl.text = bankName;
        autoDetectedBankName = bankName;
      } else if (autoDetectedBankName != null &&
          bankCtrl.text == autoDetectedBankName) {
        bankCtrl.clear();
        autoDetectedBankName = null;
      }
    }

    await showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text(isEdit ? 'ویرایش حساب بانکی' : 'افزودن حساب بانکی'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: bankCtrl,
                  decoration: const InputDecoration(
                    labelText: 'نام بانک',
                    helperText:
                        'از روی شماره شبا تشخیص داده می‌شود؛ قابل ویرایش است.',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: accNumCtrl,
                  decoration: const InputDecoration(
                    labelText: 'شماره حساب',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: shebaCtrl,
                  keyboardType: TextInputType.text,
                  inputFormatters: [
                    ShebaInputFormatter(digitCount: shebaDigitCount),
                  ],
                  onChanged: updateBankFromSheba,
                  decoration: const InputDecoration(
                    labelText: 'شماره شبا (26 کاراکتر)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: commentsCtrl,
                  decoration: const InputDecoration(
                    labelText: 'توضیحات',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('انصراف'),
            ),
            FilledButton(
              onPressed: () async {
                if (bankCtrl.text.trim().isEmpty ||
                    shebaCtrl.text.trim().isEmpty) {
                  _showMessage(
                    'نام بانک و شماره شبا الزامی است.',
                    isError: true,
                  );
                  return;
                }
                if (!isValidIranianSheba(
                  shebaCtrl.text,
                  digitCount: shebaDigitCount,
                )) {
                  _showMessage(
                    'شماره شبا باید با IR شروع شود و پس از آن دقیقاً $shebaDigitCount رقم داشته باشد.',
                    isError: true,
                  );
                  return;
                }
                final db = await DatabaseService.instance.database;
                final normalizedSheba = normalizeDigits(shebaCtrl.text)
                    .toUpperCase()
                    .replaceAll(RegExp(r'[\s-]'), '');
                final payload = {
                  'person_id': _selectedPersonId,
                  'bank_name': bankCtrl.text.trim(),
                  'account_number': accNumCtrl.text.trim(),
                  'sheba_number': normalizedSheba,
                  'comments': commentsCtrl.text.trim(),
                };

                if (isEdit) {
                  await db.update(
                    'accounts',
                    payload,
                    where: 'id = ?',
                    whereArgs: [existing['id']],
                  );
                } else {
                  await db.insert('accounts', payload);
                }

                if (ctx.mounted) Navigator.pop(ctx);
                await _loadAccounts(_selectedPersonId!);
                _showMessage(
                  isEdit ? 'حساب بانکی ویرایش شد.' : 'حساب بانکی ثبت شد.',
                );
              },
              child: Text(isEdit ? 'ذخیره تغییرات' : 'ثبت حساب'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteAccount(Map<String, dynamic> account) async {
    if (_selectedPersonId == null) return;
    final id = account['id'] as int;
    final label = 'بانک ${account['bank_name']} (${account['sheba_number']})';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تأیید حذف حساب بانکی'),
          content: Text('آیا از حذف «$label» مطمئن هستید؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('انصراف'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('حذف'),
            ),
          ],
        ),
      ),
    );

    if (confirmed != true) return;

    try {
      final db = await DatabaseService.instance.database;
      await db.delete('accounts', where: 'id = ?', whereArgs: [id]);
      await _loadAccounts(_selectedPersonId!);
      _showMessage('حساب بانکی با موفقیت حذف شد.');
    } catch (e) {
      _showMessage(
        'امکان حذف این حساب وجود ندارد؛ احتمالاً در اسناد مالی استفاده شده است.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.sizeOf(context).width > 850;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        drawer: appNavigationDrawer(context),
        appBar: AppBar(title: const Text('مدیریت اشخاص و حساب‌های بانکی')),
        body: isDesktop
            ? Row(
                children: [
                  Expanded(flex: 2, child: _buildPersonsPane()),
                  const VerticalDivider(width: 1),
                  Expanded(flex: 3, child: _buildAccountsPane()),
                ],
              )
            : DefaultTabController(
                length: 3,
                child: Column(
                  children: [
                    const TabBar(
                      tabs: [
                        Tab(text: 'فهرست اشخاص', icon: Icon(Icons.people)),
                        Tab(text: 'شماره‌های تماس', icon: Icon(Icons.call)),
                        Tab(
                          text: 'حساب‌های بانکی',
                          icon: Icon(Icons.account_balance),
                        ),
                      ],
                    ),
                    Expanded(
                      child: TabBarView(
                        children: [
                          _buildPersonsPane(),
                          _buildContactsPane(),
                          _buildBankAccountsPane(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildPersonsPane() {
    final persons = _filteredPersons;
    return Column(
      children: [
        ListTile(
          title: const Text(
            'فهرست اشخاص',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          trailing: IconButton(
            tooltip: 'افزودن شخص',
            icon: const Icon(Icons.person_add),
            onPressed: () => _showPersonDialog(),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: TextField(
            onChanged: (value) => setState(() => _personSearchQuery = value),
            decoration: const InputDecoration(
              labelText: 'جستجو در اشخاص',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
              isDense: true,
            ),
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: persons.isEmpty
              ? const Center(child: Text('شخصی با این مشخصات پیدا نشد.'))
              : ListView.builder(
                  itemCount: persons.length,
                  itemBuilder: (context, index) {
                    final person = persons[index];
                    final isSelected = person['id'] == _selectedPersonId;
                    return AlternatingBorderCard(
                      color: isSelected
                          ? Colors.blue.shade50
                          : index.isEven
                          ? Theme.of(context).colorScheme.surfaceContainerLow
                          : Theme.of(context)
                                .colorScheme
                                .surfaceContainerHighest,
                      borderColor: alternatingBorderColor(context, index),
                      margin: EdgeInsets.zero,
                      child: ListTile(
                        selected: isSelected,
                        selectedTileColor: Colors.blue.shade50,
                        title: Text(person['full_name']),
                        subtitle: Text(
                          '${person['person_type']} | کد/شناسه: ${person['national_id'] ?? '-'}',
                        ),
                        onTap: () => _loadAccounts(person['id'] as int),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'ویرایش شخص',
                              icon: const Icon(
                                Icons.edit,
                                size: 20,
                                color: Colors.blue,
                              ),
                              onPressed: () =>
                                  _showPersonDialog(existing: person),
                            ),
                            IconButton(
                              tooltip: 'حذف شخص',
                              icon: const Icon(
                                Icons.delete,
                                size: 20,
                                color: Colors.red,
                              ),
                              onPressed: () => _deletePerson(person),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildAccountsPane() {
    return Column(
      children: [
        _buildContactsHeader(),
        Expanded(flex: 2, child: _buildContactsList()),
        const Divider(height: 1),
        _buildAccountsHeader(),
        Expanded(flex: 3, child: _buildAccountsList()),
      ],
    );
  }

  Widget _buildContactsPane() => Column(
    children: [
      _buildContactsHeader(),
      Expanded(child: _buildContactsList()),
    ],
  );

  Widget _buildContactsHeader() => Column(
    children: [
      ListTile(
        title: const Text(
          'شماره‌های تماس شخص',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        trailing: IconButton(
          tooltip: 'افزودن شماره تماس',
          onPressed: _selectedPersonId == null
              ? null
              : () => _showContactDialog(),
          icon: const Icon(Icons.add_call),
        ),
      ),
      const Divider(height: 1),
    ],
  );

  Widget _buildContactsList() => _contacts.isEmpty
      ? const Center(child: Text('شماره تماسی ثبت نشده است.'))
      : ListView.builder(
          itemCount: _contacts.length,
          itemBuilder: (context, index) {
            final contact = _contacts[index];
            return ListTile(
              dense: true,
              title: Text(contact['label'].toString()),
              subtitle: SelectableText(contact['phone_number'].toString()),
              trailing: Wrap(
                children: [
                  IconButton(
                    tooltip: 'ویرایش شماره تماس',
                    onPressed: () => _showContactDialog(existing: contact),
                    icon: const Icon(Icons.edit_outlined),
                  ),
                  IconButton(
                    tooltip: 'حذف شماره تماس',
                    onPressed: () => _deleteContact(contact),
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
              ),
            );
          },
        );

  Widget _buildBankAccountsPane() => Column(
    children: [
      _buildAccountsHeader(),
      Expanded(child: _buildAccountsList()),
    ],
  );

  Widget _buildAccountsHeader() => Column(
    children: [
      ListTile(
        title: const Text(
          'حساب‌های بانکی شخص',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        trailing: ElevatedButton.icon(
          onPressed: _selectedPersonId == null
              ? null
              : () => _showAccountDialog(),
          icon: const Icon(Icons.add_card),
          label: const Text('حساب جدید'),
        ),
      ),
      const Divider(height: 1),
    ],
  );

  Widget _buildAccountsList() => _accounts.isEmpty
      ? const Center(child: Text('حسابی برای این شخص ثبت نشده است.'))
      : ListView.builder(
          itemCount: _accounts.length,
          itemBuilder: (context, index) {
            final account = _accounts[index];
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: ListTile(
                leading: const Icon(Icons.account_balance, color: Colors.teal),
                title: Text(
                  'بانک ${account['bank_name']} - حساب: ${account['account_number'] ?? '-'}',
                ),
                subtitle: SelectableText('شبا: ${account['sheba_number']}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'ویرایش حساب',
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => _showAccountDialog(existing: account),
                    ),
                    IconButton(
                      tooltip: 'حذف حساب',
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteAccount(account),
                    ),
                  ],
                ),
              ),
            );
          },
        );
}
