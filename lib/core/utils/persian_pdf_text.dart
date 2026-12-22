import 'package:pdf/pdf.dart';
import 'package:pdf_text_shaper/pdf_text_shaper.dart';
import 'package:pdf/widgets.dart' as pw;

/// نحوهٔ نمایش ارقام در PDF.
///
/// - [keep]   : ارقام همان‌طور که در داده هست (فقط ارقام عربی ٠-٩ به فارسی تبدیل می‌شود)
/// - [persian]: همهٔ ارقام فارسی (۰-۹)
/// - [latin]  : همهٔ ارقام لاتین (0-9)
enum PdfDigits { keep, persian, latin }

/// ابزار یک‌پارچهٔ متن فارسی برای بستهٔ `pdf`.
///
/// متن Unicode را پاک‌سازی می‌کند و شکل‌دهی OpenType و چیدمان را به HarfBuzz
/// از طریق `pdf_text_shaper` می‌سپارد.
///
/// این کلاس هیچ وابستگی به Flutter ندارد و داخل Isolate هم کار می‌کند.
class PersianPdfText {
  const PersianPdfText({
    this.digits = PdfDigits.keep,
    this.swapBrackets = false,
  });

  /// تنظیمات اختیاری از جدول تنظیمات برنامه (اگر کلید نبود، پیش‌فرض‌ها اعمال می‌شود):
  /// - `pdf.digits`           : keep | persian | latin
  /// اعراب و نیم‌فاصله‌ها همیشه حفظ می‌شوند.
  /// - `pdf.swap_brackets`    : true → فقط اگر پرانتزها جابه‌جا دیده شد (راه‌حل اضطراری)
  factory PersianPdfText.fromConfig(Map<String, String> config) {
    return PersianPdfText(
      digits: switch (config['pdf.digits']) {
        'persian' => PdfDigits.persian,
        'latin' => PdfDigits.latin,
        _ => PdfDigits.keep,
      },
      swapBrackets: config['pdf.swap_brackets'] == 'true',
    );
  }

  static const standard = PersianPdfText();

  final PdfDigits digits;

  final bool swapBrackets;

  static final _multiSpace = RegExp(r' {2,}');
  static final _spaceAroundNewline = RegExp(r' *\n *');

  // ---------------------------------------------------------------------------
  // پاک‌سازی متن
  // ---------------------------------------------------------------------------

