import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:dc_smart/features/gazette/domain/models.dart';
import 'package:dc_smart/features/reports/adapters/docx_report.dart';
import 'package:dc_smart/features/reports/adapters/pdf_report.dart';
import 'package:dc_smart/features/reports/domain/report_model.dart';
import 'package:flutter_test/flutter_test.dart';

RateRecord sampleRate({bool conversion = false}) => RateRecord(
  documentId: 'gaz-test',
  serial: 319,
  pageNo: 38,
  tehsil: 'Chishtian',
  town: 'Municipal Committee Chishtian',
  revenueCircle: 'Chak No. 13 Gijyani',
  propertyArea:
      '13 Gajyani Road Civil Hospital to Municipal Limit for Conversion Fee MC Chishtian',
  classification: 'Commercial',
  location: 'Main Road',
  squareNo: '16',
  killaNo: '',
  khasraNo: '8/1',
  dcRateRaw: '381,250',
  dcRatePkr: 381250,
  unit: Unit.marla,
  structureRateRaw: '1,997',
  structureRatePkr: 1997,
  conversionTag: conversion,
  searchText: 'commercial main road sr 319',
  chakCode: '13g',
);

BillSnapshot sampleSnapshot({bool withFee = true}) {
  return BillSnapshot(
    id: '11111111-2222-3333-4444-555555555555',
    documentId: 'gaz-test',
    serial: 319,
    pageNo: 38,
    createdAtUtc: '2026-12-13T05:30:00.000Z',
    sessionId: 'session',
    inputFingerprint: 'fingerprint',
    snapshotJson: '{}',
    caseRef: 'File MC-19',
    quantityDecimal: '4',
    ruleRef: withFee ? 'Rule 7(2)' : '',
    landPaisa: 152500000,
    sourceHash: 'a' * 64,
    sourceFilename: 'Urban_Bahawalnagar_Chishtian_2026-27.pdf',
    sourceYear: '2026-27',
    sourceDistrict: 'Bahawalnagar',
    rate: sampleRate(conversion: true),
    percentDecimal: withFee ? '10' : null,
    feePaisa: withFee ? 15250000 : null,
  );
}

