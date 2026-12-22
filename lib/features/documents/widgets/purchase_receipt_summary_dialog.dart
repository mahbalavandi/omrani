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

  double rowTotal(Map<String, dynamic> row) =>
      baseAmount(row) +
      amount(row['vat_amount']) +
      amount(row['charges_amount']) -
      amount(row['discount_amount']);

  final total = rows.fold<double>(0, (sum, row) => sum + rowTotal(row));
  final screenSize = MediaQuery.sizeOf(context);

  await showDialog<void>(
    context: context,
    builder: (dialogContext) {
      final colors = Theme.of(dialogContext).colorScheme;
      const columnWidths = {
        0: FlexColumnWidth(0.45),
        1: FlexColumnWidth(1.7),
        2: FlexColumnWidth(0.9),
        3: FlexColumnWidth(1.55),
        4: FlexColumnWidth(1.05),
      };

      TableRow tableRow(List<String> values, {bool header = false, int? index}) {
        return TableRow(
          decoration: BoxDecoration(
            color: header
                ? colors.surfaceContainerHighest
                : index!.isEven
                ? colors.surfaceContainerLow
                : colors.surface,
          ),
          children: [
            for (final value in values)
              Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  value,
                  softWrap: true,
                  textAlign: TextAlign.right,
                  style: header
                      ? Theme.of(dialogContext).textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        )
                      : Theme.of(dialogContext).textTheme.bodySmall,
                ),
              ),
          ],
        );
      }

      final header = Table(
        columnWidths: columnWidths,
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        border: TableBorder(
          horizontalInside: BorderSide(color: colors.outlineVariant),
          bottom: BorderSide(color: colors.outlineVariant),
        ),
        children: [
          tableRow(
            const [
              'ردیف',
              'نام و مشخصات جنس',
              'مقدار و واحد',
              'جزئیات مبلغ (ریال)',
              'جمع کل ردیف (ریال)',
            ],
            header: true,
          ),
        ],
      );

      return Directionality(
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
                style: Theme.of(dialogContext).textTheme.bodyMedium,
              ),
              Text(
                'جمع کل قبض: ${amountFormat.format(total)} ریال',
                style: Theme.of(dialogContext).textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: SizedBox(
            width: math.min(screenSize.width * 0.9, 1100),
            height: math.min(screenSize.height * 0.65, 560),
            child: Column(
              children: [
                header,
                const SizedBox(height: 2),
                Expanded(
                  child: rows.isEmpty
                      ? const Center(
                          child: Text('ردیفی برای نمایش وجود ندارد.'),
                        )
                      : SingleChildScrollView(
                          child: Table(
                            columnWidths: columnWidths,
                            defaultVerticalAlignment:
                                TableCellVerticalAlignment.middle,
                            border: TableBorder(
                              horizontalInside: BorderSide(
                                color: colors.outlineVariant,
                              ),
                              bottom: BorderSide(
                                color: colors.outlineVariant,
                              ),
                            ),
                            children: [
                              for (var index = 0; index < rows.length; index++)
                                tableRow(
                                  [
                                    '${index + 1}',
                                    [
                                      rows[index]['name']?.toString() ?? '—',
                                      if ((rows[index]['code']
                                                  ?.toString()
                                                  .trim() ??
                                              '')
                                          .isNotEmpty)
                                        'کد: ${rows[index]['code']}',
                                    ].join('\n'),
                                    [
                                      'مقدار: ${rows[index]['quantity'] ?? '—'}',
                                      'واحد: ${rows[index]['unit'] ?? '—'}',
                                      if ((rows[index]['unit_code']
                                                  ?.toString()
                                                  .trim() ??
                                              '')
                                          .isNotEmpty)
                                        'کد واحد: ${rows[index]['unit_code']}',
                                    ].join('\n'),
                                    [
                                      'نرخ واحد: ${amountFormat.format(amount(rows[index]['unit_rate']))}',
                                      'پایه: ${amountFormat.format(baseAmount(rows[index]))}',
                                      'مالیات: ${amountFormat.format(amount(rows[index]['vat_amount']))}',
                                      'عوارض: ${amountFormat.format(amount(rows[index]['charges_amount']))}',
                                      'تخفیف: ${amountFormat.format(amount(rows[index]['discount_amount']))}',
                                    ].join('\n'),
                                    amountFormat.format(rowTotal(rows[index])),
                                  ],
                                  index: index,
                                ),
                            ],
                          ),
                        ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('بستن'),
            ),
          ],
        ),
      );
    },
  );
}
