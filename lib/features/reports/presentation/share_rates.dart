import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../providers.dart';
import '../../gazette/domain/models.dart';
import '../adapters/report_service.dart';

bool _sharing = false;

/// Builds a PDF of [rates] and hands it to the system share sheet, where the
/// user picks WhatsApp. [filters] are printed above the table.
Future<void> shareRatesPdf(
  BuildContext context,
  WidgetRef ref,
  List<RateRecord> rates, {
  List<String> filters = const [],
}) async {
  if (_sharing || rates.isEmpty) return;
  _sharing = true;
  final messenger = ScaffoldMessenger.of(context);
  try {
    const service = ReportService();
    final document = ref.read(ratesProvider).activeDocument;
    final artifact = await service.rates(
      rates,
      source: document == null
          ? ''
          : '${document.district} · ${document.tehsil} · '
                '${document.financialYear} · ${document.filename}',
      filters: filters,
    );
    await service.shareFile(
      artifact,
      text: rates.length == 1
          ? 'DC Smart rate, SR ${rates.single.serial}. Estimate only.'
          : 'DC Smart rate list, ${rates.length} rates. Estimate only.',
    );
  } catch (error) {
    messenger.showSnackBar(
      SnackBar(content: Text('The PDF could not be shared. $error')),
    );
  } finally {
    _sharing = false;
  }
}
