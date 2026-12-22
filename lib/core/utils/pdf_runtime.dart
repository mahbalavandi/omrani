import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:tankhah/core/utils/pdf_font_catalog.dart';

/// کش فونت‌ها: هر فونت فقط یک بار از asset خوانده می‌شود و بایت‌های آن
/// (که به Isolate قابل ارسال است) نگه داشته می‌شود.
class PdfFontStore {
  PdfFontStore._();

  static final _cache = <String, Future<Uint8List>>{};

  static Future<Uint8List> bytes(String key) {
    return _cache.putIfAbsent(key, () => _read(key)).catchError((
      Object error,
      StackTrace stackTrace,
    ) {
      _cache.remove(key); // خطا را کش نکن
      Error.throwWithStackTrace(error, stackTrace);
    });
  }

  /// چند فونت را هم‌زمان (موازی) و بدون تکرار بارگذاری می‌کند.
  static Future<Map<String, Uint8List>> load(Iterable<String> keys) async {
    final distinct = keys.toSet().toList(growable: false);
    final loaded = await Future.wait(distinct.map(bytes));
    return {for (var i = 0; i < distinct.length; i++) distinct[i]: loaded[i]};
  }

  static Future<Uint8List> _read(String key) async {
    final asset = documentPdfFontAssets[key];
    if (asset == null) {
      throw StateError('فونت PDF «$key» در فهرست فونت\u200Cها وجود ندارد.');
    }
    final data = await rootBundle.load(asset);
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }
}

/// ساخت PDF کار سنگین و CPU-bound است (چیدمان، فشرده‌سازی، درج فونت).
/// با اجرا در Isolate جداگانه رابط کاربری در حین تولید PDF قفل نمی‌شود.
///
/// ورودی‌های [job] باید قابل ارسال به Isolate باشند (رشته، عدد، Map/List ساده،
/// Uint8List)؛ شیٔ فونت `pw.Font` را داخل خود Isolate از بایت‌ها بسازید.
Future<T> runPdfJob<T>(FutureOr<T> Function() job) => Isolate.run(job);
