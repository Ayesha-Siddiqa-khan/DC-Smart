import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../domain/report_model.dart';

/// Genuine selectable-text A4 PDF. Every visible string is 12 pt or larger,
/// every table column heading is centred, and headings repeat on each page.
class PdfReportRenderer {
  const PdfReportRenderer();

  static const double _minFont = 12;
  static final PdfColor _green = PdfColor.fromInt(0xFF0F6B3F);
  static final PdfColor _ink = PdfColor.fromInt(0xFF1B1B1B);
  static final PdfColor _line = PdfColor.fromInt(0xFFB9C6BD);

  Future<List<int>> render(ReportModel model) async {
    final document = pw.Document(
      theme: pw.ThemeData.withFont(
        base: pw.Font.helvetica(),
        bold: pw.Font.helveticaBold(),
      ),
      title: 'DC Smart valuation worksheet',
      author: 'DC Smart',
      creator: 'DC Smart',
    );

    final headings = pw.Table(
      border: pw.TableBorder.all(color: _line, width: 0.5),
      columnWidths: const {
        0: pw.FlexColumnWidth(0.62),
        1: pw.FlexColumnWidth(0.38),
      },
      children: [
        pw.TableRow(
          decoration: pw.BoxDecoration(color: PdfColor.fromInt(0xFFEAF2EC)),
          children: [_heading('Particulars'), _heading('Value')],
        ),
      ],
    );

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(
          15 * PdfPageFormat.mm,
          15 * PdfPageFormat.mm,
          15 * PdfPageFormat.mm,
          15 * PdfPageFormat.mm,
        ),
        header: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  ReportModel.title,
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                    color: _green,
                  ),
                ),
                pw.Text(
                  model.dateLine,
                  style: pw.TextStyle(fontSize: _minFont, color: _ink),
                ),
              ],
            ),
            pw.SizedBox(height: 2),
            pw.Text(
              _ascii(ReportModel.subtitle),
              style: pw.TextStyle(fontSize: _minFont, color: _ink),
            ),
            pw.Text(
              'Worksheet ${model.snapshot.id}',
              style: pw.TextStyle(fontSize: _minFont, color: _ink),
            ),
            pw.SizedBox(height: 6),
            headings,
            pw.SizedBox(height: 8),
          ],
        ),
        footer: (context) => pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'Estimate only. Verify the source page before official use.',
              style: pw.TextStyle(fontSize: _minFont, color: _ink),
            ),
            pw.Text(
              'Page ${context.pageNumber} of ${context.pagesCount}',
              style: pw.TextStyle(fontSize: _minFont, color: _ink),
            ),
          ],
        ),
        build: (context) {
          final content = <pw.Widget>[];
          for (final section in model.sections) {
            content.add(pw.SizedBox(height: 4));
            content.add(_sectionHeading(section.title));
            content.add(_table(section));
          }
          content.add(pw.SizedBox(height: 10));
          content.add(_sectionHeading('Notes'));
          for (final note in model.notes) {
            content.add(
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    '-  ',
                    style: pw.TextStyle(fontSize: _minFont, color: _ink),
                  ),
                  pw.Expanded(
                    child: pw.Text(
                      _ascii(note),
                      style: pw.TextStyle(fontSize: _minFont, color: _ink),
                    ),
                  ),
                ],
              ),
            );
          }
          content.add(pw.SizedBox(height: 8));
          content.add(
            pw.Text(
              'Source hash: ${model.snapshot.sourceHash}',
              style: pw.TextStyle(fontSize: _minFont, color: _ink),
            ),
          );
          return content;
        },
      ),
    );

    return document.save();
  }

  pw.Widget _sectionHeading(String title) => pw.Container(
    width: double.infinity,
    padding: const pw.EdgeInsets.symmetric(vertical: 4),
    child: pw.Text(
      title.toUpperCase(),
      style: pw.TextStyle(
        fontSize: _minFont,
        fontWeight: pw.FontWeight.bold,
        color: _green,
      ),
    ),
  );

  pw.Widget _table(ReportSection section) {
    return pw.Table(
      border: pw.TableBorder.all(color: _line, width: 0.5),
      columnWidths: const {
        0: pw.FlexColumnWidth(0.62),
        1: pw.FlexColumnWidth(0.38),
      },
      children: [
        for (final field in section.fields)
          pw.TableRow(
            children: [
              pw.Padding(
                padding: const pw.EdgeInsets.all(4),
                child: pw.Text(
                  _ascii(field.label),
                  style: pw.TextStyle(fontSize: _minFont, color: _ink),
                ),
              ),
              pw.Padding(
                padding: const pw.EdgeInsets.all(4),
                child: pw.Text(
                  _ascii(field.value),
                  textAlign: field.amount
                      ? pw.TextAlign.right
                      : pw.TextAlign.left,
                  style: pw.TextStyle(
                    fontSize: _minFont,
                    color: _ink,
                    fontWeight: field.amount
                        ? pw.FontWeight.bold
                        : pw.FontWeight.normal,
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }

  pw.Widget _heading(String text) => pw.Padding(
    padding: const pw.EdgeInsets.all(4),
    child: pw.Text(
      _ascii(text),
      textAlign: pw.TextAlign.center,
      style: pw.TextStyle(
        fontSize: _minFont,
        fontWeight: pw.FontWeight.bold,
        color: _green,
      ),
    ),
  );

  /// Built-in Helvetica supports WinAnsi/ASCII only; replace characters that
  /// would otherwise drop out as missing glyphs.
  static String _ascii(String text) => text
      .replaceAll('\u2014', '-')
      .replaceAll('\u2013', '-')
      .replaceAll('\u2022', '-')
      .replaceAll('\u2018', "'")
      .replaceAll('\u2019', "'")
      .replaceAll('\u201C', '"')
      .replaceAll('\u201D', '"')
      .replaceAll('\u2026', '...');
}