void main() {
  group('report model', () {
    test('uses the stored totals and never recalculates', () {
      final model = ReportModel.fromSnapshot(sampleSnapshot());
      final fields = {
        for (final field in model.allFields) field.label: field.value,
      };
      expect(fields['Land value'], 'Rs 1,525,000');
      expect(fields['Fee'], 'Rs 152,500');
      expect(fields['Verified percentage'], '10%');
      expect(fields['Rule reference'], 'Rule 7(2)');
      expect(fields['Applicant / file reference'], 'File MC-19');
      expect(fields['Source file'], 'Urban_Bahawalnagar_Chishtian_2026-27.pdf');
      expect(fields['SHA-256'], 'a' * 64);
      expect(
        model.notes.any((note) => note.contains('not an approved bill')),
        isTrue,
      );
      expect(
        model.notes.any((note) => note.contains('not converted between units')),
        isTrue,
      );
    });

    test('blank fee stays blank, not zero', () {
      final model = ReportModel.fromSnapshot(sampleSnapshot(withFee: false));
      final fields = {
        for (final field in model.allFields) field.label: field.value,
      };
      expect(fields['Fee'], 'Not applied');
      expect(fields.containsKey('Verified percentage'), isFalse);
      expect(model.snapshot.hasFee, isFalse);
    });

    test('suggested filename is machine safe and traceable', () {
      final model = ReportModel.fromSnapshot(
        sampleSnapshot(),
        generatedAt: DateTime(2026, 12, 13, 10, 30),
      );
      expect(model.suggestedBaseName(), 'DC-Smart-SR319-2026-12-13-11111111');
    });

    test('date and time follow the fixed display convention', () {
      final model = ReportModel.fromSnapshot(
        sampleSnapshot(),
        generatedAt: DateTime(2026, 12, 13, 10, 30),
      );
      expect(model.dateLine, contains('13 12 2026'));
      expect(model.dateLine, contains('10:30 AM'));
    });
  });

  group('PDF renderer', () {
    test('produces genuine A4 PDF bytes', () async {
      final model = ReportModel.fromSnapshot(sampleSnapshot());
      final bytes = await const PdfReportRenderer().render(model);
      expect(bytes.length, greaterThan(2000));
      final head = latin1.decode(bytes.take(8).toList());
      expect(head, startsWith('%PDF-'));
      final tail = latin1.decode(bytes.skip(bytes.length - 8).toList());
      expect(tail.trimRight(), endsWith('%%EOF'));
      final text = latin1.decode(bytes);
      expect(text, contains('/MediaBox'));
      expect(text, contains('/BaseFont'));
      expect(text, matches(RegExp(r'/Type\s*/Page')));
    });
  });

  group('DOCX renderer', () {
    late Archive archive;
    late Map<String, String> parts;

    setUpAll(() {
      final bytes = const DocxReportRenderer().render(
        ReportModel.fromSnapshot(sampleSnapshot()),
      );
      archive = ZipDecoder().decodeBytes(bytes);
      parts = {
        for (final file in archive.files)
          if (file.isFile) file.name: utf8.decode(file.content as List<int>),
      };
    });

    test('is a valid OPC package, not renamed HTML', () {
      expect(
        parts.keys,
        containsAll([
          '[Content_Types].xml',
          '_rels/.rels',
          'word/document.xml',
          'word/styles.xml',
          'word/_rels/document.xml.rels',
          'docProps/core.xml',
        ]),
      );
      expect(
        parts['[Content_Types].xml'],
        contains('wordprocessingml.document.main+xml'),
      );
      expect(parts['word/document.xml'], isNot(contains('<html')));
    });

    test('keeps the same content, order and currency as the PDF model', () {
      final document = parts['word/document.xml']!;
      for (final expected in [
        'DC Smart',
        'Valuation worksheet',
        'Gazette SR no.',
        '>319<',
        'Rs 1,525,000',
        'Rs 152,500',
        'Rule 7(2)',
        'File MC-19',
        'Urban_Bahawalnagar_Chishtian_2026-27.pdf',
        'Estimate only',
      ]) {
        expect(document, contains(expected), reason: expected);
      }
      expect(
        document.indexOf('>Land value<'),
        lessThan(document.indexOf('>Fee<')),
      );
    });

    test('uses 12 pt minimum, centred headings, repeating header row', () {
      final document = parts['word/document.xml']!;
      expect(document, contains('<w:sz w:val="24"/>'));
      expect(document, contains('<w:jc w:val="center"/>'));
      expect(document, contains('<w:tblHeader/>'));
      expect(document, contains('w:w="11906"'));
      expect(document, contains('w:h="16838"'));
    });

    test('escapes XML metacharacters', () {
      final snapshot = BillSnapshot(
        id: 'id',
        documentId: 'doc',
        serial: 1,
        pageNo: 2,
        createdAtUtc: '2026-12-13T05:30:00.000Z',
        sessionId: 's',
        inputFingerprint: 'f',
        snapshotJson: '{}',
        caseRef: 'A & B <test>',
        quantityDecimal: '1',
        ruleRef: '',
        landPaisa: 100,
        sourceHash: 'b' * 64,
        sourceFilename: 'source.pdf',
        sourceYear: '2026-27',
        rate: sampleRate(),
      );
      final bytes = const DocxReportRenderer().render(
        ReportModel.fromSnapshot(snapshot),
      );
      final decoded = ZipDecoder().decodeBytes(bytes);
      final document = decoded.files
          .where((file) => file.name == 'word/document.xml')
          .map((file) => utf8.decode(file.content as List<int>))
          .single;
      expect(document, contains('A &amp; B &lt;test&gt;'));
      expect(document, isNot(contains('<test>')));
    });
  });
}
