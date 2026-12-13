import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_info.dart';
import '../../../core/theme.dart';
import '../../../providers.dart';

class AppPlanPage extends ConsumerWidget {
  const AppPlanPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final bootstrap = ref.watch(bootstrapProvider);
    final active = bootstrap.rates.activeDocument;

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text('DC Smart — plan and help', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 4),
        Text(
          'Property valuation and billing support for Municipal Committee Chishtian.',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 20),
        _section(theme, 'What this app does', [
          'Locates the exact published DC rate in the 2026-27 Urban Gazette for '
              'Bahawalnagar (Chishtian), and keeps the original page available offline.',
          'Calculates land value = quantity × published rate in the row\'s own unit. '
              'An optional fee uses the percentage and rule reference you supply.',
          'Stores every saved or exported calculation as an immutable worksheet with '
              'source hash, page and SR provenance.',
        ]),
        _section(theme, 'Search examples', [
          'SR 316 or #316 — exact serial number.',
          'page 38 — every row printed on that page.',
          '13/G, 13G, Chak No. 13 Gijyani — chak code and spelling variants.',
          'square 16-19, killa 12, khasra 8/1 — identifier membership.',
          'sarsahi 420,000 — unit and printed amount.',
        ]),
        _section(theme, 'Deliberate limits', [
          'No unit conversion between Marla, Sarsahi, Kanal and Acre. Each printed row '
              'has its own rate and they are not interchangeable.',
          'Structure rate is shown as printed and is never added to a total.',
          'No default percentage, no implied conversion fee and no legal certification.',
          'Reports are estimates, not approved bills, tax demands or legal opinions.',
        ]),
        _section(theme, 'Seven original destinations', [
          'Search rates · Conversion fee · Saved rates · Billing history · Recent · '
              'PDF text search · App plan. Settings and backup are additional and do '
              'not replace any of them.',
        ]),
        _section(
          theme,
          'Source and data',
          [
            active == null
                ? 'No Gazette version is active.'
                : '${active.title} · ${active.pageCount} pages · '
                      '${active.state.name} · imported ${active.importedAtUtc}.',
            active == null ? '' : 'SHA-256 ${active.sha256}',
            'Everything is stored locally in an SQLite database. No telemetry, no '
                'automatic upload and no cloud dependency.',
          ].where((line) => line.isNotEmpty).toList(),
        ),
        _section(theme, 'Architecture summary', [
          'Flutter with Riverpod state, feature-first folders and a pure Dart domain '
              'layer. Drift/SQLite stores the Gazette rows, page text, favourites, '
              'recent views, worksheets and settings.',
          'Search, facets and exact decimal money arithmetic are unit-tested without '
              'a database. PDF and DOCX renderers share one immutable report model.',
          'Backups are verified ZIP archives containing the SQLite snapshot, source '
              'PDFs and a hash manifest; restore is staged and applied at next launch.',
        ]),
        const SizedBox(height: 8),
        Text(
          '$kAppName $kBuildLabel · English only · UK spelling · '
          'Asia/Karachi display times',
          style: theme.textTheme.bodySmall?.copyWith(color: Brand.green),
        ),
      ],
    );
  }

  Widget _section(ThemeData theme, String title, List<String> lines) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 6),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 6, right: 8),
                    child: Icon(Icons.circle, size: 6),
                  ),
                  Expanded(
                    child: Text(line, style: theme.textTheme.bodyMedium),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
