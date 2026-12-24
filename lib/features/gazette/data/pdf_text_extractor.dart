import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

/// Lightweight pure-Dart PDF validator and text-layer extractor (no external
/// dependencies). Handles uncompressed and FlateDecode content streams with
/// literal `(...)` strings inside `BT ... ET` blocks. Scanned/image-only PDFs
/// return empty page text so callers can flag them as requiring OCR/review.
class ExtractedPdf {
  const ExtractedPdf({
    required this.pageCount,
    required this.pages,
    required this.hasReadableText,
  });

  final int pageCount;
  final List<String> pages;
  final bool hasReadableText;
}

class PdfTextExtractor {
  const PdfTextExtractor();

  static const int maxPdfBytes = 100 * 1024 * 1024; // 100 MB safety limit.

  bool isValidPdfBytes(List<int> bytes) {
    if (bytes.length < 5 || bytes.length > maxPdfBytes) return false;
    return bytes[0] == 0x25 && // %
        bytes[1] == 0x50 && // P
        bytes[2] == 0x44 && // D
        bytes[3] == 0x46 && // F
        bytes[4] == 0x2D; // -
  }

  ExtractedPdf extract(List<int> bytes) {
    if (!isValidPdfBytes(bytes)) {
      throw const FormatException(
        'The selected file is not a valid PDF (or exceeds the 100 MB limit).',
      );
    }

    final latin = latin1.decode(bytes, allowInvalid: true);
    final pageCountMatch = RegExp(r'/Type\s*/Page\b(?!s)').allMatches(latin);
    final estimatedPages = pageCountMatch.length;

    final streams = <String>[];
    var cursor = 0;
    while (cursor < bytes.length) {
      final startMarker = latin.indexOf('stream', cursor);
      if (startMarker < 0) break;

      var dataStart = startMarker + 6;
      if (dataStart < bytes.length && bytes[dataStart] == 0x0D) dataStart++;
      if (dataStart < bytes.length && bytes[dataStart] == 0x0A) dataStart++;

      final endMarker = latin.indexOf('endstream', dataStart);
      if (endMarker < 0) break;

      var dataEnd = endMarker;
      while (dataEnd > dataStart &&
          (bytes[dataEnd - 1] == 0x0A || bytes[dataEnd - 1] == 0x0D)) {
        dataEnd--;
      }

      final rawSlice = bytes.sublist(dataStart, dataEnd);
      final headerStart = (startMarker - 220).clamp(0, startMarker);
      final header = latin.substring(headerStart, startMarker);
      final dictHeader = header.substring(
        header.lastIndexOf('<<').clamp(0, header.length),
      );
      if (dictHeader.contains('/Image')) {
        cursor = endMarker + 9;
        continue;
      }
      final isFlate = dictHeader.contains('/FlateDecode');

      String? decoded;
      if (isFlate) {
        try {
          decoded = latin1.decode(
            const ZLibDecoder().decodeBytes(
              dictHeader.contains('/ASCII85Decode')
                  ? _ascii85(rawSlice)
                  : rawSlice,
            ),
            allowInvalid: true,
          );
        } catch (_) {
          decoded = null;
        }
      } else {
        decoded = latin1.decode(rawSlice, allowInvalid: true);
      }

      if (decoded != null && decoded.contains('BT') && decoded.contains('ET')) {
        final text = _extractTextBlocks(decoded);
        if (text.isNotEmpty) streams.add(text);
      }
      cursor = endMarker + 9;
    }

    final pageCount = estimatedPages > 0
        ? estimatedPages
        : (streams.isNotEmpty ? streams.length : 1);

    final pages = <String>[];
    if (streams.length == pageCount) {
      pages.addAll(streams);
    } else if (streams.isEmpty) {
      for (var i = 0; i < pageCount; i++) {
        pages.add('');
      }
    } else {
      // Group extracted text streams cleanly without inventing missing pages.
      final combined = streams.join('\n\n');
      pages.add(combined);
      for (var i = 1; i < pageCount; i++) {
        pages.add('');
      }
    }

    final hasReadableText = pages.any((page) => page.trim().length >= 10);
    return ExtractedPdf(
      pageCount: pageCount,
      pages: pages,
      hasReadableText: hasReadableText,
    );
  }

  // Gazette PDFs commonly wrap Flate streams in ASCII85.
  List<int> _ascii85(List<int> input) {
    final bytes = BytesBuilder(copy: false);
    var value = 0;
    var count = 0;
    void emit(int length) {
      if (value > 0xffffffff) {
        throw const FormatException('Invalid ASCII85 group');
      }
      for (var i = 0; i < length; i++) {
        bytes.addByte((value >>> (24 - i * 8)) & 255);
      }
      value = count = 0;
    }

    for (final code in input) {
      if (code == 126) break;
      if (code <= 32) continue;
      if (code == 122 && count == 0) {
        emit(4);
        continue;
      }
      if (code < 33 || code > 117) {
        throw const FormatException('Invalid ASCII85 digit');
      }
      value = value * 85 + code - 33;
      if (++count == 5) emit(4);
    }
    if (count == 1) throw const FormatException('Incomplete ASCII85 group');
    if (count > 1) {
      for (var i = count; i < 5; i++) {
        value = value * 85 + 84;
      }
      emit(count - 1);
    }
    return bytes.takeBytes();
  }

  String _extractTextBlocks(String content) {
    final buffer = StringBuffer();
    var idx = 0;
    while (idx < content.length) {
      final bt = content.indexOf('BT', idx);
      if (bt < 0) break;
      final et = content.indexOf('ET', bt + 2);
      if (et < 0) break;

      final block = content.substring(bt + 2, et);
      final line = _extractStrings(block);
      if (line.trim().isNotEmpty) {
        if (buffer.isNotEmpty) buffer.writeln();
        buffer.write(line.trim());
      }
      idx = et + 2;
    }
    return buffer.toString().replaceAll(RegExp(r'[ \t]{2,}'), ' ').trim();
  }

  String _extractStrings(String block) {
    final out = StringBuffer();
    var i = 0;
    while (i < block.length) {
      if (block[i] == '(') {
        i++;
        final lit = StringBuffer();
        var depth = 1;
        while (i < block.length && depth > 0) {
          final ch = block[i];
          if (ch == r'\' && i + 1 < block.length) {
            final next = block[i + 1];
            switch (next) {
              case 'n':
                lit.write('\n');
              case 'r':
                lit.write(' ');
              case 't':
                lit.write('\t');
              case '(':
                lit.write('(');
              case ')':
                lit.write(')');
              case r'\':
                lit.write(r'\');
              default:
                lit.write(next);
            }
            i += 2;
            continue;
          }
          if (ch == '(') {
            depth++;
            lit.write(ch);
          } else if (ch == ')') {
            depth--;
            if (depth > 0) lit.write(ch);
          } else {
            lit.write(ch);
          }
          i++;
        }
        if (lit.isNotEmpty) {
          if (out.isNotEmpty) out.writeln();
          out.write(lit.toString());
        }
      } else {
        i++;
      }
    }
    return out.toString();
  }
}
