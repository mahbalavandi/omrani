import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;
import 'package:tankhah/core/utils/currency_formatter.dart';

Future<void> showPurchaseReceiptSummaryDialog(
  BuildContext context,
  Map<String, dynamic> receipt, {
  required String title,
}) async {
  final rows = (receipt['rows'] as List? ?? const [])
      .whereType<Map>()
      .map((row) => Map<String, dynamic>.from(row))
      .toList();
  final amountFormat = intl.NumberFormat('#,###');
  double amount(dynamic value) => value is num
      ? value.toDouble()
      : parseCurrencyAmount(value?.toString() ?? '') ?? 0;
  double baseAmount(Map<String, dynamic> row) {
    final storedAmount = row['amount'];
    if (storedAmount != null) return amount(storedAmount);
    return amount(row['quantity']) * amount(row['unit_rate']);
  }

  final total = rows.fold<double>(0, (sum, row) {
    return sum +
        baseAmount(row) +
        amount(row['vat_amount']) +
        amount(row['charges_amount']) -
        amount(row['discount_amount']);
  });
  final screenSize = MediaQuery.sizeOf(context);

  await showDialog<void>(
    context: context,
    builder: (dialogContext) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title),
            Text(
              'شماره: ${receipt['number'] ?? '—'}'
              ' | تاریخ: ${receipt['date'] ?? '—'}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            Text(
              'جمع کل قبض: ${amountFormat.format(total)} ریال',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: SizedBox(
          width: math.min(screenSize.width * 0.9, 1100),
          height: math.min(screenSize.height * 0.65, 560),
          child: rows.isEmpty
              ? const Center(child: Text('ردیفی برای نمایش وجود ندارد.'))
              : SingleChildScrollView(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text('ردیف')),
                        DataColumn(label: Text('نام و مشخصات جنس')),
                        DataColumn(label: Text('کد جنس')),
                        DataColumn(label: Text('مقدار')),
                        DataColumn(label: Text('واحد')),
                        DataColumn(label: Text('کد واحد')),
                        DataColumn(label: Text('نرخ واحد (ریال)')),
                        DataColumn(label: Text('مبلغ پایه (ریال)')),
                        DataColumn(label: Text('مالیات (ریال)')),
                        DataColumn(label: Text('عوارض (ریال)')),
                        DataColumn(label: Text('تخفیف (ریال)')),
                        DataColumn(label: Text('جمع (ریال)')),
                      ],
                      rows: [
                        for (var index = 0; index < rows.length; index++)
                          DataRow(
                            cells: [
                              DataCell(Text('${index + 1}')),
                              DataCell(Text('${rows[index]['name'] ?? ''}')),
                              DataCell(Text('${rows[index]['code'] ?? ''}')),
                              DataCell(
                                Text('${rows[index]['quantity'] ?? ''}'),
                              ),
                              DataCell(Text('${rows[index]['unit'] ?? ''}')),
                              DataCell(
                                Text('${rows[index]['unit_code'] ?? ''}'),
                              ),
                              DataCell(
                                Text(
                                  amountFormat.format(
                                    amount(rows[index]['unit_rate']),
                                  ),
                                ),
                              ),
                              DataCell(
                                Text(
                                  amountFormat.format(
                                    baseAmount(rows[index]),
                                  ),
                                ),
                              ),
                              DataCell(
                                Text(
                                  amountFormat.format(
                                    amount(rows[index]['vat_amount']),
                                  ),
                                ),
                              ),
                              DataCell(
                                Text(
                                  amountFormat.format(
                                    amount(rows[index]['charges_amount']),
                                  ),
                                ),
                              ),
                              DataCell(
                                Text(
                                  amountFormat.format(
                                    amount(rows[index]['discount_amount']),
                                  ),
                                ),
                              ),
                              DataCell(
                                Text(
                                  amountFormat.format(
                                    baseAmount(rows[index]) +
                                        amount(rows[index]['vat_amount']) +
                                        amount(rows[index]['charges_amount']) -
                                        amount(rows[index]['discount_amount']),
                                  ),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('بستن'),
          ),
        ],
      ),
    ),
  );
}
