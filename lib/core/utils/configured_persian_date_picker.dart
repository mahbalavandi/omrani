import 'package:flutter/material.dart';
import 'package:persian_datetime_picker/persian_datetime_picker.dart';
import 'package:tankhah/core/database/database_service.dart';
import 'package:tankhah/core/utils/pdf_font_catalog.dart';

Future<Jalali?> showConfiguredPersianDatePicker({
  required BuildContext context,
  required Jalali initialDate,
  required Jalali firstDate,
  required Jalali lastDate,
  Locale? locale,
  TextDirection? textDirection,
}) async {
  final settings = await DatabaseService.instance.getAppSettings();
  if (!context.mounted) return null;
  TextStyle style(String key, double defaultSize) {
    final font =
        documentPdfFontCatalog[settings['date_picker.$key.font']] ??
        documentPdfFontCatalog['vazirmatn']!;
    final size =
        double.tryParse(settings['date_picker.$key.size'] ?? '') ?? defaultSize;
    return TextStyle(fontFamily: font, fontSize: size);
  }

  return showPersianDatePicker(
    context: context,
    initialDate: initialDate,
    firstDate: firstDate,
    lastDate: lastDate,
    locale: locale,
    textDirection: textDirection,
    builder: (context, child) {
      final theme = Theme.of(context);
      return Theme(
        data: theme.copyWith(
          datePickerTheme: theme.datePickerTheme.copyWith(
            headerHeadlineStyle: style('header', 20),
            weekdayStyle: style('weekday', 12),
            dayStyle: style('day', 14),
            yearStyle: style('year', 14),
          ),
        ),
        child: child!,
      );
    },
  );
}
