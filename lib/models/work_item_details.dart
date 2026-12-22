import 'dart:convert';

enum WorkItemKind { service, purchase }

class WorkItemDetails {
  static WorkItemKind kindFromJson(String? value) {
    if (value == null || value.isEmpty) return WorkItemKind.service;
    final decoded = jsonDecode(value);
    return decoded is Map && decoded['type'] == 'purchase'
        ? WorkItemKind.purchase
        : WorkItemKind.service;
  }

  static List<Map<String, dynamic>> serviceRowsFromJson(String? value) {
    if (value == null || value.isEmpty) return [];
    final decoded = jsonDecode(value);
    if (decoded is! List) {
      throw const FormatException('قالب جزئیات خدمات معتبر نیست.');
    }
    return _mapList(decoded);
  }

  static List<Map<String, dynamic>> purchaseReceiptsFromJson(String? value) {
    if (value == null || value.isEmpty) return [];
    final decoded = jsonDecode(value);
    if (decoded is! Map || decoded['type'] != 'purchase') {
      throw const FormatException('قالب جزئیات خرید معتبر نیست.');
    }
    return _mapList(decoded['receipts']);
  }

  static String encodePurchase(List<Map<String, dynamic>> receipts) =>
      jsonEncode({'type': 'purchase', 'receipts': receipts});

  static double lineTotal(Map<String, dynamic> row) {
    final amount = _amount(row['amount']);
    final vat = _amount(row['vat_amount']);
    final charges = _amount(row['charges_amount']);
    final discount = _amount(row['discount_amount']);
    final total = amount + vat + charges - discount;
    if (!total.isFinite) {
      throw const FormatException('جمع ردیف معتبر نیست.');
    }
    return total;
  }

  static double _amount(dynamic value) {
    if (value == null) return 0;
    if (value is num && value.isFinite) return value.toDouble();
    throw const FormatException('مبلغ ردیف معتبر نیست.');
  }

  static List<Map<String, dynamic>> _mapList(dynamic value) {
    if (value is! List) {
      throw const FormatException('فهرست جزئیات معتبر نیست.');
    }
    return value.map((item) {
      if (item is! Map) {
        throw const FormatException('یک ردیف جزئیات معتبر نیست.');
      }
      return Map<String, dynamic>.from(item);
    }).toList();
  }
}
