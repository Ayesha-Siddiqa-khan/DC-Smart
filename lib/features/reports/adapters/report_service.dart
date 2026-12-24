import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/errors.dart';
import '../../../core/formatters.dart';
import '../../gazette/domain/models.dart';
import '../domain/report_model.dart';
import 'docx_report.dart';
import 'pdf_report.dart';

class ReportArtifact {
  const ReportArtifact({
    required this.bytes,
    required this.filename,
    required this.mimeType,
  });

  final List<int> bytes;
  final String filename;
  final String mimeType;

  Uint8List get data => Uint8List.fromList(bytes);
}

/// Renderers are pure; only this service touches the OS. Nothing here claims a
/// file was delivered until the picker or share sheet reports success.
class ReportService {
  const ReportService();

  static const PdfReportRenderer _pdf = PdfReportRenderer();
  static const DocxReportRenderer _docx = DocxReportRenderer();

  Future<ReportArtifact> pdf(ReportModel model) async {
    final bytes = await _pdf.render(model);
    return ReportArtifact(
      bytes: bytes,
      filename: '${model.suggestedBaseName()}.pdf',
      mimeType: 'application/pdf',
    );
  }

  /// A plain list of published rates, with no calculation attached.
  Future<ReportArtifact> rates(
    List<RateRecord> rates, {
    required String source,
    List<String> filters = const [],
  }) async {
    final now = DateTime.now();
    final bytes = await _pdf.renderRates(
      rates,
      date: Formatters.stamp(now),
      source: source,
      filters: filters,
    );
    final name = rates.length == 1
        ? 'SR-${rates.single.serial}'
        : 'rates-${Formatters.fileDateTime(now)}';
    return ReportArtifact(
      bytes: bytes,
      filename: 'DC-Smart-$name.pdf',
      mimeType: 'application/pdf',
    );
  }

  ReportArtifact docx(ReportModel model) {
    return ReportArtifact(
      bytes: _docx.render(model),
      filename: '${model.suggestedBaseName()}.docx',
      mimeType:
          'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    );
  }

  /// Returns the saved path, or null when the user cancelled the picker.
  Future<String?> save(ReportArtifact artifact) async {
    try {
      final path = await FilePicker.platform.saveFile(
        dialogTitle: 'Save ${artifact.filename}',
        fileName: artifact.filename,
        bytes: artifact.data,
        type: FileType.custom,
        allowedExtensions: [artifact.filename.split('.').last],
      );
      return path;
    } catch (error) {
      throw AppFailure(
        FailureKind.storageFull,
        'The file could not be saved. Check free space and try again.',
        cause: error,
      );
    }
  }

  /// Opens the native print dialog with exactly the exported PDF bytes.
  Future<bool> printPdf(ReportArtifact artifact) async {
    try {
      return await Printing.layoutPdf(
        name: artifact.filename,
        dynamicLayout: false,
        onLayout: (_) async => artifact.data,
      );
    } catch (error) {
      throw AppFailure(
        FailureKind.unsupportedPlatform,
        'Printing is unavailable on this device. Save the PDF instead.',
        cause: error,
      );
    }
  }

  Future<void> shareFile(
    ReportArtifact artifact, {
    required String text,
  }) async {
    try {
      await Share.shareXFiles(
        [
          XFile.fromData(
            artifact.data,
            name: artifact.filename,
            mimeType: artifact.mimeType,
          ),
        ],
        text: text,
        subject: 'DC Smart valuation worksheet',
        fileNameOverrides: [artifact.filename],
      );
    } catch (error) {
      throw AppFailure(
        FailureKind.unsupportedPlatform,
        'Sharing is unavailable on this device. Save the PDF and attach it manually.',
        cause: error,
      );
    }
  }

  Future<void> shareText(String text) async {
    try {
      await Share.share(text, subject: 'DC Smart valuation worksheet');
    } catch (error) {
      throw AppFailure(
        FailureKind.unsupportedPlatform,
        'Text sharing is unavailable on this device. Copy the summary instead.',
        cause: error,
      );
    }
  }

  /// WhatsApp needs an installed browser or app; failure is reported, never
  /// assumed successful.
  Future<bool> openWhatsApp(String text) async {
    final uri = Uri.parse('https://wa.me/?text=${Uri.encodeComponent(text)}');
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<bool> openFile(String path) async {
    final uri = Uri.file(path);
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
