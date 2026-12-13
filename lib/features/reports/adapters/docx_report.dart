import 'dart:convert';

import 'package:archive/archive.dart';

import '../domain/report_model.dart';

/// Real OOXML (`.docx`) writer: a minimal but valid OPC package with styles and
/// an editable, repeating table. No HTML is used anywhere.
class DocxReportRenderer {
  const DocxReportRenderer();

  static const String _a4TwipsWidth = '11906';
  static const String _a4TwipsHeight = '16838';
  static const String _labelWidth = '6200';
  static const String _valueWidth = '4006';

  List<int> render(ReportModel model) {
    final archive = Archive();
    void add(String name, String content) {
      final bytes = utf8.encode(content);
      archive.addFile(ArchiveFile(name, bytes.length, bytes));
    }

    add('[Content_Types].xml', _contentTypes);
    add('_rels/.rels', _rootRels);
    add('docProps/core.xml', _coreProperties(model));
    add('word/_rels/document.xml.rels', _documentRels);
    add('word/styles.xml', _styles);
    add('word/document.xml', _document(model));
    final encoded = ZipEncoder().encode(archive);
    return encoded;
  }

  String _document(ReportModel model) {
    final body = StringBuffer();

    void paragraph(String text, {String style = 'Normal', bool bold = false}) {
      body.write('<w:p><w:pPr><w:pStyle w:val="$style"/></w:pPr>');
      body.write('<w:r><w:rPr>');
      body.write('<w:sz w:val="24"/><w:szCs w:val="24"/>');
      if (bold) body.write('<w:b/>');
      body.write(
        '</w:rPr><w:t xml:space="preserve">${_escape(text)}</w:t></w:r></w:p>',
      );
    }

    paragraph(ReportModel.title, style: 'Title', bold: true);
    paragraph(ReportModel.subtitle);
    paragraph('Date / time: ${model.dateLine}');
    paragraph('Worksheet reference: ${model.snapshot.id}');
    paragraph('');

    for (final section in model.sections) {
      paragraph(section.title.toUpperCase(), style: 'Heading1', bold: true);
      body.write(_table(section));
      paragraph('');
    }

    paragraph('Notes', style: 'Heading1', bold: true);
    for (final note in model.notes) {
      paragraph('• $note');
    }
    paragraph('');
    paragraph('Source hash: ${model.snapshot.sourceHash}');
    paragraph('Estimate only. Verify the source page before official use.');

    body.write(
      '<w:sectPr><w:pgSz w:w="$_a4TwipsWidth" w:h="$_a4TwipsHeight"/>'
      '<w:pgMar w:top="850" w:right="850" w:bottom="850" w:left="850" '
      'w:header="425" w:footer="425" w:gutter="0"/></w:sectPr>',
    );

    return '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
        '<w:body>${body.toString()}</w:body></w:document>';
  }

  String _table(ReportSection section) {
    final buffer = StringBuffer();
    buffer.write(
      '<w:tbl><w:tblPr>'
      '<w:tblW w:w="5000" w:type="pct"/>'
      '<w:tblBorders>'
      '${_border('top')}${_border('left')}${_border('bottom')}${_border('right')}'
      '${_border('insideH')}${_border('insideV')}'
      '</w:tblBorders>'
      '<w:tblLayout w:type="fixed"/>'
      '</w:tblPr>',
    );
    buffer.write(
      '<w:tblGrid>'
      '<w:gridCol w:w="$_labelWidth"/><w:gridCol w:w="$_valueWidth"/>'
      '</w:tblGrid>',
    );

    buffer.write('<w:tr><w:trPr><w:tblHeader/></w:trPr>');
    buffer.write(
      _cell('Particulars', width: _labelWidth, header: true, align: 'center'),
    );
    buffer.write(
      _cell('Value', width: _valueWidth, header: true, align: 'center'),
    );
    buffer.write('</w:tr>');

    for (final field in section.fields) {
      buffer.write('<w:tr>');
      buffer.write(_cell(field.label, width: _labelWidth));
      buffer.write(
        _cell(
          field.value,
          width: _valueWidth,
          align: field.amount ? 'right' : 'left',
          bold: field.amount,
        ),
      );
      buffer.write('</w:tr>');
    }
    buffer.write('</w:tbl>');
    return buffer.toString();
  }

