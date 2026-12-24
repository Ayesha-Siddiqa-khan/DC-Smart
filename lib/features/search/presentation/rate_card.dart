import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/formatters.dart';
import '../../../core/theme.dart';
import '../../../providers.dart';
import '../../gazette/domain/models.dart';
import '../../rate_detail/presentation/rate_detail_dialog.dart';
import '../../reports/presentation/share_rates.dart';
import '../../search/domain/search_engine.dart';

class BadgeChip extends StatelessWidget {
  const BadgeChip(this.label, {super.key, this.tone});
  final String label;
  final Color? tone;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = tone ?? scheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class RateCard extends ConsumerWidget {
  const RateCard({
    super.key,
    required this.rate,
    required this.query,
    this.onOpen,
    this.showSource = true,
  });

  final RateRecord rate;
  final String query;
  final VoidCallback? onOpen;
  final bool showSource;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final favourites = ref.watch(favouritesProvider);
    final isFavourite = favourites.valueOrNull?.contains(rate.key) ?? false;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      Formatters.propertyArea(rate.propertyArea),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (!showSource)
                    IconButton(
                      tooltip: isFavourite ? 'Remove saved rate' : 'Save rate',
                      icon: Icon(
                        isFavourite ? Icons.star : Icons.star_border,
                        color: isFavourite ? Brand.gold : null,
                      ),
                      onPressed: () async {
                        final added = await ref
                            .read(favouritesProvider.notifier)
                            .toggle(rate.key);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              added
                                  ? 'Saved SR ${rate.serial}.'
                                  : 'Removed SR ${rate.serial} from saved rates.',
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                '${rate.town} · ${rate.revenueCircle}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  BadgeChip(rate.classification),
                  BadgeChip(rate.location, tone: scheme.secondary),
                  BadgeChip(rate.unit.label, tone: scheme.tertiary),
                  if (rate.conversionTag)
                    BadgeChip('Conversion fee', tone: Brand.gold),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.end,
                spacing: 12,
                runSpacing: 2,
                children: [
                  RichText(
                    text: TextSpan(
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                      ),
                      children: [
                        TextSpan(text: 'Rs ${rate.dcRateRaw}'),
                        TextSpan(
                          text: ' / ${rate.unit.label}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    'SR ${rate.serial} · p ${rate.pageNo}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              if (rate.structureRateRaw.trim().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    'Structure rate (as printed, not included): Rs ${rate.structureRateRaw}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              if (rate.squareNo.isNotEmpty ||
                  rate.killaNo.isNotEmpty ||
                  rate.khasraNo.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    [
                      if (rate.squareNo.isNotEmpty)
                        'Square ${rate.squareDisplay}',
                      if (rate.killaNo.isNotEmpty) 'Killa ${rate.killaDisplay}',
                      if (rate.khasraNo.isNotEmpty)
                        'Khasra ${rate.khasraDisplay}',
                    ].join('  ·  '),
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  TextButton.icon(
                    onPressed: onOpen,
                    icon: const Icon(Icons.article_outlined, size: 18),
                    label: const Text('Details'),
                  ),
                  TextButton.icon(
                    onPressed: () => openRateDetail(
                      context,
                      ref,
                      rate,
                      startCalculator: true,
                    ),
                    icon: const Icon(Icons.calculate_outlined, size: 18),
                    label: const Text('Calculate'),
                  ),
                  IconButton(
                    tooltip: 'Share PDF on WhatsApp',
                    icon: const Icon(Icons.share, size: 20),
                    color: Brand.green,
                    onPressed: () => shareRatesPdf(context, ref, [rate]),
                  ),
                  if (showSource)
                    IconButton(
                      tooltip: isFavourite ? 'Remove saved rate' : 'Save rate',
                      icon: Icon(
                        isFavourite ? Icons.star : Icons.star_border,
                        color: isFavourite ? Brand.gold : null,
                      ),
                      onPressed: () async {
                        final added = await ref
                            .read(favouritesProvider.notifier)
                            .toggle(rate.key);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              added
                                  ? 'Saved SR ${rate.serial}.'
                                  : 'Removed SR ${rate.serial} from saved rates.',
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
              if (query.trim().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: _matchHint(rate, query, theme, scheme),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _matchHint(
    RateRecord rate,
    String query,
    ThemeData theme,
    ColorScheme scheme,
  ) {
    final tokens = SearchEngine.parseQuery(query).tokens;
    if (tokens.isEmpty) return const SizedBox.shrink();
    final matched = tokens
        .where((token) => rate.searchText.contains(token))
        .map((token) => token.toUpperCase())
        .join(', ');
    if (matched.isEmpty) return const SizedBox.shrink();
    return Text(
      'Matched: $matched',
      style: theme.textTheme.bodySmall?.copyWith(color: scheme.primary),
    );
  }
}

String rateLocationLine(RateRecord rate) =>
    '${rate.town}, ${rate.revenueCircle}, ${rate.propertyArea}, ${rate.unit.label}';
