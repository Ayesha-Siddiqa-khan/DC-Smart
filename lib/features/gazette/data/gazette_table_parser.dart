import '../domain/models.dart';

/// Conservative pure-Dart table parser for Punjab DC-rate Gazette page texts.
/// Preserves raw printed strings verbatim and never invents missing rates or
/// units. Rows that cannot be parsed cleanly are reported as warnings so the
/// user can inspect or fall back to text-search-only mode.
class ParsedGazetteTable {
  const ParsedGazetteTable({
    required this.rows,
    required this.warnings,
    required this.detectedFinancialYear,
    required this.detectedDistrict,
    required this.detectedTehsil,
  });

  final List<Map<String, Object?>> rows;
  final List<String> warnings;
  final String detectedFinancialYear;
  final String detectedDistrict;
  final String detectedTehsil;
}

class GazetteTableParser {
  const GazetteTableParser();

  static final RegExp _serialLine = RegExp(r'^\d{1,5}$');
  static final RegExp _rateLine = RegExp(r'^\d{1,3}(?:,\d{3})+$|^\d{3,10}$');
  static final RegExp _unitLine = RegExp(
    r'^(Marla|Sarsahi|Kanal|Acre)$',
    caseSensitive: false,
  );
  static final RegExp _yearPattern = RegExp(r'\b(20\d{2})[-–](\d{2,4})\b');

  static const List<String> _knownClassifications = [
    'Commercial',
    'Residential',
    'Industrial',
    'Agricultural',
    'Open Land',
    'Semi Commercial',
  ];

  static const List<String> _knownLocations = [
    'Main Road',
    'Link Road',
    'Off Road',
    'Corner',
    'Inner',
    'Main Market',
  ];

  // A circle cell is a chak number with one canal name, or a named place. It
  // must not take the first word of the property description that follows.
  static final RegExp _circlePattern = RegExp(
    r'^(?:Chak\s*No\s*\.?\s*\d+(?:\s*/\s*|\s+)(?:(?:[A-Za-z]\.){2,}|[A-Za-z]+)'
    r'|(?:Mouza|Qasba)\s+[A-Za-z]+|[A-Za-z]+\s+Sharif\b|Sodha\b)',
    caseSensitive: false,
  );

  static const List<String> _footerNoise = [
    'Approved',
    'The Punjab Gazette',
    'Page ',
    'SR. NO.',
    'Structure',
    'Rate',
    'DC Rate',
  ];

  ParsedGazetteTable parsePages(List<String> pages) {
    final rows = <Map<String, Object?>>[];
    final warnings = <String>[];
    var year = '';
    var tehsil = '';
    final towns = <String>{};
    final district =
        RegExp(
          r'\bDistrict\s+Collector\s*[:,]?\s*([A-Za-z][A-Za-z .-]*?)(?=\s*(?:\r?\n|$))',
          caseSensitive: false,
        ).firstMatch(pages.take(3).join('\n'))?.group(1)?.trim() ??
        'Unspecified';

    for (var pageIdx = 0; pageIdx < pages.length; pageIdx++) {
      final pageNo = pageIdx + 1;
      final rawText = pages[pageIdx];
      if (rawText.trim().isEmpty) continue;

      if (year.isEmpty) {
        final ym = _yearPattern.firstMatch(rawText);
        if (ym != null) {
          final end = ym.group(2)!;
          final shortEnd = end.length == 4 ? end.substring(2) : end;
          year = '${ym.group(1)}-$shortEnd';
        }
      }

      final lines = rawText
          .split(RegExp(r'\r?\n'))
          .map((line) => line.trim())
          .where((line) => line.isNotEmpty)
          .where((line) => !_isFooterNoise(line))
          .toList();

      // If this page has a summary block ("NAME OF TOWN") before the actual
      // valuation table header ("Tehsil" / "Revenue"), start after the header.
      var i = 0;
      final nameOfTownIdx = lines.indexOf('NAME OF TOWN');
      if (nameOfTownIdx >= 0) {
        final revenueIdx = lines.indexOf('Revenue', nameOfTownIdx);
        if (revenueIdx >= 0) {
          for (var j = nameOfTownIdx + 1; j + 1 < revenueIdx; j++) {
            if (_serialLine.hasMatch(lines[j]) &&
                !_serialLine.hasMatch(lines[j + 1])) {
              towns.add(lines[j + 1]);
            }
          }
          i = revenueIdx + 1;
        }
      }
      while (i < lines.length) {
        final line = lines[i];
        if (!_serialLine.hasMatch(line)) {
          i++;
          continue;
        }
        final serial = int.tryParse(line);
        if (serial == null || serial < 1) {
          i++;
          continue;
        }

        // Advance until we find a rate line immediately followed by a unit.
        var unitIndex = -1;
        var rateIndex = -1;
        for (var j = i + 1; j < lines.length && j <= i + 40; j++) {
          if (_unitLine.hasMatch(lines[j]) && j > i + 1) {
            if (_rateLine.hasMatch(lines[j - 1])) {
              rateIndex = j - 1;
              unitIndex = j;
              break;
            }
          }
          // Stop before running into a later serial block with no rate.
          if (j > i + 2 &&
              _serialLine.hasMatch(lines[j]) &&
              int.parse(lines[j]) == serial + 1) {
            break;
          }
        }

        if (rateIndex < 0 || unitIndex < 0) {
          i++;
          continue;
        }

        final dcRateRaw = lines[rateIndex];
        final unit = Unit.parse(lines[unitIndex]);
        if (unit == null) {
          warnings.add('Page $pageNo SR $serial: unrecognised unit.');
          i = unitIndex + 1;
          continue;
        }

        var structureRaw = '';
        var nextCursor = unitIndex + 1;
        if (nextCursor < lines.length &&
            _rateLine.hasMatch(lines[nextCursor])) {
          // Avoid consuming the next row's serial number as a structure rate.
          final maybeNextSerial = int.tryParse(lines[nextCursor]);
          if (maybeNextSerial != serial + 1 ||
              lines[nextCursor].contains(',')) {
            structureRaw = lines[nextCursor];
            nextCursor++;
          }
        }

        final bodyLines = lines.sublist(i + 1, rateIndex);
        final parsed = _parseBody(bodyLines, towns);
        if (tehsil.isEmpty && parsed.tehsil.isNotEmpty) {
          tehsil = parsed.tehsil;
        }

        rows.add({
          'serial': serial,
          'page_no': pageNo,
          'tehsil': parsed.tehsil,
          'town': parsed.town,
          'revenue_circle': parsed.revenueCircle,
          'property_area': parsed.propertyArea,
          'classification': parsed.classification,
          'location': parsed.location,
          'square_no': '',
          'killa_no': '',
          'khasra_no': '',
          'dc_rate_raw': dcRateRaw,
          'unit': unit.label,
          'structure_rate_raw': structureRaw,
        });

        i = nextCursor;
      }
    }

    if (rows.isEmpty) {
      warnings.add(
        'No structured DC rate table rows could be extracted from the PDF text.',
      );
    }

    return ParsedGazetteTable(
      rows: rows,
      warnings: warnings,
      detectedFinancialYear: year,
      detectedDistrict: district,
      detectedTehsil: tehsil,
    );
  }