  String _cell(
    String text, {
    required String width,
    bool header = false,
    String align = 'left',
    bool bold = false,
  }) {
    final shading = header
        ? '<w:shd w:val="clear" w:color="auto" w:fill="0F6B3F"/>'
        : '';
    final color = header ? '<w:color w:val="FFFFFF"/>' : '';
    return '<w:tc><w:tcPr><w:tcW w:w="$width" w:type="dxa"/>$shading'
        '<w:vAlign w:val="center"/></w:tcPr>'
        '<w:p><w:pPr><w:jc w:val="$align"/><w:spacing w:after="0"/></w:pPr>'
        '<w:r><w:rPr><w:sz w:val="24"/><w:szCs w:val="24"/>'
        '${bold || header ? '<w:b/>' : ''}$color</w:rPr>'
        '<w:t xml:space="preserve">${_escape(text)}</w:t></w:r></w:p></w:tc>';
  }

  String _border(String side) =>
      '<w:$side w:val="single" w:sz="4" w:space="0" w:color="B9C6BD"/>';

  static String _escape(String value) => value
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&apos;');

  static String _coreProperties(ReportModel model) =>
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<cp:coreProperties '
      'xmlns:cp="http://schemas.openxmlformats.org/package/2006/metadata/core-properties" '
      'xmlns:dc="http://purl.org/dc/elements/1.1/" '
      'xmlns:dcterms="http://purl.org/dc/terms/" '
      'xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">'
      '<dc:title>DC Smart valuation worksheet</dc:title>'
      '<dc:creator>DC Smart</dc:creator>'
      '<cp:lastModifiedBy>DC Smart</cp:lastModifiedBy>'
      '<dcterms:created xsi:type="dcterms:W3CDTF">'
      '${model.generatedAt.toUtc().toIso8601String().split('.').first}Z'
      '</dcterms:created>'
      '</cp:coreProperties>';

  static const String _contentTypes =
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
      '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
      '<Default Extension="xml" ContentType="application/xml"/>'
      '<Override PartName="/word/document.xml" '
      'ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>'
      '<Override PartName="/word/styles.xml" '
      'ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/>'
      '<Override PartName="/docProps/core.xml" '
      'ContentType="application/vnd.openxmlformats-package.core-properties+xml"/>'
      '</Types>';

  static const String _rootRels =
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
      '<Relationship Id="rId1" '
      'Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" '
      'Target="word/document.xml"/>'
      '<Relationship Id="rId2" '
      'Type="http://schemas.openxmlformats.org/package/2006/relationships/metadata/core-properties" '
      'Target="docProps/core.xml"/>'
      '</Relationships>';

  static const String _documentRels =
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
      '<Relationship Id="rId1" '
      'Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" '
      'Target="styles.xml"/>'
      '</Relationships>';

  static const String _styles =
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<w:styles xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
      '<w:docDefaults><w:rPrDefault><w:rPr>'
      '<w:rFonts w:ascii="Calibri" w:hAnsi="Calibri"/>'
      '<w:sz w:val="24"/><w:szCs w:val="24"/>'
      '</w:rPr></w:rPrDefault>'
      '<w:pPrDefault><w:pPr><w:spacing w:after="120" w:line="276" w:lineRule="auto"/></w:pPr></w:pPrDefault>'
      '</w:docDefaults>'
      '<w:style w:type="paragraph" w:default="1" w:styleId="Normal">'
      '<w:name w:val="Normal"/><w:qFormat/></w:style>'
      '<w:style w:type="paragraph" w:styleId="Title">'
      '<w:name w:val="Title"/><w:basedOn w:val="Normal"/><w:qFormat/>'
      '<w:rPr><w:b/><w:color w:val="0F6B3F"/><w:sz w:val="32"/></w:rPr></w:style>'
      '<w:style w:type="paragraph" w:styleId="Heading1">'
      '<w:name w:val="heading 1"/><w:basedOn w:val="Normal"/><w:qFormat/>'
      '<w:spacing w:before="240" w:after="60"/>'
      '<w:rPr><w:b/><w:color w:val="0F6B3F"/><w:sz w:val="24"/></w:rPr></w:style>'
      '</w:styles>';
}
