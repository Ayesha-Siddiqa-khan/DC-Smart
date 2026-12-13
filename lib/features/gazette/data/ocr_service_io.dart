import 'dart:io';
import 'dart:typed_data';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';

import 'ocr_service.dart';

class NativeOcrService implements OcrService {
  @override
  bool get isAvailable => Platform.isAndroid || Platform.isWindows;

  @override
  String get engineLabel => Platform.isAndroid
      ? 'Google ML Kit (on-device Latin OCR)'
      : Platform.isWindows
      ? 'Windows.Media.Ocr (offline WinRT OCR)'
      : 'Unavailable on this platform';

  @override
  Future<List<OcrPageResult>> recognizePdf(
    Uint8List pdfBytes, {
    required int totalPages,
    void Function(OcrProgress progress)? onProgress,
    OcrCancelToken? cancelToken,
  }) async {
    if (!isAvailable) {
      throw OcrUnavailableException(
        'Offline OCR is supported on Android and Windows.',
      );
    }
    final tempDir = await getTemporaryDirectory();
    final results = <OcrPageResult>[];
    final recognizer = Platform.isAndroid
        ? TextRecognizer(script: TextRecognitionScript.latin)
        : null;

    try {
      var pageNo = 0;
      await for (final raster in Printing.raster(pdfBytes, dpi: 200)) {
        if (cancelToken?.isCancelled ?? false) break;
        pageNo++;
        onProgress?.call(
          OcrProgress(
            pageNo: pageNo,
            totalPages: totalPages,
            status: 'Recognising page $pageNo of $totalPages…',
          ),
        );
        final pngBytes = await raster.toPng();
        final tempFile = File(
          p.join(
            tempDir.path,
            'dcsmart-ocr-$pageNo-${DateTime.now().microsecondsSinceEpoch}.png',
          ),
        );
        await tempFile.writeAsBytes(pngBytes, flush: true);
        try {
          if (Platform.isAndroid && recognizer != null) {
            final input = InputImage.fromFilePath(tempFile.path);
            final recognized = await recognizer.processImage(input);
            final lines = <String>[];
            for (final block in recognized.blocks) {
              for (final line in block.lines) {
                if (line.text.trim().isNotEmpty) {
                  lines.add(line.text.trim());
                }
              }
            }
            final text = lines.join('\n');
            final confidence = text.trim().isEmpty ? 0.0 : 0.85;
            results.add(
              OcrPageResult(
                pageNo: pageNo,
                text: text,
                confidence: confidence,
                engineName: engineLabel,
              ),
            );
          } else if (Platform.isWindows) {
            final text = await _runWindowsWinRtOcr(tempFile.path);
            final confidence = text.trim().isEmpty ? 0.0 : 0.82;
            results.add(
              OcrPageResult(
                pageNo: pageNo,
                text: text,
                confidence: confidence,
                engineName: engineLabel,
              ),
            );
          }
        } finally {
          if (await tempFile.exists()) {
            try {
              await tempFile.delete();
            } catch (_) {}
          }
        }
      }
    } finally {
      await recognizer?.close();
    }
    return results;
  }

  Future<String> _runWindowsWinRtOcr(String imagePath) async {
    final escaped = imagePath.replaceAll("'", "''");
    final script =
        '''
Add-Type -AssemblyName System.Runtime.WindowsRuntime
\$asTaskGeneric = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object { \$_.Name -eq 'AsTask' -and \$_.GetParameters().Count -eq 1 -and \$_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' })[0]
function Await(\$WinRtTask, \$ResultType) {
  \$netTask = \$asTaskGeneric.MakeGenericMethod(\$ResultType).Invoke(\$null, @(\$WinRtTask))
  \$netTask.Wait(-1) | Out-Null
  \$netTask.Result
}
[Windows.Storage.StorageFile,Windows.Storage,ContentType=WindowsRuntime] | Out-Null
[Windows.Graphics.Imaging.BitmapDecoder,Windows.Graphics.Imaging,ContentType=WindowsRuntime] | Out-Null
[Windows.Media.Ocr.OcrEngine,Windows.Foundation,ContentType=WindowsRuntime] | Out-Null
\$file = Await ([Windows.Storage.StorageFile]::GetFileFromPathAsync('$escaped')) ([Windows.Storage.StorageFile])
\$stream = Await (\$file.OpenAsync([Windows.Storage.FileAccessMode]::Read)) ([Windows.Storage.Streams.IRandomAccessStream])
\$decoder = Await ([Windows.Graphics.Imaging.BitmapDecoder]::CreateAsync(\$stream)) ([Windows.Graphics.Imaging.BitmapDecoder])
\$bitmap = Await (\$decoder.GetSoftwareBitmapAsync()) ([Windows.Graphics.Imaging.SoftwareBitmap])
\$engine = [Windows.Media.Ocr.OcrEngine]::TryCreateFromUserProfileLanguages()
if (\$null -eq \$engine) {
  \$lang = New-Object Windows.Globalization.Language("en-US")
  \$engine = [Windows.Media.Ocr.OcrEngine]::TryCreateFromLanguage(\$lang)
}
\$res = Await (\$engine.RecognizeAsync(\$bitmap)) ([Windows.Media.Ocr.OcrResult])
\$res.Lines | ForEach-Object { \$_.Text }
''';
    final process = await Process.run('powershell.exe', [
      '-NoProfile',
      '-NonInteractive',
      '-Command',
      script,
    ]);
    if (process.exitCode != 0) {
      throw OcrUnavailableException(
        'Windows OCR failed: ${process.stderr}'.trim(),
      );
    }
    return '${process.stdout}'.trim();
  }
}

OcrService createOcrServiceImpl() => NativeOcrService();