  bool _isFooterNoise(String line) {
    if (RegExp(
      r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
      caseSensitive: false,
    ).hasMatch(line)) {
      return true;
    }
    return _footerNoise.any(
      (prefix) => line.startsWith(prefix) || line == prefix,
    );
  }

  _BodyFields _parseBody(List<String> lines, Set<String> towns) {
    if (lines.isEmpty) {
      return const _BodyFields(
        tehsil: '',
        town: '',
        revenueCircle: '',
        propertyArea: '',
        classification: '',
        location: '',
      );
    }

    final joined = lines.join(' ').replaceAll(RegExp(r'\s+'), ' ').trim();
    var working = joined;

    // The classification and location columns come last, so the rightmost
    // match wins over the same words inside the property description.
    String takeLast(List<String> candidates) {
      var found = '';
      var start = -1;
      var end = -1;
      final lower = working.toLowerCase();
      for (final candidate in candidates) {
        final index = lower.lastIndexOf(candidate.toLowerCase());
        if (index < 0) continue;
        final stop = index + candidate.length;
        if (stop > end || (stop == end && index < start)) {
          found = candidate;
          start = index;
          end = stop;
        }
      }
      if (start >= 0) working = working.substring(0, start).trim();
      return found;
    }

    final location = takeLast(_knownLocations);
    final classification = takeLast(_knownClassifications);

    // Extract tehsil as the first token when known prefixes follow.
    var tehsil = lines.first;
    var remainder = lines.length > 1 ? lines.sublist(1).join(' ') : '';
    final listed = towns.where((name) => working.contains(' $name ')).toList()
      ..sort((a, b) => b.length.compareTo(a.length));
    final townMatch = listed.isNotEmpty
        ? RegExp('(${RegExp.escape(listed.first)})').firstMatch(working)
        : RegExp(
            r'((?:Municipal Committee|Tehsil Council|Town Committee|Municipal Corporation|Metropolitan Corporation|District Council|Town Council|Cantonment Board)\s+[A-Za-z]+)',
            caseSensitive: false,
          ).firstMatch(working);
    var town = '';
    var circle = '';
    var area = working;

    if (townMatch != null && townMatch.start > 0) {
      tehsil = working.substring(0, townMatch.start).trim();
      town = townMatch.group(1)!.trim();
      final afterTown = working.substring(townMatch.end).trim();
      final circleMatch = _circlePattern.firstMatch(afterTown);
      if (circleMatch != null) {
        circle = circleMatch.group(0)!.trim();
        area = afterTown.substring(circleMatch.end).trim();
      } else {
        area = afterTown.isEmpty ? remainder : afterTown;
      }
    }

    if (area.trim().isEmpty) area = joined;
    return _BodyFields(
      tehsil: tehsil,
      town: town,
      revenueCircle: circle,
      propertyArea: area,
      classification: classification,
      location: location,
    );
  }
}

class _BodyFields {
  const _BodyFields({
    required this.tehsil,
    required this.town,
    required this.revenueCircle,
    required this.propertyArea,
    required this.classification,
    required this.location,
  });

  final String tehsil;
  final String town;
  final String revenueCircle;
  final String propertyArea;
  final String classification;
  final String location;
}
