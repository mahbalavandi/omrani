import 'package:flutter/services.dart';

String normalizeDigits(String value) {
  const persianDigits = '۰۱۲۳۴۵۶۷۸۹';
  const arabicDigits = '٠١٢٣٤٥٦٧٨٩';
  final normalized = StringBuffer();

  for (final character in value.runes) {
    final digit = String.fromCharCode(character);
    final persianIndex = persianDigits.indexOf(digit);
    final arabicIndex = arabicDigits.indexOf(digit);
    if (persianIndex >= 0) {
      normalized.write(persianIndex);
    } else if (arabicIndex >= 0) {
      normalized.write(arabicIndex);
    } else {
      normalized.write(digit);
    }
  }

  return normalized.toString();
}

double? parseCurrencyAmount(String value) {
  final normalized = normalizeDigits(value)
      .replaceAll(',', '')
      .replaceAll('٬', '')
      .replaceAll('٫', '.')
      .replaceAll(' ', '')
      .trim();
  final amount = double.tryParse(normalized);
  return amount != null && amount.isFinite ? amount : null;
}

String formatShebaForDisplay(String value) {
  final normalized = normalizeDigits(value)
      .toUpperCase()
      .replaceAll(RegExp(r'[^A-Z0-9]'), '');
  if (!normalized.startsWith('IR')) return value;
  final digits = normalized.substring(2);
  final groups = <String>[];
  for (var index = 0; index < digits.length; index += 4) {
    groups.add(
      digits.substring(index, (index + 4).clamp(0, digits.length).toInt()),
    );
  }
  return 'IR${groups.isEmpty ? '' : ' ${groups.join(' ')}'}';
}

bool isValidIranianSheba(String value, {int digitCount = 24}) {
  final normalized = normalizeDigits(value)
      .toUpperCase()
      .replaceAll(RegExp(r'[\s-]'), '');
  return RegExp('^IR[0-9]{$digitCount}\$').hasMatch(normalized);
}

class ThousandsSeparatorInputFormatter extends TextInputFormatter {
  final bool allowNegative;

  const ThousandsSeparatorInputFormatter({this.allowNegative = false});

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final normalized = normalizeDigits(newValue.text);
    final isNegative = allowNegative && normalized.trimLeft().startsWith('-');
    final digits = normalized.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) {
      return TextEditingValue(
        text: isNegative ? '-' : '',
        selection: TextSelection.collapsed(offset: isNegative ? 1 : 0),
      );
    }

    final cursorOffset = newValue.selection.baseOffset
        .clamp(0, newValue.text.length)
        .toInt();
    final digitsBeforeCursor = normalizeDigits(
      newValue.text.substring(0, cursorOffset),
    ).replaceAll(RegExp(r'\D'), '').length;
    final groupedDigits = digits.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
    final formatted = '${isNegative ? '-' : ''}$groupedDigits';
    var formattedCursor = isNegative ? 1 : 0;
    var digitsCounted = 0;
    while (formattedCursor < formatted.length &&
        digitsCounted < digitsBeforeCursor) {
      if (RegExp(r'\d').hasMatch(formatted[formattedCursor])) digitsCounted++;
      formattedCursor++;
    }
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formattedCursor),
    );
  }
}

class ShebaInputFormatter extends TextInputFormatter {
  final int digitCount;

  const ShebaInputFormatter({this.digitCount = 24});

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final normalized = normalizeDigits(newValue.text).toUpperCase();
    final beforeCursor = normalized.substring(
      0,
      newValue.selection.baseOffset.clamp(0, normalized.length),
    );
    final digitsBeforeCursor = beforeCursor
        .replaceAll(RegExp(r'[^0-9]'), '')
        .length;
    var digits = normalized.replaceAll(RegExp(r'[^0-9]'), '');
    if (normalized.startsWith('IR')) {
      digits = normalized.substring(2).replaceAll(RegExp(r'[^0-9]'), '');
    }
    if (digits.length > digitCount) digits = digits.substring(0, digitCount);

    final groups = <String>[];
    for (var index = 0; index < digits.length; index += 4) {
      groups.add(
        digits.substring(index, (index + 4).clamp(0, digits.length).toInt()),
      );
    }
    final text = 'IR${groups.isEmpty ? '' : ' ${groups.join(' ')}'}';
    final targetDigitCount = digitsBeforeCursor.clamp(0, digits.length).toInt();
    var cursor = 2;
    var found = 0;
    while (cursor < text.length && found < targetDigitCount) {
      if (RegExp(r'\d').hasMatch(text[cursor])) found++;
      cursor++;
    }
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: cursor),
    );
  }
}
