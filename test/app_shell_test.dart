import 'dart:io';

import 'package:dc_smart/app.dart';
import 'package:dc_smart/app_bootstrap.dart';
import 'package:dc_smart/core/app_info.dart';
import 'package:dc_smart/data/database.dart';
import 'package:dc_smart/data/repositories.dart';
import 'package:dc_smart/data/seed.dart';
import 'package:dc_smart/features/gazette/domain/models.dart';
import 'package:dc_smart/features/reports/adapters/report_service.dart';
import 'package:dc_smart/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory work;
  late AppDatabase database;
  late Bootstrap bootstrap;

  setUpAll(() async {
    work = Directory.systemTemp.createTempSync('dcsmart-ui-');
    database = openMemoryDatabase();
    final vault = Directory('${work.path}/vault');
    await SeedService(
      database,
      assets: DirectoryAssetSource(Directory.current),
      vaultDirectory: vault,
    ).seedIfNeeded();
    final rates = RateRepository(database);
    await rates.load();
    final pageText = PageTextRepository(database);
    await pageText.load(rates.activeDocument!.id);

    bootstrap = Bootstrap(
      database: database,
      rates: rates,
      billing: BillingRepository(database),
      saved: SavedRepository(database),
      recents: RecentRepository(database),
      pageText: pageText,
      supportDirectory: work,
      vaultDirectory: vault,
      restoreNotice: null,
    );
  });

  tearDownAll(() async {
    await database.close();
    if (work.existsSync()) work.deleteSync(recursive: true);
  });

  Future<void> pumpApp(
    WidgetTester tester, {
    Size size = const Size(1400, 900),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [bootstrapProvider.overrideWithValue(bootstrap)],
        child: const DcSmartApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
  }

  testWidgets('mobile eye opens and closes the developer profile', (
    tester,
  ) async {
    await pumpApp(tester, size: const Size(320, 640), textScale: 2);
    await tester.tap(find.byTooltip('About the Developer'));
    await tester.pumpAndSettle();
    expect(find.text('Web & Mobile App Developer'), findsOneWidget);
    final contact = find.byType(SelectableText);
    await tester.ensureVisible(contact);
    await tester.pumpAndSettle();
    expect(tester.widget<SelectableText>(contact).data, contains('Phone:'));
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('every destination renders without an exception', (tester) async {
    await pumpApp(tester);

    expect(find.text('2,334 rows'), findsOneWidget);
    expect(tester.takeException(), isNull);

    for (final label in [
      'Conversion fee',
      'Saved rates',
      'Billing history',
      'Recent',
      'PDF text search',
      'App plan',
      'Settings and backup',
      'Search rates',
    ]) {
      await tester.tap(find.text(label).first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: label);
    }
  });

  testWidgets('settings shows the active Gazette provenance', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Settings and backup').first);
    await tester.pumpAndSettle();

    expect(find.text('Active Gazette'), findsOneWidget);
    expect(find.textContaining('Bahawalnagar'), findsWidgets);
    expect(find.textContaining('2,334 rate rows'), findsOneWidget);
    await tester.drag(find.text('Active Gazette'), const Offset(0, -550));
    await tester.pumpAndSettle();
    expect(find.text('Create backup'), findsOneWidget);
    expect(find.text('Restore backup'), findsOneWidget);
    expect(find.text('Export history JSON'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('default town applies to both tabs and Reset', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Settings and backup').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('All towns').hitTestable().first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Town Committee Dahranwala').hitTestable().last);
    await tester.pumpAndSettle();
    expect(bootstrap.rates.defaultTown, kTownDahranwala);
    await tester.tap(find.text('Search rates').first);
    await tester.pumpAndSettle();
    expect(find.text('215 rows'), findsOneWidget);
    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(find.text('2,334 rows'), findsOneWidget);
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(find.text('215 rows'), findsOneWidget);
    await tester.tap(find.text('Conversion fee').first);
    await tester.pumpAndSettle();
    expect(find.text('Town Committee Dahranwala'), findsWidgets);
    await tester.runAsync(() => bootstrap.rates.saveDefaultTown(null));
  });

  testWidgets('app plan documents the limits in English', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('App plan').first);
    await tester.pumpAndSettle();

    expect(find.textContaining('not approved bills'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('conversion menus remain usable across empty results', (
    tester,
  ) async {
    await pumpApp(tester, size: const Size(1900, 850));
    Future<void> tap(String text) async {
      final target = find.text(text).hitTestable().last;
      await tester.tap(target);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }

    await tap('All keywords');
    await tap('Conversion fees');
    expect(find.text('44 rows'), findsOneWidget);
    await tap('Clear filters');
    expect(find.text('2,334 rows'), findsOneWidget);
    await tap('Reset');
    await tap('All circles');
    await tap('Chak No. 13 Gijyani');
    await tap('All classifications');
    await tap('Commercial');
    await tap('All locations');
    await tap('Main Road');
    await tap('All units');
    await tap('Sirsai (Sarsahi)');
    await tap('Conversion fees');
    expect(find.text('4 rows'), findsOneWidget);
    expect(find.textContaining('Showing all units'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationRail),
        matching: find.text('Conversion fee'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('44 rows'), findsOneWidget);
    await tap('All circles');
    await tap('Chak No. 13 Gijyani');
    await tap('All classifications');
    await tap('Commercial');
    await tap('All locations');
    await tap('Main Road');
    expect(find.text('4 rows'), findsOneWidget);
    expect(
      find.textContaining('Bahawalnagar Road Civil Hospital'),
      findsWidgets,
    );
    await tap('All units');
    await tap('Sirsai (Sarsahi)');
    expect(find.text('0 rows'), findsOneWidget);
    await tap('All towns');
    await tap('Town Committee Dahranwala');
    expect(find.text('0 rows'), findsOneWidget);
    await tap('Town Committee Dahranwala');
    await tap('Tehsil Council Chishtian');
    await tap('Clear filters');
    expect(find.text('44 rows'), findsOneWidget);
    await tap('Reset');
    expect(find.text('All towns'), findsWidgets);
  });

  test(
    'conversion fee phrases keep circle and road while resolving an unavailable unit',
    () {
      for (final phrase in [
        'Conversion fee',
        'Conversion fees',
        'conversion fees only',
        'Conversion fee only',
      ]) {
        final controller = RateSearchController(bootstrap.rates);
        addTearDown(controller.dispose);
        expect(
          controller.state.facets.circles,
          isNot(contains('Chak No .13 Gijyani')),
        );
        controller.setCircle('Chak No .13 Gijyani');
        controller.setClassification('Commercial');
        controller.setLocation('Main Road');
        controller.setUnit(Unit.sarsahi);
        controller.setText(phrase);
        controller.commit();
        expect(controller.state.clearedUnit, Unit.sarsahi);
        expect(
          controller.state.rows.map((r) => r.serial),
          unorderedEquals([318, 319, 399, 400]),
        );
        controller.setUnit(Unit.marla);
        expect(controller.state.total, 2);
        controller.setUnit(Unit.sarsahi);
        expect(controller.state.total, 0);
        controller.clearFilters();
        expect(controller.state.total, 44);
        controller.setText('SR 316 $phrase');
        controller.commit();
        expect(controller.state.rows.single.serial, 316);
      }
    },
  );

  test('published keywords, units and towns filter independently', () {
    final controller = RateSearchController(bootstrap.rates);
    addTearDown(controller.dispose);
    expect(controller.state.total, 2334);
    controller.setKeyword('Conversion fees');
    expect(controller.state.total, 44);
    expect(controller.state.rows.every((row) => row.conversionTag), isTrue);
    controller.setKeyword('Civil Hospital');
    controller.setConversionOnly(true);
    expect(controller.state.total, 8);
    controller.setText('sirsai');
    controller.clearFilters();
    expect(controller.state.spec.text, 'sirsai');
    expect(controller.state.total, 732);
    controller.reset();
    controller.setTown('Town Committee Dahranwala');
    expect(controller.state.total, 215);
    controller.setTown('Tehsil Council Chishtian');
    expect(controller.state.total, 43);
    controller.clearFilters();
    expect(controller.state.total, 2334);
    controller.setUnit(Unit.sarsahi);
    expect(controller.state.total, 732);
    expect(controller.state.facets.units, unorderedEquals(Unit.values));
    expect(
      controller.state.facets.keywords,
      containsAll(['Shop', 'Vacant', 'Constructed', 'Conversion fees']),
    );
  });

  testWidgets('filter panel stays open until Done and can be reshown', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('All keywords'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Conversion fees').hitTestable().last);
    await tester.pumpAndSettle();
    expect(find.text('Clear filters'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Clear filters'), findsNothing);
    expect(find.text('Filters (1)'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('filtersToggle')));
    await tester.pumpAndSettle();
    expect(find.text('Clear filters'), findsOneWidget);
    expect(find.text('44 rows'), findsOneWidget);
  });

  test('typed searches outside the selected town are still found', () {
    final controller = RateSearchController(bootstrap.rates);
    addTearDown(controller.dispose);
    controller.setTown(kTownDahranwala);
    controller.setText('SR 319');
    controller.commit();
    expect(controller.state.widened, isTrue);
    expect(controller.state.rows.single.serial, 319);
    controller.setTown(kTownDahranwala);
    expect(controller.state.widened, isFalse);
    expect(controller.state.total, 0);
  });

  test('Bajwa road appears under the Both sides filters', () {
    final controller = RateSearchController(bootstrap.rates);
    addTearDown(controller.dispose);
    controller.setCircle('Chak No. 13 Gijyani');
    controller.setKeyword('Both sides');
    controller.setClassification('Commercial');
    controller.setLocation('Main Road');
    controller.setUnit(Unit.sarsahi);
    expect(controller.state.rows.map((r) => r.serial), contains(401));
  });

  test('a PDF is produced for one rate and for a whole result list', () async {
    const service = ReportService();
    final rows = bootstrap.rates.all;
    final one = await service.rates([rows.first], source: 'test');
    expect(one.filename, 'DC-Smart-SR-${rows.first.serial}.pdf');
    final all = await service.rates(rows, source: 'test', filters: ['All']);
    expect(all.bytes.take(4), '%PDF'.codeUnits);
    expect(all.bytes.length, greaterThan(one.bytes.length));
  });

  testWidgets('system back returns to the previous page as it was left', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.enterText(find.byType(TextField).first, 'samanabad');
    await tester.pumpAndSettle();
    final rows = find.textContaining(RegExp(r'^[\d,]+ rows?$'));
    final count = tester.widget<Text>(rows).data;

    await tester.tap(find.text('Settings and backup').first);
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Search rates'),
      ),
      findsOneWidget,
    );
    expect(tester.widget<Text>(rows).data, count);
    expect(
      tester.widget<TextField>(find.byType(TextField).first).controller!.text,
      'samanabad',
    );
    expect(find.byTooltip('Share PDF on WhatsApp'), findsWidgets);
  });

  testWidgets('a past search is offered again and can be tapped', (
    tester,
  ) async {
    await pumpApp(tester);
    final field = find.byType(TextField).first;
    await tester.enterText(field, 'bajwa');
    await tester.pumpAndSettle();
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    await tester.tap(field);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ActionChip, 'bajwa'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(field).controller!.text, 'bajwa');
    expect(find.text('1 row'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('filters can be cleared without opening the panel', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('All keywords'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Conversion fees').hitTestable().last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('clearFiltersQuick')));
    await tester.pumpAndSettle();
    expect(find.text('2,334 rows'), findsOneWidget);
    expect(find.text('Filters'), findsOneWidget);
  });

  testWidgets('conversion tab keeps its own query', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Conversion fee').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('conversion'), findsWidgets);

    final field = find.byType(TextField).first;
    await tester.enterText(field, 'samanabad');
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Search rates').first);
    await tester.pumpAndSettle();
    expect(
      (tester.widget<TextField>(find.byType(TextField).first)).controller!.text,
      isEmpty,
    );
  });

  testWidgets('detail dialog calculates the SR319 sample exactly', (
    tester,
  ) async {
    await pumpApp(tester);

    final engine = bootstrap.rates.engine;
    final source = engine.search(
      const SearchSpec(town: kTownMunicipal, text: 'SR 319'),
      offset: 0,
      limit: 5,
    );
    expect(source.total, 1);
    final rate = source.rows.single;

    await tester.tap(find.text('Search rates').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'SR 319');
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Calculate').first);
    await tester.pumpAndSettle();

    expect(find.textContaining('SR ${rate.serial}'), findsWidgets);

    final dialogFields = find.descendant(
      of: find.byType(Dialog),
      matching: find.byType(TextField),
    );
    expect(dialogFields, findsWidgets);
    await tester.enterText(dialogFields.first, '4');
    await tester.pumpAndSettle();

    final values = tester
        .widgetList<TextField>(dialogFields)
        .map((field) => field.controller?.text ?? '')
        .toList();
    expect(values, contains('4'));
    expect(find.textContaining('1,525,000'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('layouts hold from 320px to desktop at 200% text (T34)', (
    tester,
  ) async {
    for (final size in const [
      Size(320, 640),
      Size(360, 800),
      Size(768, 1024),
      Size(1024, 768),
      Size(1400, 900),
    ]) {
      for (final scale in const [1.0, 2.0]) {
        await pumpApp(tester, size: size, textScale: scale);
        expect(
          tester.takeException(),
          isNull,
          reason: '$size at ${scale}x on the search screen',
        );

        for (final label in const [
          'Conversion fee',
          'Saved rates',
          'Billing history',
          'Recent',
          'PDF text search',
          'App plan',
          'Settings and backup',
        ]) {
          if (size.width >= 900) {
            final rail = find.byType(NavigationRail);
            final target = size.width >= 1220
                ? find.descendant(of: rail, matching: find.text(label))
                : find.descendant(
                    of: rail,
                    matching: find.byIcon(_destinationIcon(label)),
                  );
            await tester.ensureVisible(target.first);
            await tester.tap(target.first);
          } else {
            tester.state<ScaffoldState>(find.byType(Scaffold)).openDrawer();
            await tester.pumpAndSettle();
            final drawerItem = find.descendant(
              of: find.byType(Drawer),
              matching: find.text(label),
            );
            await tester.scrollUntilVisible(
              drawerItem,
              120,
              scrollable: find.descendant(
                of: find.byType(Drawer),
                matching: find.byType(Scrollable),
              ),
            );
            await tester.ensureVisible(drawerItem);
            await tester.pumpAndSettle();
            await tester.tap(drawerItem);
          }
          await tester.pumpAndSettle();
          final error = tester.takeException();
          if (error != null) {
            // ignore: avoid_print
            print(
              error is FlutterError ? error.toStringDeep() : error.toString(),
            );
          }
          expect(error, isNull, reason: '$size at ${scale}x on $label');
          expect(
            find.descendant(
              of: find.byType(AppBar),
              matching: find.text(label),
            ),
            findsOneWidget,
            reason: '$size at ${scale}x did not navigate to $label',
          );
        }
      }
    }
  });

  testWidgets('T33: light, dark and system modes render cleanly at 200% text', (
    tester,
  ) async {
    await pumpApp(tester, size: const Size(1280, 800), textScale: 2.0);
    await tester.tap(find.byTooltip('Settings and backup').first);
    await tester.pumpAndSettle();

    for (final label in const ['Light', 'Dark', 'System']) {
      await tester.tap(find.text(label).first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Theme $label');
    }
  });
  testWidgets('Settings Clear data button asks first, then empties', (
    tester,
  ) async {
    await pumpApp(tester, size: const Size(1400, 2400));
    await tester.tap(find.text('Settings and backup').first);
    await tester.pumpAndSettle();
    final button = find.widgetWithText(OutlinedButton, 'Clear data');
    await tester.tap(button);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(bootstrap.rates.all, isNotEmpty);

    await tester.tap(button);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Delete data'));
    // The database work needs real async time while the spinner is running.
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();
    expect(bootstrap.rates.all, isEmpty);
    expect(tester.takeException(), isNull);

    for (final label in const [
      'Search rates',
      'Conversion fee',
      'Saved rates',
      'Billing history',
      'Recent',
      'PDF text search',
      'App plan',
    ]) {
      await tester.tap(find.text(label).first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: label);
    }
  });

  test('the app ships without any Gazette', () {
    expect(
      File('pubspec.yaml').readAsStringSync(),
      isNot(contains('assets/gazette')),
    );
  });
}

IconData _destinationIcon(String label) => switch (label) {
  'Conversion fee' => Icons.percent,
  'Saved rates' => Icons.star_border,
  'Billing history' => Icons.receipt_long_outlined,
  'Recent' => Icons.history,
  'PDF text search' => Icons.find_in_page_outlined,
  'App plan' => Icons.help_outline,
  'Settings and backup' => Icons.settings_outlined,
  _ => Icons.search,
};
