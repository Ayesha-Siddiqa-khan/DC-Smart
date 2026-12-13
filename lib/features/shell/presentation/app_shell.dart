import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_info.dart';
import '../../../core/theme.dart';
import '../../../providers.dart';
import '../../bills/presentation/history_page.dart';
import '../../gazette/presentation/pdf_text_search_page.dart';
import '../../saved/presentation/keys_page.dart';
import '../../search/presentation/search_page.dart';
import '../../settings/presentation/app_plan_page.dart';
import '../../settings/presentation/settings_page.dart';

class _Destination {
  const _Destination(
    this.label,
    this.shortLabel,
    this.icon,
    this.selectedIcon,
    this.builder,
  );
  final String label;
  final String shortLabel;
  final IconData icon;
  final IconData selectedIcon;
  final Widget Function() builder;
}

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  int _index = 0;

  static final List<_Destination> _destinations = [
    _Destination(
      'Search rates',
      'Search',
      Icons.search,
      Icons.search,
      () => const SearchPage(),
    ),
    _Destination(
      'Conversion fee',
      'Conversion',
      Icons.percent,
      Icons.percent,
      () => const SearchPage(conversionMode: true),
    ),
    _Destination(
      'Saved rates',
      'Saved',
      Icons.star_border,
      Icons.star,
      () => const KeysPage(source: KeySource.saved, key: ValueKey('saved')),
    ),
    _Destination(
      'Billing history',
      'History',
      Icons.receipt_long_outlined,
      Icons.receipt_long,
      () => const BillingHistoryPage(),
    ),
    _Destination(
      'Recent',
      'Recent',
      Icons.history,
      Icons.history,
      () => const KeysPage(source: KeySource.recent, key: ValueKey('recent')),
    ),
    _Destination(
      'PDF text search',
      'PDF text',
      Icons.find_in_page_outlined,
      Icons.find_in_page,
      () => const PdfTextSearchPage(),
    ),
    _Destination(
      'App plan',
      'Plan',
      Icons.help_outline,
      Icons.help,
      () => const AppPlanPage(),
    ),
    _Destination(
      'Settings and backup',
      'Settings',
      Icons.settings_outlined,
      Icons.settings,
      () => const SettingsPage(),
    ),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notice = ref.read(bootstrapProvider).restoreNotice;
      if (notice == null || !mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(notice), duration: const Duration(seconds: 8)),
      );
    });
  }

  void _select(int index) {
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 900;
    final destination = _destinations[_index];
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/DC Smart Municipal Billing Icon.png',
                width: 34,
                height: 34,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'DC Smart',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    destination.label,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFFD7E8DD),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: themeMode == ThemeMode.dark
                ? 'Use light theme'
                : 'Use dark theme',
            icon: Icon(
              themeMode == ThemeMode.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
            onPressed: () {
              ref
                  .read(themeModeProvider.notifier)
                  .select(
                    themeMode == ThemeMode.dark
                        ? ThemeMode.light
                        : ThemeMode.dark,
                  );
            },
          ),
          IconButton(
            tooltip: 'Settings and backup',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => setState(() => _index = _destinations.length - 1),
          ),
          const SizedBox(width: 4),
        ],
      ),
      drawer: wide ? null : _drawer(),
      body: wide
          ? Row(
              children: [
                NavigationRail(
                  extended: width >= 1220,
                  minExtendedWidth: 210,
                  selectedIndex: _index,
                  onDestinationSelected: _select,
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.surfaceContainerLowest,
                  leading: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(
                        'assets/DC Smart Municipal Billing Icon.png',
                        width: 32,
                        height: 32,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  destinations: [
                    for (final item in _destinations)
                      NavigationRailDestination(
                        icon: Icon(item.icon),
                        selectedIcon: Icon(
                          item.selectedIcon,
                          color: Brand.green,
                        ),
                        label: Text(item.label),
                      ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: _body()),
              ],
            )
          : _body(),
      bottomNavigationBar: wide
          ? null
          : BottomNavigationBar(
              currentIndex: _index > 3 ? 0 : _index,
              onTap: _select,
              type: BottomNavigationBarType.fixed,
              items: [
                for (final item in _destinations.take(4))
                  BottomNavigationBarItem(
                    icon: Icon(item.icon),
                    activeIcon: Icon(item.selectedIcon),
                    label: item.shortLabel,
                  ),
              ],
            ),
    );
  }

  Widget _body() {
    return IndexedStack(
      index: _index,
      children: [for (final item in _destinations) item.builder()],
    );
  }

  Widget _drawer() {
    return Drawer(
      child: SafeArea(
        child: ListView(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
              decoration: const BoxDecoration(color: Brand.green),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset(
                          'assets/DC Smart Municipal Billing Icon.png',
                          width: 40,
                          height: 40,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'DC Smart',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$kSeedDistrict · $kSeedTehsil · $kSeedFinancialYear',
                    style: const TextStyle(
                      color: Color(0xFFD7E8DD),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            for (var i = 0; i < _destinations.length; i++)
              ListTile(
                leading: Icon(
                  i == _index
                      ? _destinations[i].selectedIcon
                      : _destinations[i].icon,
                  color: i == _index ? Brand.green : null,
                ),
                title: Text(_destinations[i].label),
                selected: i == _index,
                onTap: () {
                  Navigator.of(context).pop();
                  _select(i);
                },
              ),
          ],
        ),
      ),
    );
  }
}
