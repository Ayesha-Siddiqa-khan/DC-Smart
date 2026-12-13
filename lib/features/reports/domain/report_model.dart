import '../../../core/formatters.dart';
import '../../../core/money.dart';
import '../../gazette/domain/models.dart';

class ReportField {
  const ReportField(
    this.label,
    this.value, {
    this.amount = false,
    this.note = false,
  });

  final String label;
  final String value;
  final bool amount;
  final bool note;
}

class ReportSection {
  const ReportSection(this.title, this.fields);
  final String title;
  final List<ReportField> fields;
}

/// One immutable view of a saved snapshot, shared by every exporter. Nothing
/// is recalculated here: the stored totals are the only totals shown.
class ReportModel {
  const ReportModel({
    required this.snapshot,
    required this.generatedAt,
    required this.sections,
    required this.notes,
  });

  final BillSnapshot snapshot;
  final DateTime generatedAt;
  final List<ReportSection> sections;
  final List<String> notes;

  static const String title = 'DC Smart';
  static const String subtitle =
      'Valuation worksheet — estimate, not an approved bill';

  factory ReportModel.fromSnapshot(
    BillSnapshot snapshot, {
    DateTime? generatedAt,
  }) {
    final rate = snapshot.rate;
    final notes = <String>[
      'This worksheet reproduces the published rate above. It is not an approved bill, '
          'a legal opinion, or a tax demand.',
      'Structure rate is printed for reference only and is not included in any total.',
      'Rates for Marla, Sarsahi, Kanal and Acre are separate published rates and are '
          'not converted between units.',
      if (rate.conversionTag)
        'The source row is explicitly labelled Conversion Fee; no other commercial row '
            'inherits that meaning.',
      if (snapshot.hasFee)
        'The fee uses the percentage and rule reference supplied above. It is not an '
            'officially assessed fee.',
    ];

    final sections = <ReportSection>[
      ReportSection('Property', [
        ReportField('Town', rate.town),
        ReportField('Revenue circle', rate.revenueCircle),
        ReportField('Property / area', rate.propertyArea),
        ReportField('Classification', rate.classification),
        ReportField('Location', rate.location),
        ReportField('Square no.', rate.squareDisplay),
        ReportField('Killa no.', rate.killaDisplay),
        ReportField('Khasra no.', rate.khasraDisplay),
        ReportField('Gazette SR no.', '${rate.serial}'),
        ReportField('Page', '${rate.pageNo}'),
      ]),
      ReportSection('Published rate', [
        ReportField('DC rate (as printed)', rate.dcRateRaw, amount: true),
        ReportField('Unit', rate.unit.label),
        ReportField(
          'Structure rate (as printed)',
          rate.structureRateRaw.trim().isEmpty
              ? 'Not listed'
              : rate.structureRateRaw,
          amount: true,
        ),
      ]),
      ReportSection('Calculation', [
        ReportField('Quantity', snapshot.quantityDecimal),
        ReportField(
          'Land value',
          formatPaisa(BigInt.from(snapshot.landPaisa)),
          amount: true,
        ),
        if (snapshot.hasFee)
          ReportField('Verified percentage', '${snapshot.percentDecimal}%'),
        if (snapshot.hasFee) ReportField('Rule reference', snapshot.ruleRef),
        if (snapshot.hasFee)
          ReportField(
            'Fee',
            formatPaisa(BigInt.from(snapshot.feePaisa!)),
            amount: true,
          ),
        if (!snapshot.hasFee) const ReportField('Fee', 'Not applied'),
        ReportField(
          'Applicant / file reference',
          snapshot.caseRef.isEmpty ? 'Not supplied' : snapshot.caseRef,
        ),
      ]),
      ReportSection('Source', [
        ReportField('Source file', snapshot.sourceFilename),
        ReportField(
          'District',
          snapshot.sourceDistrict.isEmpty
              ? 'Not recorded'
              : snapshot.sourceDistrict,
        ),
        ReportField('Tehsil', rate.tehsil),
        ReportField('Financial year', snapshot.sourceYear),
        ReportField('SHA-256', snapshot.sourceHash),
      ]),
    ];

    return ReportModel(
      snapshot: snapshot,
      generatedAt: generatedAt ?? DateTime.now(),
      sections: sections,
      notes: notes,
    );
  }

  String get reference => snapshot.caseRef.trim();

  String suggestedBaseName() {
    final date = Formatters.fileStamp(generatedAt);
    final id = snapshot.id.length >= 8
        ? snapshot.id.substring(0, 8)
        : snapshot.id;
    return 'DC-Smart-SR${snapshot.serial}-$date-$id';
  }

  String get dateLine =>
      '${Formatters.dateOf(snapshot.createdAt)}   ${Formatters.timeOf(snapshot.createdAt)}';

  List<ReportField> get allFields =>
      sections.expand((section) => section.fields).toList(growable: false);

  String plainText() {
    final buffer = StringBuffer()
      ..writeln(title)
      ..writeln(subtitle)
      ..writeln('Date / time: $dateLine')
      ..writeln('Worksheet reference: ${snapshot.id}')
      ..writeln();
    for (final section in sections) {
      buffer.writeln(section.title.toUpperCase());
      for (final field in section.fields) {
        buffer.writeln('${field.label}: ${field.value}');
      }
      buffer.writeln();
    }
    buffer.writeln('Notes');
    for (final note in notes) {
      buffer.writeln('- $note');
    }
    return buffer.toString();
  }

  String get copyReference =>
      'DC Smart SR${snapshot.serial}, page ${snapshot.pageNo}, '
      '${snapshot.rate.unit.label}, ${snapshot.rate.dcRateRaw}, '
      'worksheet ${snapshot.id.substring(0, 8)}';
}
