import 'package:flutter/material.dart';
import 'package:tankhah/core/widgets/searchable_dropdown.dart';
import 'package:tankhah/core/widgets/app_navigation_drawer.dart';
import 'package:tankhah/core/database/database_service.dart';
import 'package:tankhah/core/utils/currency_formatter.dart';
import 'package:tankhah/core/utils/pdf_font_catalog.dart';
import 'package:tankhah/features/documents/screens/filtered_list_pdf_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const _textSettingKeys = {
    'pdf.cover.addressee': 'مخاطب روکش سند',
    'pdf.cover.greeting': 'سلام زیر مخاطب روکش',
    'pdf.cover.letter': 'متن نامه روکش سند',
    'pdf.cover.document_heading': 'عنوان ابتدای روکش',
    'pdf.cover.person_heading': 'عنوان بخش مشخصات ذینفع',
    'pdf.cover.description_heading': 'عنوان شرح سند',
    'pdf.cover.signature_caption': 'متن زیر امضای روکش',
    'pdf.cover.fiscal_year_label': 'برچسب سال مالی',
    'pdf.cover.document_number_label': 'برچسب شماره سند',
    'pdf.cover.document_date_label': 'برچسب تاریخ سند',
    'pdf.cover.amount_label': 'برچسب مبلغ',
    'pdf.cover.budget.row': 'سرستون ردیف',
    'pdf.cover.budget.design.code': 'سرستون کد طرح',
    'pdf.cover.budget.design.title': 'سرستون عنوان طرح',
    'pdf.cover.budget.project': 'سرستون پروژه',
    'pdf.cover.budget.fasl_resource': 'سرستون فصل و منبع',
    'pdf.cover.budget.payment_type': 'سرستون نوع پرداخت',
    'pdf.cover.budget.amount': 'سرستون مبلغ',
    'pdf.cover.person_name_label': 'برچسب نام ذینفع',
    'pdf.cover.national_id_label': 'برچسب کد/شناسه ملی',
    'pdf.cover.bank_label': 'برچسب بانک',
    'pdf.cover.account_label': 'برچسب شماره حساب',
    'pdf.cover.sheba_label': 'برچسب شماره شبا',
    'pdf.estimate.heading': 'عنوان صفحه برآورد',
    'pdf.estimate.document_heading': 'عنوان ابتدای برآورد',
    'pdf.estimate.addressee': 'مخاطب برآورد',
    'pdf.estimate.greeting': 'سلام زیر مخاطب برآورد',
    'pdf.estimate.deputy_addressee': 'مخاطب معاون',
    'pdf.estimate.deputy_greeting': 'سلام زیر مخاطب معاون',
    'pdf.estimate.unit_letter': 'متن نامه مدیر واحد به معاون',
    'pdf.estimate.deputy_letter': 'متن نامه معاون به مدیر مالی',
    'pdf.estimate.signature_caption': 'متن زیر امضای برآورد',
    'pdf.estimate.document_number_label': 'برچسب شماره سند در برآورد',
    'pdf.estimate.document_date_label': 'برچسب تاریخ در برآورد',
    'pdf.estimate.person_label': 'برچسب ذینفع در برآورد',
    'pdf.estimate.description_label': 'برچسب شرح در برآورد',
    'pdf.estimate.empty_description': 'شرح پیش‌فرض برآورد',
    'pdf.estimate.budget.row': 'سرستون ردیف برآورد',
    'pdf.estimate.budget.work': 'سرستون خدمات/خرید',
    'pdf.estimate.budget.total': 'سرستون مبلغ کل',
    'pdf.estimate.budget.previous_payment': 'سرستون پرداخت قبلی',
    'pdf.estimate.budget.current_payment': 'سرستون پرداخت این سند',
    'pdf.estimate.budget.remaining': 'سرستون مانده',
    'pdf.estimate.payment_total_label': 'برچسب جمع پرداخت',
  };

  static const _fontSettings = {
    'pdf.cover.document_heading.font': 'فونت عنوان ابتدای روکش',
    'pdf.cover.addressee.font': 'فونت مخاطب روکش',
    'pdf.cover.greeting.font': 'فونت سلام روکش',
    'pdf.cover.label.font': 'فونت برچسب‌های روکش',
    'pdf.cover.value.font': 'فونت مقادیر روکش',
    'pdf.cover.table.header.font': 'فونت سرستون‌های جدول روکش',
    'pdf.cover.table.body.font': 'فونت محتویات جدول روکش',
    'pdf.estimate.document_heading.font': 'فونت عنوان ابتدای برآورد',
    'pdf.estimate.heading.font': 'فونت عنوان برآورد',
    'pdf.estimate.addressee.font': 'فونت مخاطب برآورد',
    'pdf.estimate.greeting.font': 'فونت سلام برآورد',
    'pdf.estimate.deputy_addressee.font': 'فونت مخاطب معاون',
    'pdf.estimate.deputy_greeting.font': 'فونت سلام مخاطب معاون',
    'pdf.estimate.label.font': 'فونت برچسب‌های برآورد',
    'pdf.estimate.value.font': 'فونت مقادیر برآورد',
    'pdf.estimate.table.header.font': 'فونت سرستون‌های جدول برآورد',
    'pdf.estimate.table.body.font': 'فونت محتویات جدول برآورد',
    'pdf.report.heading.font': 'فونت عنوان گزارش',
    'pdf.report.table.header.font': 'فونت سرستون گزارش',
    'pdf.report.table.body.font': 'فونت محتوای گزارش',
    'pdf.report.summary.font': 'فونت جمع‌بندی گزارش',
    'date_picker.header.font': 'فونت سربرگ انتخاب‌گر تاریخ',
    'date_picker.weekday.font': 'فونت روزهای هفته',
    'date_picker.day.font': 'فونت روزهای ماه',
    'date_picker.year.font': 'فونت سال',
  };
  static const _sizeSettings = {
    'pdf.cover.document_heading.size': 'اندازه عنوان ابتدای روکش',
    'pdf.cover.addressee.size': 'اندازه مخاطب روکش',
    'pdf.cover.greeting.size': 'اندازه سلام روکش',
    'pdf.cover.label.size': 'اندازه برچسب‌های روکش',
    'pdf.cover.value.size': 'اندازه مقادیر روکش',
    'pdf.cover.table.header.size': 'اندازه سرستون‌های جدول روکش',
    'pdf.cover.table.body.size': 'اندازه محتویات جدول روکش',
    'pdf.estimate.document_heading.size': 'اندازه عنوان ابتدای برآورد',
    'pdf.estimate.heading.size': 'اندازه عنوان برآورد',
    'pdf.estimate.addressee.size': 'اندازه مخاطب برآورد',
    'pdf.estimate.greeting.size': 'اندازه سلام برآورد',
    'pdf.estimate.deputy_addressee.size': 'اندازه مخاطب معاون',
    'pdf.estimate.deputy_greeting.size': 'اندازه سلام مخاطب معاون',
    'pdf.estimate.label.size': 'اندازه برچسب‌های برآورد',
    'pdf.estimate.value.size': 'اندازه مقادیر برآورد',
    'pdf.estimate.table.header.size': 'اندازه سرستون‌های جدول برآورد',
    'pdf.estimate.table.body.size': 'اندازه محتویات جدول برآورد',
    'pdf.report.heading.size': 'اندازه عنوان گزارش',
    'pdf.report.table.header.size': 'اندازه سرستون گزارش',
    'pdf.report.table.body.size': 'اندازه محتوای گزارش',
    'pdf.report.summary.size': 'اندازه جمع‌بندی گزارش',
    'date_picker.header.size': 'اندازه سربرگ انتخاب‌گر تاریخ',
    'date_picker.weekday.size': 'اندازه روزهای هفته',
    'date_picker.day.size': 'اندازه روزهای ماه',
    'date_picker.year.size': 'اندازه سال',
  };
  static const _vatRateSettings = {
    'finance.service_vat_rate': 'نرخ ارزش افزوده خدمات',
    'finance.purchase_vat_rate': 'نرخ ارزش افزوده خرید',
  };
  final _generalSettingsFormKey = GlobalKey<FormState>();
  final _coverPdfSettingsFormKey = GlobalKey<FormState>();
  final _estimatePdfSettingsFormKey = GlobalKey<FormState>();
  final _reportSettingsFormKey = GlobalKey<FormState>();
  final _datePickerSettingsFormKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers = {};
  Map<String, String> _settings = {};
  Map<String, Set<String>> _selectedPrintFields = {};
  Map<String, String> _printPaperSizes = {};
  Map<String, String> _printListTitles = {};
  Map<String, String> _printOrientations = {};
  List<Map<String, dynamic>> _signers = [];
  List<Map<String, dynamic>> _roles = [];
  String _paperSize = 'a4';
  bool _signatureTable = true;
  bool _openFolderAfterBackup = false;
  bool _shareBackup = false;
  bool _autoVatForServices = false;
  bool _autoVatForPurchases = false;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final service = DatabaseService.instance;
      final results = await Future.wait([
        service.getAppSettings(),
        service.getSigners(),
        service.getSignatureRoles(),
      ]);
      if (!mounted) return;
      _settings = results[0] as Map<String, String>;
      _selectedPrintFields = {
        for (final listKey in ['documents', 'work_items'])
          listKey: FilteredListPdfService.selectedFieldKeys(
            _settings,
            listKey,
          ),
      };
      _printPaperSizes = {
        for (final listKey in ['documents', 'work_items'])
          listKey: FilteredListPdfService.selectedPaperSize(_settings, listKey),
      };
      _printListTitles = {
        for (final listKey in ['documents', 'work_items'])
          listKey: FilteredListPdfService.selectedTitle(_settings, listKey),
      };
      _printOrientations = {
        for (final listKey in ['documents', 'work_items'])
          listKey: FilteredListPdfService.selectedOrientation(
            _settings,
            listKey,
          ),
      };
      _signers = results[1] as List<Map<String, dynamic>>;
      _roles = results[2] as List<Map<String, dynamic>>;
      _paperSize = _settings['pdf.paper_size'] ?? 'a4';
      _signatureTable = _settings['pdf.cover.signature_table'] == 'true';
      for (final controller in _controllers.values) {
        controller.dispose();
      }
      _controllers.clear();
      for (final key in {
        ..._textSettingKeys.keys,
        ..._fontSettings.keys,
        ..._sizeSettings.keys,
        ..._vatRateSettings.keys,
      }) {
        _controllers[key] = TextEditingController(text: _settings[key] ?? '');
      }
      _openFolderAfterBackup =
          _settings['backup.open_folder_after_export'] == 'true';
      _shareBackup = _settings['backup.share_file'] == 'true';
      _autoVatForServices = _settings['finance.service_auto_vat'] == 'true';
      _autoVatForPurchases = _settings['finance.purchase_auto_vat'] == 'true';
      _controllers['validation.national_id_length'] = TextEditingController(
        text: _settings['validation.national_id_length'] ?? '10',
      );
      _controllers['validation.sheba_digit_count'] = TextEditingController(
        text: _settings['validation.sheba_digit_count'] ?? '24',
      );
      setState(() => _loading = false);
    } catch (error) {
      if (!mounted) return;
      setState(() => _loading = false);
      _message('بارگذاری تنظیمات ناموفق بود: $error', error: true);
    }
  }

  Future<void> refreshData() => _load();

  Future<void> _saveSettings(GlobalKey<FormState>? formKey) async {
    if (formKey != null && !(formKey.currentState?.validate() ?? true)) return;
    for (final entry in _vatRateSettings.entries) {
      if (_vatRateValidator(_controllers[entry.key]?.text) != null) {
        _message('${entry.value}: نرخ باید بین صفر و ۱۰۰ باشد.', error: true);
        return;
      }
    }
    setState(() => _saving = true);
    try {
      final updated = <String, String>{
        ..._settings,
        'pdf.paper_size': _paperSize,
        'pdf.cover.signature_table': _signatureTable.toString(),
        'backup.open_folder_after_export': _openFolderAfterBackup.toString(),
        'backup.share_file': _shareBackup.toString(),
        'finance.service_auto_vat': _autoVatForServices.toString(),
        'finance.purchase_auto_vat': _autoVatForPurchases.toString(),
        for (final entry in _selectedPrintFields.entries)
          FilteredListPdfService.settingKeyFor(entry.key):
              entry.value.join(','),
        for (final entry in _printPaperSizes.entries)
          FilteredListPdfService.paperSizeSettingKeyFor(entry.key):
              entry.value,
        for (final entry in _printListTitles.entries)
          FilteredListPdfService.titleSettingKeyFor(entry.key): entry.value,
        for (final entry in _printOrientations.entries)
          FilteredListPdfService.orientationSettingKeyFor(entry.key):
              entry.value,
        for (final entry in _controllers.entries)
          entry.key: entry.value.text.trim(),
      };
      updated
        ..remove('pdf.open_folder_after_export')
        ..remove('pdf.open_file_after_export')
        ..remove('pdf.share_file')
        ..remove('pdf.cover.budget.design');
      await DatabaseService.instance.saveAppSettings(updated);
      if (!mounted) return;
      _settings = updated;
      setState(() => _saving = false);
      _message('تنظیمات ذخیره شد.');
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      _message('ذخیره تنظیمات ناموفق بود: $error', error: true);
    }
  }

  Future<void> _refreshSignersAndRoles() async {
    final service = DatabaseService.instance;
    final signers = await service.getSigners();
    final roles = await service.getSignatureRoles();
    if (!mounted) return;
    setState(() {
      _signers = signers;
      _roles = roles;
    });
  }

  void _message(String value, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(value),
        backgroundColor: error ? Colors.red.shade700 : Colors.green.shade700,
      ),
    );
  }

  Future<void> _editSigner({Map<String, dynamic>? signer}) async {
    final name = TextEditingController(text: signer?['full_name']?.toString());
    final unit = TextEditingController(text: signer?['unit']?.toString());
    final description = TextEditingController(
      text: signer?['description']?.toString(),
    );
    final formKey = GlobalKey<FormState>();
    await showDialog<void>(
      context: context,
      builder:
          (dialogContext) => Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              title: Text(
                signer == null ? 'افزودن امضاکننده' : 'ویرایش امضاکننده',
              ),
              content: SizedBox(
                width: 440,
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: name,
                        decoration: const InputDecoration(
                          labelText: 'نام و نام خانوادگی',
                        ),
                        validator:
                            (value) =>
                                value == null || value.trim().isEmpty
                                    ? 'نام الزامی است.'
                                    : null,
                      ),
                      TextFormField(
                        controller: unit,
                        decoration: const InputDecoration(
                          labelText: 'واحد بهره‌بردار (برای مدیران واحد)',
                        ),
                      ),
                      TextFormField(
                        controller: description,
                        decoration: const InputDecoration(
                          labelText: 'توضیحات (اختیاری)',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('انصراف'),
                ),
                FilledButton(
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    try {
                      await DatabaseService.instance.saveSigner(
                        signerId: signer?['id'] as int?,
                        fullName: name.text,
                        unit: unit.text,
                        description: description.text,
                      );
                      if (dialogContext.mounted) Navigator.pop(dialogContext);
                      await _refreshSignersAndRoles();
                      _message('اطلاعات امضاکننده ذخیره شد.');
                    } catch (error) {
                      _message(
                        'ذخیره امضاکننده ناموفق بود: $error',
                        error: true,
                      );
                    }
                  },
                  child: const Text('ذخیره'),
                ),
              ],
            ),
          ),
    );
    name.dispose();
    unit.dispose();
    description.dispose();
  }

  Future<void> _deleteSigner(Map<String, dynamic> signer) async {
    try {
      await DatabaseService.instance.deleteSigner(signer['id'] as int);
      await _refreshSignersAndRoles();
      _message('امضاکننده حذف شد؛ انتخاب‌های قبلی سندها حفظ می‌شوند.');
    } catch (error) {
      _message('حذف امضاکننده ناموفق بود: $error', error: true);
    }
  }

  Future<void> _editRole({Map<String, dynamic>? role}) async {
    final number = TextEditingController(
      text: role?['role_number']?.toString() ?? '',
    );
    final title = TextEditingController(text: role?['title']?.toString() ?? '');
    final selectedSignerIds = <int>{
      for (final signer in (role?['signers'] as List? ?? const []))
        signer['id'] as int,
    };
    var pageKey = role?['page_key']?.toString() ?? 'cover';
    var remember = role?['remember_last_selection'] != 0;
    final formKey = GlobalKey<FormState>();
    await showDialog<void>(
      context: context,
      builder:
          (dialogContext) => StatefulBuilder(
            builder:
                (context, setDialogState) => Directionality(
                  textDirection: TextDirection.rtl,
                  child: AlertDialog(
                    title: Text(
                      role == null ? 'افزودن عنوان امضا' : 'ویرایش عنوان امضا',
                    ),
                    content: SizedBox(
                      width: 520,
                      child: Form(
                        key: formKey,
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (role?['page_key'] != 'estimate')
                                DropdownButtonFormField<String>(
                                  initialValue: pageKey,
                                  decoration: const InputDecoration(
                                    labelText: 'صفحه PDF',
                                  ),
                                  items: const [
                                    DropdownMenuItem(
                                      value: 'cover',
                                      child: Text('صفحه اول: روکش سند'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'estimate',
                                      child: Text('صفحه دوم: برآورد'),
                                    ),
                                  ],
                                  onChanged: (value) {
                                    if (value != null)
                                      setDialogState(() => pageKey = value);
                                  },
                                ),
                              if (pageKey == 'cover')
                                TextFormField(
                                  controller: number,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'شماره یکتا',
                                  ),
                                  validator: (value) {
                                    final parsed = int.tryParse(value ?? '');
                                    return parsed == null || parsed <= 0
                                        ? 'شماره مثبت وارد کنید.'
                                        : null;
                                  },
                                ),
                              TextFormField(
                                controller: title,
                                decoration: const InputDecoration(
                                  labelText: 'عنوان جایگاه امضا',
                                ),
                                validator:
                                    (value) =>
                                        value == null || value.trim().isEmpty
                                            ? 'عنوان الزامی است.'
                                            : null,
                              ),
                              SwitchListTile(
                                contentPadding: EdgeInsets.zero,
                                title: const Text(
                                  'انتخاب آخر به‌عنوان پیش‌فرض بعدی',
                                ),
                                value: remember,
                                onChanged:
                                    (value) =>
                                        setDialogState(() => remember = value),
                              ),
                              const Divider(),
                              Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  'امضاکنندگان مجاز',
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                              ),
                              if (_signers.isEmpty)
                                const Padding(
                                  padding: EdgeInsets.all(8),
                                  child: Text(
                                    'ابتدا در زبانه امضاکنندگان، افراد را ثبت کنید.',
                                  ),
                                ),
                              for (final signer in _signers)
                                CheckboxListTile(
                                  dense: true,
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(signer['full_name'].toString()),
                                  value: selectedSignerIds.contains(
                                    signer['id'],
                                  ),
                                  onChanged:
                                      (selected) => setDialogState(() {
                                        final id = signer['id'] as int;
                                        if (selected == true) {
                                          selectedSignerIds.add(id);
                                        } else {
                                          selectedSignerIds.remove(id);
                                        }
                                      }),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        child: const Text('انصراف'),
                      ),
                      FilledButton(
                        onPressed: () async {
                          if (!formKey.currentState!.validate()) return;
                          try {
                            final roleId = await DatabaseService.instance
                                .saveSignatureRole(
                                  roleId: role?['id'] as int?,
                                  pageKey: pageKey,
                                  roleNumber:
                                      pageKey == 'estimate'
                                          ? role!['role_number'] as int
                                          : int.parse(number.text),
                                  title: title.text,
                                  rememberLastSelection: remember,
                                );
                            await DatabaseService.instance.setRoleSigners(
                              roleId,
                              selectedSignerIds.toList(),
                            );
                            if (dialogContext.mounted)
                              Navigator.pop(dialogContext);
                            await _refreshSignersAndRoles();
                            _message('عنوان امضا و گزینه‌های آن ذخیره شد.');
                          } catch (error) {
                            _message(
                              'ذخیره عنوان امضا ناموفق بود: $error',
                              error: true,
                            );
                          }
                        },
                        child: const Text('ذخیره'),
                      ),
                    ],
                  ),
                ),
          ),
    );
    number.dispose();
    title.dispose();
  }

  Future<void> _deleteRole(Map<String, dynamic> role) async {
    try {
      await DatabaseService.instance.deleteSignatureRole(role['id'] as int);
      await _refreshSignersAndRoles();
      _message('عنوان امضا حذف شد؛ تصویر اسناد قبلی باقی می‌ماند.');
    } catch (error) {
      _message('حذف عنوان امضا ناموفق بود: $error', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 9,
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          drawer: appNavigationDrawer(context),
          appBar: AppBar(
            title: const Text('تنظیمات برنامه'),
            bottom: const TabBar(
              isScrollable: true,
              tabs: [
                Tab(icon: Icon(Icons.tune), text: 'عمومی'),
                Tab(
                  icon: Icon(Icons.picture_as_pdf_outlined),
                  text: 'PDF روکش',
                ),
                Tab(icon: Icon(Icons.description_outlined), text: 'PDF برآورد'),
                Tab(icon: Icon(Icons.table_chart_outlined), text: 'PDF گزارش'),
                Tab(
                  icon: Icon(Icons.print_outlined),
                  text: 'چاپ اسناد',
                ),
                Tab(
                  icon: Icon(Icons.print_outlined),
                  text: 'چاپ خدمات/خریدها',
                ),
                Tab(icon: Icon(Icons.calendar_month), text: 'انتخاب‌گر تاریخ'),
                Tab(icon: Icon(Icons.people_alt_outlined), text: 'امضاکنندگان'),
                Tab(icon: Icon(Icons.draw_outlined), text: 'عناوین امضا'),
              ],
            ),
          ),
          body:
              _loading
                  ? const Center(child: CircularProgressIndicator())
                  : Stack(
                    children: [
                      TabBarView(
                        children: [
                          _buildGeneralSettings(),
                          _buildCoverPdfSettings(),
                          _buildEstimatePdfSettings(),
                          _buildReportPdfSettings(),
                          _buildFilteredListSettings(
                            listKey: 'documents',
                            title: 'فیلدهای چاپ فهرست اسناد صادرشده',
                          ),
                          _buildFilteredListSettings(
                            listKey: 'work_items',
                            title: 'فیلدهای چاپ فهرست خدمات/خریدها',
                          ),
                          _buildDatePickerSettings(),
                          _buildSigners(),
                          _buildRoles(),
                        ],
                      ),
                      Positioned(
                        left: 16,
                        bottom: 16,
                        child: FilledButton.icon(
                          onPressed: _saving ? null : () => _saveSettings(null),
                          icon: const Icon(Icons.save_outlined),
                          label: Text(
                            _saving ? 'در حال ذخیره...' : 'ذخیره تنظیمات',
                          ),
                        ),
                      ),
                    ],
                  ),
        ),
      ),
    );
  }

  Widget _buildGeneralSettings() {
    return Form(
      key: _generalSettingsFormKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            controller: _controllers['validation.national_id_length'],
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'تعداد رقم کد ملی اشخاص حقیقی',
              border: OutlineInputBorder(),
            ),
            validator: _positiveInteger,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _controllers['validation.sheba_digit_count'],
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'تعداد رقم بعد از IR در شبا',
              border: OutlineInputBorder(),
            ),
            validator: _positiveInteger,
          ),
          const Divider(height: 32),
          const Text(
            'مالیات بر ارزش افزوده',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('تکمیل خودکار ارزش افزوده خدمات'),
            subtitle: const Text(
              'بر اساس مبلغ ردیف خدمات محاسبه می‌شود و همچنان قابل ویرایش است.',
            ),
            value: _autoVatForServices,
            onChanged: (value) => setState(() => _autoVatForServices = value),
          ),
          _vatRateField('finance.service_vat_rate'),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('تکمیل خودکار ارزش افزوده خرید'),
            subtitle: const Text(
              'بر اساس تعداد × نرخ واحد محاسبه می‌شود و همچنان قابل ویرایش است.',
            ),
            value: _autoVatForPurchases,
            onChanged: (value) => setState(() => _autoVatForPurchases = value),
          ),
          _vatRateField('finance.purchase_vat_rate'),
          const SizedBox(height: 12),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('پس از تولید بکاپ یا تنظیمات، پوشه را باز کن'),
            value: _openFolderAfterBackup,
            onChanged:
                (value) => setState(() => _openFolderAfterBackup = value),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('فایل بکاپ یا تنظیمات را Share کن'),
            value: _shareBackup,
            onChanged: (value) => setState(() => _shareBackup = value),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _vatRateField(String key) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: _controllers[key],
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: _vatRateSettings[key],
          suffixText: '%',
          border: const OutlineInputBorder(),
        ),
        validator: _vatRateValidator,
      ),
    );
  }

  String? _vatRateValidator(String? value) {
    final rate = parseCurrencyAmount(value ?? '');
    return rate == null || !rate.isFinite || rate < 0 || rate > 100
        ? 'نرخ باید بین صفر و ۱۰۰ باشد.'
        : null;
  }

  Widget _buildCoverPdfSettings() {
    return Form(
      key: _coverPdfSettingsFormKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<String>(
            initialValue: _paperSize,
            decoration: const InputDecoration(
              labelText: 'اندازه پیش‌فرض برگه PDF',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(value: 'a4', child: Text('A4 (پیش‌فرض)')),
              DropdownMenuItem(value: 'a3', child: Text('A3')),
              DropdownMenuItem(value: 'a5', child: Text('A5')),
              DropdownMenuItem(value: 'letter', child: Text('Letter')),
              DropdownMenuItem(value: 'legal', child: Text('Legal')),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _paperSize = value);
            },
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('جدول‌بندی امضاکنندگان صفحه روکش'),
            subtitle: const Text(
              'خاموش: چینش جدولی حفظ می‌شود اما کادرها چاپ نمی‌شوند.',
            ),
            value: _signatureTable,
            onChanged: (value) => setState(() => _signatureTable = value),
          ),
          const Divider(),
          _pdfSection('متن‌ها و قلم‌های روکش سند', 'pdf.cover.'),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildEstimatePdfSettings() {
    return Form(
      key: _estimatePdfSettingsFormKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _pdfSection('متن‌ها و قلم‌های برآورد', 'pdf.estimate.'),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildReportPdfSettings() {
    return Form(
      key: _reportSettingsFormKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('تنظیم قلم و اندازه برای PDF گزارش مانده منابع و تعهدات.'),
          const SizedBox(height: 12),
          _pdfSection('قلم‌ها و اندازه‌های گزارش', 'pdf.report.'),
        ],
      ),
    );
  }

  Widget _buildFilteredListSettings({
    required String listKey,
    required String title,
  }) {
    final selected = _selectedPrintFields[listKey] ?? <String>{};
    final fields = FilteredListPdfService.fieldsFor(listKey);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        const Text(
          'عنوان، اندازه و جهت صفحه و ستون‌های خروجی فهرست فیلترشده را تنظیم کنید.',
        ),
        const SizedBox(height: 16),
        TextFormField(
          initialValue: _printListTitles[listKey] ??
              FilteredListPdfService.defaultTitleFor(listKey),
          decoration: const InputDecoration(
            labelText: 'عنوان چاپ',
            border: OutlineInputBorder(),
          ),
          onChanged: (value) => _printListTitles[listKey] = value,
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _printPaperSizes[listKey] ?? 'a4',
          decoration: const InputDecoration(
            labelText: 'اندازه کاغذ چاپ',
            border: OutlineInputBorder(),
          ),
          items: [
            for (final size in FilteredListPdfService.paperSizes)
              DropdownMenuItem(value: size.key, child: Text(size.label)),
          ],
          onChanged: (value) {
            if (value == null) return;
            setState(() => _printPaperSizes[listKey] = value);
          },
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue:
              _printOrientations[listKey] ??
              FilteredListPdfService.landscapeOrientation,
          decoration: const InputDecoration(
            labelText: 'جهت صفحه',
            border: OutlineInputBorder(),
          ),
          items: const [
            DropdownMenuItem(
              value: FilteredListPdfService.portraitOrientation,
              child: Text('عمودی'),
            ),
            DropdownMenuItem(
              value: FilteredListPdfService.landscapeOrientation,
              child: Text('افقی'),
            ),
          ],
          onChanged: (value) {
            if (value == null) return;
            setState(() => _printOrientations[listKey] = value);
          },
        ),
        const Divider(height: 24),
        for (final field in fields)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(field.title),
            value: selected.contains(field.key),
            onChanged: (value) {
              if (value == false && selected.length == 1) {
                _message('برای چاپ، دست‌کم یک فیلد باید انتخاب شده باشد.');
                return;
              }
              setState(() {
                if (value == true) {
                  selected.add(field.key);
                } else {
                  selected.remove(field.key);
                }
              });
            },
          ),
      ],
    );
  }

  Widget _buildDatePickerSettings() {
    return Form(
      key: _datePickerSettingsFormKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('قلم و اندازه بخش‌های مختلف انتخاب‌گر تاریخ شمسی.'),
          const SizedBox(height: 12),
          _pdfSection('تنظیمات انتخاب‌گر تاریخ', 'date_picker.'),
        ],
      ),
    );
  }

  Widget _pdfSection(String title, String prefix) {
    final texts = _textSettingKeys.entries.where(
      (entry) => entry.key.startsWith(prefix),
    );
    final fonts = _fontSettings.entries.where(
      (entry) => entry.key.startsWith(prefix),
    );
    final sizes = _sizeSettings.entries.where(
      (entry) => entry.key.startsWith(prefix),
    );
    return ExpansionTile(
      initiallyExpanded: true,
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      children: [
        for (final entry in texts)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: TextFormField(
              controller: _controllers[entry.key],
              minLines:
                  entry.key.endsWith('.letter') || entry.key.contains('_letter')
                      ? 2
                      : 1,
              maxLines:
                  entry.key.endsWith('.letter') || entry.key.contains('_letter')
                      ? 4
                      : 1,
              decoration: InputDecoration(
                labelText: entry.value,
                border: const OutlineInputBorder(),
              ),
            ),
          ),
        if (MediaQuery.sizeOf(context).width > 850)
          for (final entry in fonts)
            _fontAndSizePair(entry.key, entry.value, prefix)
        else ...[
          for (final entry in fonts) _fontPicker(entry.key, entry.value),
          for (final entry in sizes)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: TextFormField(
                controller: _controllers[entry.key],
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: entry.value,
                  border: const OutlineInputBorder(),
                  suffixText: 'pt',
                ),
                validator: _positivePdfSize,
              ),
            ),
        ],
      ],
    );
  }

  Widget _fontAndSizePair(String fontKey, String fontLabel, String prefix) {
    final base = fontKey.substring(prefix.length).replaceAll('.font', '');
    final sizeKey = '$prefix$base.size';
    final sizeLabel = _sizeSettings[sizeKey] ?? 'اندازه';
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 3, child: _fontPicker(fontKey, fontLabel)),
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: TextFormField(
              controller: _controllers[sizeKey],
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: sizeLabel,
                border: const OutlineInputBorder(),
                suffixText: 'pt',
              ),
              validator: _positivePdfSize,
            ),
          ),
        ],
      ),
    );
  }

  Widget _fontPicker(String key, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SearchableDropdownFormField<String>(
        labelText: label,
        value:
            _controllers[key]?.text.isEmpty == true
                ? 'vazirmatn'
                : _controllers[key]?.text,
        options:
            documentPdfFontCatalog.entries
                .map(
                  (font) => SearchableDropdownOption<String>(
                    value: font.key,
                    title: font.value,
                  ),
                )
                .toList(),
        onChanged: (value) {
          if (value != null) {
            setState(() => _controllers[key]?.text = value);
          }
        },
      ),
    );
  }

  String? _positivePdfSize(String? value) {
    final parsed = double.tryParse(value ?? '');
    return parsed == null || !parsed.isFinite || parsed <= 0
        ? 'اندازه قلم باید عددی بزرگ‌تر از صفر باشد.'
        : null;
  }

  String? _positiveInteger(String? value) {
    final parsed = int.tryParse(value ?? '');
    return parsed == null || parsed <= 0 ? 'عدد مثبت وارد کنید.' : null;
  }

  Widget _buildSigners() {
    return Column(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: FilledButton.icon(
              onPressed: () => _editSigner(),
              icon: const Icon(Icons.person_add_alt),
              label: const Text('افزودن امضاکننده'),
            ),
          ),
        ),
        Expanded(
          child: ListView(
            children: [
              for (final signer in _signers)
                Card(
                  child: ListTile(
                    title: Text(signer['full_name'].toString()),
                    subtitle: Text(
                      [
                        if ((signer['unit']?.toString() ?? '').isNotEmpty)
                          'واحد: ${signer['unit']}',
                        if ((signer['description']?.toString() ?? '').isNotEmpty)
                          signer['description'].toString(),
                      ].join(' | '),
                    ),
                    trailing: Wrap(
                      children: [
                        IconButton(
                          tooltip: 'ویرایش',
                          onPressed: () => _editSigner(signer: signer),
                          icon: const Icon(Icons.edit_outlined),
                        ),
                        IconButton(
                          tooltip: 'حذف',
                          onPressed: () => _deleteSigner(signer),
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRoles() {
    final coverRoles = _roles.where((role) => role['page_key'] == 'cover');
    final estimateRoles = _roles.where(
      (role) => role['page_key'] == 'estimate',
    );
    return Column(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: FilledButton.icon(
              onPressed: () => _editRole(),
              icon: const Icon(Icons.add),
              label: const Text('افزودن جایگاه امضا'),
            ),
          ),
        ),
        Expanded(
          child: ListView(
            children: [
              _roleSection('روکش سند (صفحه اول)', coverRoles),
              _roleSection('برآورد (صفحه دوم)', estimateRoles),
            ],
          ),
        ),
      ],
    );
  }

  Widget _roleSection(String title, Iterable<Map<String, dynamic>> roles) {
    return ExpansionTile(
      initiallyExpanded: true,
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      children: [
        for (final role in roles)
          Card(
            child: ListTile(
              title: Text(
                role['page_key'] == 'estimate'
                    ? role['title'].toString()
                    : '${role['role_number']} - ${role['title']}',
              ),
              subtitle: Text(
                role['page_key'] == 'cover' && role['role_number'] == 1
                    ? 'امضاکننده و واحد از خدمات/خرید انتخاب‌شده در سند تعیین می‌شود.'
                    : '${(role['signers'] as List).map((signer) => signer['full_name']).join('، ')}'
                          '${role['remember_last_selection'] == 1 ? ' | آخرین انتخاب پیش‌فرض می‌ماند' : ' | انتخاب پیش‌فرض خالی است'}',
              ),
              trailing: Wrap(
                children: [
                  if (role['page_key'] != 'estimate' &&
                      !(role['role_number'] == 1 &&
                          role['page_key'] == 'cover'))
                    IconButton(
                      tooltip: 'ویرایش',
                      onPressed: () => _editRole(role: role),
                      icon: const Icon(Icons.edit_outlined),
                    ),
                  if (role['page_key'] != 'estimate' &&
                      !(role['role_number'] == 1 &&
                          role['page_key'] == 'cover'))
                    IconButton(
                      tooltip: 'حذف',
                      onPressed: () => _deleteRole(role),
                      icon: const Icon(Icons.delete_outline),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
