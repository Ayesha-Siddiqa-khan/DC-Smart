import 'dart:typed_data';

import 'ocr_service.dart';

class WebOcrService implements OcrService {
  @override
  bool get isAvailable => false;

  @override
  String get engineLabel => 'Unavailable in browser (use Windows or Android)';

  @override
  Future<List<OcrPageResult>> recognizePdf(
    Uint8List pdfBytes, {
    required int totalPages,
    void Function(OcrProgress progress)? onProgress,
    OcrCancelToken? cancelToken,
  }) async {
    throw const OcrUnavailableException(
      'Offline OCR is not available in the browser. Use Windows or Android, '
      'or upload a searchable PDF.',
    );
  }
}

OcrService createOcrServiceImpl() => WebOcrService();