  /// متن را برای چاپ در PDF آماده می‌کند (تک‌گذر و سریع).
  String prepare(String input) {
    if (input.isEmpty) return input;
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      final mapped = _mapRune(rune);
      if (mapped < 0) continue;
      buffer.writeCharCode(mapped);
    }
    final text = buffer
        .toString()
        .replaceAll(_multiSpace, ' ')
        .replaceAll(_spaceAroundNewline, '\n');
    return text.trim();
  }

  /// -1 یعنی کاراکتر حذف شود.
  int _mapRune(int c) {
    switch (c) {
      // کاراکترهای نامرئی/کنترلی که در فونت گاهی به‌صورت مربع دیده می‌شوند
      case 0x200B: // zero width space
      case 0x200D: // zero width joiner
      case 0x200E: // LRM
      case 0x200F: // RLM
      case 0x061C: // ALM
      case 0xFEFF: // BOM
      case 0x00AD: // soft hyphen
      case 0x0640: // کشیده
        return -1;
      // انواع فاصله → فاصلهٔ معمولی
      case 0x0009:
      case 0x000B:
      case 0x000C:
      case 0x000D:
      case 0x00A0:
      case 0x2002:
      case 0x2003:
      case 0x2007:
      case 0x2009:
      case 0x202F:
        return 0x20;
      // یکسان‌سازی حروف عربی/فارسی
      case 0x064A: // ي
      case 0x0649: // ى
        return 0x06CC; // ی
      case 0x0643: // ك
        return 0x06A9; // ک
      case 0x06BE: // ھ
      case 0x06C1: // ہ
      case 0x06D5: // ە
        return 0x0647; // ه
    }
    if ((c >= 0x202A && c <= 0x202E) || (c >= 0x2066 && c <= 0x2069)) {
      return -1; // کنترل‌های جهت‌دهی دستی
    }
    // ارقام
    if (c >= 0x30 && c <= 0x39) {
      return digits == PdfDigits.persian ? 0x06F0 + (c - 0x30) : c;
    }
    if (c >= 0x0660 && c <= 0x0669) {
      final d = c - 0x0660;
      return digits == PdfDigits.latin ? 0x30 + d : 0x06F0 + d;
    }
    if (c >= 0x06F0 && c <= 0x06F9) {
      return digits == PdfDigits.latin ? 0x30 + (c - 0x06F0) : c;
    }

    if (swapBrackets) {
      switch (c) {
        case 0x28:
          return 0x29;
        case 0x29:
          return 0x28;
        case 0x5B:
          return 0x5D;
        case 0x5D:
          return 0x5B;
        case 0x7B:
          return 0x7D;
        case 0x7D:
          return 0x7B;
        case 0x3C:
          return 0x3E;
        case 0x3E:
          return 0x3C;
        case 0xAB:
          return 0xBB;
        case 0xBB:
          return 0xAB;
      }
    }
    return c;
  }

  // ---------------------------------------------------------------------------
  // ویجت‌ها
  // ---------------------------------------------------------------------------

  /// متن را با شکل‌دهی OpenType و ترتیب راست‌به‌چپ می‌سازد.
  pw.Widget text(
    String value,
    ShapedFont font, {
    double fontSize = 9,
    pw.TextAlign textAlign = pw.TextAlign.right,
    PdfColor? color,
  }) {
    return ShapedText(
      prepare(value),
      language: 'fa',
      style: ShapedTextStyle(
        font: font,
        fontSize: fontSize,
        color: color ?? PdfColors.black,
        direction: ShapedTextDirection.rightToLeft,
        align: switch (textAlign) {
          pw.TextAlign.center => ShapedTextAlign.center,
          pw.TextAlign.left => ShapedTextAlign.end,
          _ => ShapedTextAlign.start,
        },
      ),
    );
  }

  /// ردیف «برچسب: مقدار» راست‌به‌چپ. هر برچسب و هر مقدار پاراگراف مستقل است؛
  /// بنابراین شمارهٔ شبا/کد/تاریخ هرگز با کلمات فارسی قاطی نمی‌شود و فاصلهٔ بعد از
  /// دونقطه هم حذف نمی‌شود.
  ///
  /// [expandLast] برای مقدارهای بلند (مثل شرح سند): مقدار آخر کل عرض باقی‌مانده
  /// را می‌گیرد و در چند خط می‌شکند.
  pw.Widget labelValue(
    List<(String, String)> pairs, {
    required ShapedFont labelFont,
    required ShapedFont valueFont,
    required double labelSize,
    required double valueSize,
    double pairGap = 14,
    bool expandLast = false,
  }) {
    final children = <pw.Widget>[];
    for (var i = 0; i < pairs.length; i++) {
      final (label, value) = pairs[i];
      if (i > 0) children.add(pw.SizedBox(width: pairGap));
      if (label.isNotEmpty) {
        final labelText = label.trimRight().endsWith(':') ? label : '$label:';
        children
          ..add(text(labelText, labelFont, fontSize: labelSize))
          ..add(pw.SizedBox(width: 4));
      }
      final valueWidget = text(value, valueFont, fontSize: valueSize);
      children.add(
        expandLast && i == pairs.length - 1
            ? pw.Expanded(child: valueWidget)
            : valueWidget,
      );
    }
    return pw.Directionality(
      textDirection: pw.TextDirection.rtl,
      child: pw.Row(
        mainAxisSize: expandLast ? pw.MainAxisSize.max : pw.MainAxisSize.min,
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  /// جدول راست‌به‌چپ. ستون‌ها و عرض‌ها را به *ترتیب منطقی* بدهید
  /// (ستون اول = راست‌ترین ستون)؛ معکوس‌سازی داخل همین تابع انجام می‌شود.
  pw.Widget table({
    required List<String> headers,
    required List<List<String>> rows,
    required List<pw.TableColumnWidth> columnWidths,
    required ShapedFont headerFont,
    required double headerSize,
    required ShapedFont bodyFont,
    required double bodySize,
    double borderWidth = 0.5,
    PdfColor borderColor = PdfColors.black,
    pw.EdgeInsets cellPadding = const pw.EdgeInsets.all(3),
    pw.EdgeInsets headerPadding = const pw.EdgeInsets.symmetric(
      horizontal: 3,
      vertical: 6,
    ),
    PdfColor headerColor = PdfColors.grey300,
    bool stripedRows = false,
    bool repeatHeader = false,
  }) {
    final n = headers.length;
    assert(
      columnWidths.length == n,
      'تعداد عرض ستون‌ها باید با تعداد سرستون‌ها برابر باشد',
    );

    pw.Widget cell(
      String value,
      ShapedFont font,
      double size,
      pw.EdgeInsets pad,
    ) {
      return pw.Padding(
        padding: pad,
        child: text(
          value,
          font,
          fontSize: size,
          textAlign: pw.TextAlign.center,
        ),
      );
    }

    final tableRows = <pw.TableRow>[
      pw.TableRow(
        repeat: repeatHeader,
        decoration: pw.BoxDecoration(color: headerColor),
        children: [
          for (final header in headers.reversed)
            cell(header, headerFont, headerSize, headerPadding),
        ],
      ),
      for (var index = 0; index < rows.length; index++)
        pw.TableRow(
          decoration: stripedRows
              ? pw.BoxDecoration(
                  color: index.isOdd ? PdfColors.grey100 : PdfColors.white,
                  border: pw.Border(
                    right: pw.BorderSide(
                      color: index.isOdd ? PdfColors.indigo : PdfColors.teal,
                      width: 1.5,
                    ),
                  ),
                )
              : null,
          children: [
            for (final value in _padRow(rows[index], n).reversed)
              cell(value, bodyFont, bodySize, cellPadding),
          ],
        ),
    ];

    // ستون‌ها را خودمان معکوس کرده‌ایم؛ Directionality چپ‌به‌راست تضمین می‌کند که
    // نسخه‌های جدیدتر pdf دوباره ستون‌ها را برعکس نکنند.
    return pw.Directionality(
      textDirection: pw.TextDirection.ltr,
      child: pw.Table(
        border: pw.TableBorder.all(color: borderColor, width: borderWidth),
        defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
        columnWidths: {for (var i = 0; i < n; i++) i: columnWidths[n - 1 - i]},
        children: tableRows,
      ),
    );
  }

  static List<String> _padRow(List<String> row, int length) {
    if (row.length >= length) return row.sublist(0, length);
    return [...row, for (var i = row.length; i < length; i++) ''];
  }
}

/// Compatibility for the archived PDF service; active services use the
/// HarfBuzz-backed [PersianPdfText.text].
pw.Widget persianPdfText(
  String value,
  pw.Font font, {
  double fontSize = 9,
  pw.TextAlign textAlign = pw.TextAlign.right,
}) {
  return pw.Text(
    PersianPdfText.standard.prepare(value),
    textDirection: pw.TextDirection.rtl,
    textAlign: textAlign,
    style: pw.TextStyle(font: font, fontSize: fontSize),
  );
}
