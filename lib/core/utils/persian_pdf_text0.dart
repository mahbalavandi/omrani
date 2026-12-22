// ignore_for_file: implementation_imports

import 'package:pdf/widgets.dart' as pw;
// This is the same shaping routine used by pdf when its Arabic mode is enabled.
import 'package:pdf/src/pdf/font/arabic.dart' as arabic;

final _arabicContentPattern = RegExp(
  r'[\u0600-\u06ff\u0750-\u077f\u08a0-\u08ff]',
);

String shapePersianPdfText(String value) {
  final normalized = value
      .replaceAll('\r\n', '\n')
      .replaceAll('\r', '\n')
      .replaceAll('\u200d', '')
      .replaceAll(
        RegExp(r'[\u200b\u200e\u200f\u202a-\u202e\u2066-\u2069]'),
        '',
      );

  return normalized
      .split('\n')
      .map((line) {
        final shaped = _arabicContentPattern.hasMatch(line)
            ? arabic.convert(line)
            : line;
        return shaped.replaceAll('\u200c', '');
      })
      .join('\n');
}

pw.RichText persianPdfText(
  String value,
  pw.Font font, {
  double fontSize = 9,
  pw.TextAlign textAlign = pw.TextAlign.right,
}) {
  return pw.RichText(
    text: pw.TextSpan(
      children: persianPdfTextSpans(
        value,
        pw.TextStyle(font: font, fontSize: fontSize),
      ),
    ),
    textAlign: textAlign,
    textDirection: pw.TextDirection.ltr,
  );
}

List<pw.TextSpan> persianPdfTextSpans(String value, pw.TextStyle style) => [
  pw.TextSpan(text: shapePersianPdfText(value), style: style),
];
