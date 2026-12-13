import 'dart:typed_data';

import 'ocr_service_io.dart'
    if (dart.library.js_interop) 'ocr_service_web.dart'
    as impl;

class OcrCancelToken {
  bool _cancelled = false;
  bool get isCancelled => _cancelled;
  void cancel() => _cancelled = true;
}

class OcrProgress {
  const OcrProgress({
    required this.pageNo,
    required this.totalPages,
    required this.status,
  });

  final int pageNo;
  final int totalPages;
  final String status;
}

class OcrPageResult {
  const OcrPageResult({
    required this.pageNo,
    required this.text,
    required this.confidence,
    required this.engineName,
  });

  final int pageNo;
  final String text;
  final double confidence;
  final String engineName;
}

class OcrUnavailableException implements Exception {
  const OcrUnavailableException(this.message);
  final String message;

  @override
  String toString() => message;
}

abstract class OcrService {
  bool get isAvailable;
  String get engineLabel;

  Future<List<OcrPageResult>> recognizePdf(
    Uint8List pdfBytes, {
    required int totalPages,
    void Function(OcrProgress progress)? onProgress,
    OcrCancelToken? cancelToken,
  });
}

OcrService createOcrService() => impl.createOcrServiceImpl();
