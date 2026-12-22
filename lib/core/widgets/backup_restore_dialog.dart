import 'dart:io';
import 'dart:convert';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart' as fp;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:open_filex/open_filex.dart';
import 'package:share_plus/share_plus.dart';

import '../database/database_service.dart';

class BackupRestoreDialog extends StatefulWidget {
  final VoidCallback onDatabaseRestored;

  const BackupRestoreDialog({super.key, required this.onDatabaseRestored});

  @override
  State<BackupRestoreDialog> createState() => _BackupRestoreDialogState();
}

class _BackupRestoreDialogState extends State<BackupRestoreDialog> {
  bool _isBusy = false;
  String? _dbPath;

  @override
  void initState() {
    super.initState();
    _loadPath();
  }

  Future<void> _loadPath() async {
    final path = await DatabaseService.instance.getDatabaseFilePath();
    if (mounted) setState(() => _dbPath = path);
  }

  Future<void> _handleBackup() async {
    setState(() => _isBusy = true);

    try {
      final timestamp = intl.DateFormat(
        'yyyy-MM-dd_HH-mm',
      ).format(DateTime.now());

      final defaultFileName = 'budget_backup_$timestamp.db';

      // ساخت فایل بکاپ موقت
      final tempDir = await getTemporaryDirectory();
      final tempPath =
          '${tempDir.path}${Platform.pathSeparator}$defaultFileName';

      await DatabaseService.instance.backupDatabaseTo(tempPath);

      // خواندن محتوای فایل بکاپ
      final backupBytes = await File(tempPath).readAsBytes();

      // باز کردن پنجره انتخاب محل ذخیره
      final outputUri = await fp.FilePicker.saveFile(
        dialogTitle: 'انتخاب محل ذخیره فایل پشتیبان',
        fileName: defaultFileName,
        bytes: backupBytes,
      );

      if (outputUri == null) {
        return;
      }
      final settings = await DatabaseService.instance.getAppSettings();
      if (settings['backup.share_file'] == 'true') {
        await SharePlus.instance.share(
          ShareParams(
            files: [
              XFile.fromData(
                backupBytes,
                name: defaultFileName,
                mimeType: 'application/octet-stream',
              ),
            ],
          ),
        );
      }
      if (settings['backup.open_folder_after_export'] == 'true') {
        final savedFile = _fileForUri(outputUri);
        await OpenFilex.open(savedFile.parent.path);
      }

      if (mounted) {
        Navigator.pop(context);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'پشتیبان‌گیری با موفقیت انجام شد:\n${outputUri.toString()}',
            ),
            backgroundColor: Colors.green.shade700,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطا در پشتیبان‌گیری: $e'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  Future<void> _handleSettingsBackup() async {
    setState(() => _isBusy = true);
    try {
      final settings = await DatabaseService.instance.getAppSettings();
      final timestamp = intl.DateFormat(
        'yyyy-MM-dd_HH-mm',
      ).format(DateTime.now());
      final fileName = 'budget_settings_$timestamp.json';
      final bytes = Uint8List.fromList(
        utf8.encode(const JsonEncoder.withIndent('  ').convert(settings)),
      );
      final saved = await fp.FilePicker.saveFile(
        dialogTitle: 'ذخیره پشتیبان تنظیمات',
        fileName: fileName,
        bytes: bytes,
      );
      if (saved == null) return;
      final current = await DatabaseService.instance.getAppSettings();
      if (current['backup.share_file'] == 'true') {
        await SharePlus.instance.share(
          ShareParams(
            files: [
              XFile.fromData(
                bytes,
                name: fileName,
                mimeType: 'application/json',
              ),
            ],
          ),
        );
      }
      if (current['backup.open_folder_after_export'] == 'true') {
        await OpenFilex.open(_fileForUri(saved).parent.path);
      }
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('پشتیبان تنظیمات با موفقیت ذخیره شد.'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطا در پشتیبان تنظیمات: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  File _fileForUri(Uri uri) {
    if (uri.scheme != 'file') {
      throw StateError('فایل ذخیره‌شده مسیر محلی قابل بازکردن ندارد: $uri');
    }
    return File(uri.toFilePath());
  }

  Future<void> _handleSettingsRestore() async {
    setState(() => _isBusy = true);
    try {
      final picked = await fp.FilePicker.pickFile(
        dialogTitle: 'انتخاب فایل تنظیمات (.json)',
        type: fp.FileType.custom,
        allowedExtensions: ['json'],
      );
      if (picked?.path == null) return;
      final data = jsonDecode(await File(picked!.path!).readAsString()) as Map;
      final settings = data.map(
        (key, value) => MapEntry(key.toString(), value.toString()),
      );
      await DatabaseService.instance.saveAppSettings(settings);
      widget.onDatabaseRestored();
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تنظیمات با موفقیت بازیابی شدند.'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطا در بازیابی تنظیمات: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _handleRestore() async {
    // هشدار قبل از بازنویسی اطلاعات فعلی
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              title: const Text('هشدار جایگزینی اطلاعات'),
              content: const Text(
                'با بازیابی فایل پشتیبان، تمامی اطلاعات فعلی برنامه حذف و با اطلاعات فایل بکاپ جایگزین می‌شوند. آیا ادامه می‌دهید؟',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('انصراف'),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.orange.shade800,
                  ),
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('بله، بازیابی شود'),
                ),
              ],
            ),
          ),
    );

    if (confirm != true) return;

    setState(() => _isBusy = true);

    try {
      // انتخاب فایل بکاپ
      final pickedFile = await fp.FilePicker.pickFile(
        dialogTitle: 'انتخاب فایل پشتیبان (.db)',
        type: fp.FileType.custom,
        allowedExtensions: ['db'],
      );

      // کاربر پنجره انتخاب فایل را لغو کرده است
      if (pickedFile == null) {
        return;
      }

      final pickedPath = pickedFile.path;

      if (pickedPath == null) {
        throw Exception('مسیر فایل انتخاب‌شده قابل دسترسی نیست.');
      }

      // بازیابی اطلاعات
      await DatabaseService.instance.restoreDatabaseFrom(pickedPath);

      widget.onDatabaseRestored();

      if (mounted) {
        Navigator.pop(context);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              'اطلاعات با موفقیت بازیابی و بارگذاری مجدد شد.',
            ),
            backgroundColor: Colors.green.shade700,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطا در بازیابی بکاپ: $e'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dialogWidth = math.min(440.0, MediaQuery.sizeOf(context).width - 48);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        title: const Row(
          children: [
            Icon(Icons.backup, color: Colors.indigo),
            SizedBox(width: 8),
            Expanded(child: Text('پشتیبان‌گیری و بازیابی اطلاعات')),
          ],
        ),
        content: SizedBox(
          width: dialogWidth,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'فایل پشتیبان شامل تمام سال‌های مالی، طرح‌ها، پروژه‌ها، تخصیص‌ها، اشخاص، حساب‌ها و اسناد صادرشده است و بین نسخه ویندوز و موبایل کاملاً قابل انتقال است.',
                style: TextStyle(fontSize: 13),
              ),
              if (_dbPath != null) ...[
                const SizedBox(height: 12),
                Text(
                  'مسیر فعلی دیتابیس:\n$_dbPath',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
                ),
              ],
              if (_isBusy) ...[
                const SizedBox(height: 16),
                const LinearProgressIndicator(),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: _isBusy ? null : () => Navigator.pop(context),
            child: const Text('بستن'),
          ),
          PopupMenuButton<String>(
            enabled: !_isBusy,
            tooltip: 'پشتیبان تنظیمات',
            onSelected: (action) {
              if (action == 'restore') {
                _handleSettingsRestore();
              } else {
                _handleSettingsBackup();
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'restore',
                child: Text('بازیابی تنظیمات JSON'),
              ),
              PopupMenuItem(
                value: 'backup',
                child: Text('بکاپ تنظیمات JSON'),
              ),
            ],
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.settings_backup_restore),
                  SizedBox(width: 6),
                  Text('تنظیمات'),
                ],
              ),
            ),
          ),
          OutlinedButton.icon(
            onPressed: _isBusy ? null : _handleRestore,
            icon: const Icon(Icons.restore),
            label: const Text('بازیابی از فایل بکاپ'),
          ),
          FilledButton.icon(
            onPressed: _isBusy ? null : _handleBackup,
            icon: const Icon(Icons.save_alt),
            label: const Text('تهیه فایل بکاپ'),
          ),
        ],
      ),
    );
  }
}

class BackupRestoreAction extends StatelessWidget {
  final VoidCallback onDatabaseRestored;

  const BackupRestoreAction({super.key, required this.onDatabaseRestored});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'پشتیبان‌گیری و بازیابی دیتابیس',
      icon: const Icon(Icons.backup_outlined),
      onPressed: () {
        showDialog<void>(
          context: context,
          builder:
              (_) =>
                  BackupRestoreDialog(onDatabaseRestored: onDatabaseRestored),
        );
      },
    );
  }
}
