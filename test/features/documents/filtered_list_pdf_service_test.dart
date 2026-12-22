import 'package:flutter_test/flutter_test.dart';
import 'package:tankhah/features/documents/screens/filtered_list_pdf_service.dart';

void main() {
  test('uses the default printable columns when no setting exists', () {
    final selected = FilteredListPdfService.selectedFieldKeys(
      const {},
      'documents',
    );

    expect(selected, contains('document_number'));
    expect(selected, contains('person_name'));
    expect(selected, contains('total_amount'));
    expect(selected, isNot(contains('payment_date')));
  });

  test('loads only known configured printable columns', () {
    final selected = FilteredListPdfService.selectedFieldKeys(
      const {
        FilteredListPdfService.documentsSettingKey:
            'person_name,unknown_field,document_date',
      },
      'documents',
    );

    expect(selected, {'person_name', 'document_date'});
  });

  test('an explicitly empty selection stays empty', () {
    final selected = FilteredListPdfService.selectedFieldKeys(
      const {FilteredListPdfService.workItemsSettingKey: ''},
      'work_items',
    );

    expect(selected, isEmpty);
  });

  test('uses separate printable page sizes for each list', () {
    const settings = {
      FilteredListPdfService.documentsPaperSizeSettingKey: 'a3',
      FilteredListPdfService.workItemsPaperSizeSettingKey: 'letter',
      'pdf.paper_size': 'a5',
    };

    expect(
      FilteredListPdfService.selectedPaperSize(settings, 'documents'),
      'a3',
    );
    expect(
      FilteredListPdfService.selectedPaperSize(settings, 'work_items'),
      'letter',
    );
  });

  test('falls back to the shared PDF paper size for older settings', () {
    expect(
      FilteredListPdfService.selectedPaperSize(
        const {'pdf.paper_size': 'a5'},
        'documents',
      ),
      'a5',
    );
    expect(
      FilteredListPdfService.selectedPaperSize(const {}, 'work_items'),
      'a4',
    );
  });

  test('ignores unsupported per-list paper sizes', () {
    expect(
      FilteredListPdfService.selectedPaperSize(
        const {
          FilteredListPdfService.documentsPaperSizeSettingKey: 'unsupported',
          'pdf.paper_size': 'a3',
        },
        'documents',
      ),
      'a3',
    );
  });

  test('uses separate list titles and falls back for blank titles', () {
    expect(
      FilteredListPdfService.selectedTitle(
        const {
          FilteredListPdfService.documentsTitleSettingKey: 'گزارش اسناد',
        },
        'documents',
      ),
      'گزارش اسناد',
    );
    expect(
      FilteredListPdfService.selectedTitle(
        const {FilteredListPdfService.workItemsTitleSettingKey: '  '},
        'work_items',
      ),
      'فهرست خدمات و خریدها',
    );
  });

  test('selects portrait or landscape page format independently per list', () {
    const settings = {
      FilteredListPdfService.documentsOrientationSettingKey: 'portrait',
      FilteredListPdfService.workItemsOrientationSettingKey: 'landscape',
    };
    final documentFormat = FilteredListPdfService.pageFormat(
      settings,
      'documents',
    );
    final workItemFormat = FilteredListPdfService.pageFormat(
      settings,
      'work_items',
    );

    expect(documentFormat.height, greaterThan(documentFormat.width));
    expect(workItemFormat.width, greaterThan(workItemFormat.height));
  });

  test('keeps shaped fonts alive until the PDF bytes are generated', () async {
    final bytes = await FilteredListPdfService.buildListPdf(
      listKey: 'documents',
      title: 'فهرست اسناد صادرشده',
      rows: [
        {
          'document_number': '۱',
          'person_name': 'ذینفع نمونه',
        },
      ],
      fieldKeys: {'document_number', 'person_name'},
      settings: const {
        'pdf.report.heading.font': 'titr',
        'pdf.report.table.header.font': 'titr',
        'pdf.report.table.body.font': 'titr',
      },
    );

    expect(bytes, isNotEmpty);
  });
}
