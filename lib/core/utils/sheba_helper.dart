import 'currency_formatter.dart';

const _shebaBankNames = <String, String>{
  '012': 'بانک ملت',
  '013': 'بانک رفاه',
  '014': 'بانک مسکن',
  '015': 'بانک سپه',
  '016': 'بانک کشاورزی',
  '017': 'بانک ملی',
  '018': 'بانک تجارت',
  '019': 'بانک صادرات',
  '020': 'بانک توسعه صادرات',
  '021': 'پست بانک',
  '022': 'بانک توسعه تعاون',
  '054': 'بانک پارسیان',
  '055': 'بانک اقتصاد نوین',
  '056': 'بانک سامان',
  '057': 'بانک پاسارگاد',
  '058': 'بانک سرمایه',
  '059': 'بانک سینا',
  '060': 'بانک مهر ایران',
  '061': 'بانک شهر',
  '064': 'بانک گردشگری',
  '066': 'بانک دی',
  '069': 'بانک ایران زمین',
  '070': 'بانک رسالت',
  '075': 'بانک ملل',
  '078': 'بانک خاورمیانه',
};

String? bankNameFromSheba(String sheba) {
  final normalized = normalizeDigits(sheba)
      .toUpperCase()
      .replaceAll(RegExp(r'[\s-]'), '');
  if (!normalized.startsWith('IR') || normalized.length < 7) return null;

  final bankCode = normalized.substring(4, 7);
  if (!RegExp(r'^\d{3}$').hasMatch(bankCode)) return null;
  return _shebaBankNames[bankCode];
}
