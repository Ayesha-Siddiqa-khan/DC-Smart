import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/formatters.dart';
import '../../gazette/domain/models.dart';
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

  // Landscape A4. The fixed columns are wide enough to stay on one line; the
  // property description takes the rest and may wrap.
  static const Map<int, pw.TableColumnWidth> _rateColumns = {
    0: pw.FixedColumnWidth(92),
    1: pw.FlexColumnWidth(),
    2: pw.FixedColumnWidth(188),
    3: pw.FixedColumnWidth(172),
  };

  Future<List<int>> renderRates(
    List<RateRecord> rates, {
    required String date,
    required String source,
    List<String> filters = const [],
  }) async {
    final document = pw.Document(
      theme: pw.ThemeData.withFont(
        base: pw.Font.helvetica(),
        bold: pw.Font.helveticaBold(),
      ),
      title: 'DC Smart rate list',
      author: 'DC Smart',
      creator: 'DC Smart',
    );
    final plain = pw.TextStyle(fontSize: _minFont, color: _ink);
    final bold = plain.copyWith(fontWeight: pw.FontWeight.bold);

    pw.Widget text(String value, [pw.TextStyle? style]) =>
        pw.Text(_ascii(value), style: style ?? plain);

    pw.Widget cell(
      List<pw.Widget> lines, {
      pw.CrossAxisAlignment align = pw.CrossAxisAlignment.start,
    }) => pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 9),
      child: pw.Column(crossAxisAlignment: align, children: lines),
    );

    pw.Widget row(RateRecord rate) => pw.Table(
      border: pw.TableBorder.all(color: _line, width: 0.5),
      columnWidths: _rateColumns,
      children: [
        pw.TableRow(
          children: [
            cell([text('${rate.serial} (p ${rate.pageNo})')]),
            cell([
              text(Formatters.propertyArea(rate.propertyArea), bold),
              pw.SizedBox(height: 4),
              text('${rate.town}, ${rate.revenueCircle}'),
              if (rate.squareNo.isNotEmpty)
                text('Square ${rate.squareDisplay}'),
              if (rate.killaNo.isNotEmpty) text('Killa ${rate.killaDisplay}'),
              if (rate.khasraNo.isNotEmpty)
                text('Khasra ${rate.khasraDisplay}'),
              if (rate.conversionTag) text('Conversion fee'),
              if (rate.structureRateRaw.trim().isNotEmpty) ...[
                pw.SizedBox(height: 4),
                text(
                  'Structure rate (not included): Rs ${rate.structureRateRaw}',
                ),
              ],
            ]),
            cell([
              text(
                [
                  rate.classification,
                  rate.location,
                ].where((value) => value.isNotEmpty).join(', '),
              ),
            ]),
            cell([
              text('Rs ${rate.dcRateRaw} per ${rate.unit.label}', bold),
            ], align: pw.CrossAxisAlignment.end),
          ],
        ),
      ],
    );

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(12 * PdfPageFormat.mm),
        // Every page holds at least one row, so this is never reached.
        maxPages: rates.length + 1,
        header: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'DC Smart rate list - ${rates.length} '
              '${rates.length == 1 ? 'rate' : 'rates'}',
              style: bold.copyWith(fontSize: 16, color: _green),
            ),
            pw.SizedBox(height: 4),
            text(date),
            if (context.pageNumber == 1) ...[
              if (source.isNotEmpty) text(source),
              if (filters.isNotEmpty) ...[
                pw.SizedBox(height: 4),
                text(filters.join('  |  ')),
              ],
            ],
            pw.SizedBox(height: 10),
            pw.Table(
              border: pw.TableBorder.all(color: _line, width: 0.5),
              columnWidths: _rateColumns,
              children: [
                pw.TableRow(
                  decoration: pw.BoxDecoration(
                    color: PdfColor.fromInt(0xFFEAF2EC),
                  ),
                  children: [
                    _heading('SR'),
                    _heading('Property'),
                    _heading('Type'),
                    _heading('DC rate'),
                  ],
                ),
              ],
            ),
          ],
        ),
        footer: (context) => pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'Estimate only. Verify the source page before official use.',
              style: plain,
            ),
            pw.Text(
              'Page ${context.pageNumber} of ${context.pagesCount}',
              style: plain,
            ),
          ],
        ),
        build: (context) => [for (final rate in rates) row(rate)],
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
