import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mazenx_portfolio/mazenx_portfolio.dart';

/// The bundled snapshot, read from disk.
final snapshot = File('assets/portfolio.json').readAsStringSync();

/// Serves the package's assets from disk under their package path.
class _DiskBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    final path = key.replaceFirst('packages/mazenx_portfolio/', '');
    final bytes = File(path).readAsBytesSync();
    return ByteData.sublistView(bytes);
  }
}

const offline = PortfolioConfig(loadLive: false, networkImages: false);

Future<void> pumpPage(
  WidgetTester tester, {
  PortfolioConfig config = offline,
  PortfolioTheme? theme,
  String language = 'en',
  Size size = const Size(1280, 900),
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: PortfolioPage(
          data: PortfolioData.parse(snapshot),
          config: config,
          theme: theme ?? PortfolioTheme.myflixDark().copyWith(animate: false),
          languageCode: language,
        ),
      ),
    ),
  );
  await tester.pump();
}

Future<void> scrollTo(WidgetTester tester, Finder finder) => tester
    .scrollUntilVisible(finder, 400, scrollable: find.byType(Scrollable).first);

/// The sections on the page, top to bottom (by their keys).
List<String> renderedSections(WidgetTester tester) {
  const names = [
    'hero',
    'intro',
    'projects',
    'experience',
    'studio',
    'about',
    'toolkit',
    'languages',
    'education',
    'honors',
    'support',
    'contact',
    'footer',
    'faq',
  ];
  final found = <(double, String)>[];
  for (final n in names) {
    final f = find.byKey(PortfolioPage.sectionKey(n), skipOffstage: false);
    if (f.evaluate().isNotEmpty) {
      found.add((tester.getTopLeft(f).dy, n));
    }
  }
  found.sort((a, b) => a.$1.compareTo(b.$1));
  return [for (final (_, n) in found) n];
}

Finder inHeader(String text) => find.descendant(
  of: find.byKey(PortfolioPage.headerKey),
  matching: find.text(text),
);

final faq = PortfolioSection.custom(
  id: 'faq',
  eyebrow: 'Questions',
  title: 'Asked often',
  icon: Icons.help_outline,
  builder: (context, theme) =>
      Text('Custom body', style: TextStyle(color: theme.accent)),
);

void main() {
  group('content', () {
    test('the bundled snapshot has every section of the site', () {
      final data = PortfolioData.parse(snapshot);
      expect(
        data.languages,
        containsAll([
          'en',
          'ar',
          'de',
          'es',
          'fr',
          'hi',
          'it',
          'ja',
          'ko',
          'ru',
          'tr',
          'zh',
        ]),
      );
      expect(data.rtl, contains('ar'));
      expect(
        data.nav.map((l) => l.anchor),
        containsAll([
          'work',
          'experience',
          'studio',
          'about',
          'support',
          'contact',
        ]),
      );
      expect(data.heroActions.map((l) => l.url), contains('#work'));
      expect(
        data.heroLinks.map((l) => l.icon),
        containsAll(['linkedin', 'github', 'whatsapp', 'studio', 'code']),
      );
      expect(
        data.projects.map((p) => p.id),
        containsAll([
          'doctorvoice',
          'penguin',
          'flexonexus',
          'leango',
          'rasid',
          'packages',
          'myflix',
          'aware',
          'samsarly',
        ]),
      );
      final leango = data.projects.firstWhere((p) => p.id == 'leango');
      expect(leango.apps, hasLength(7));
      expect(leango.tags, contains('Flutter'));
      final myflix = data.projects.firstWhere((p) => p.id == 'myflix');
      expect(myflix.apps.map((a) => a.name), [
        'MyFlix Plus app',
        'MyFlix Remote app',
      ]);
      expect(data.games, hasLength(3));
      expect(
        data.games.first.links.map((l) => l.icon),
        containsAll(['store', 'github']),
      );
      expect(data.jobs, hasLength(8));
      expect(data.toolGroups, hasLength(4));
      expect(data.spokenLanguages, hasLength(3));
      expect(data.schools.first.logo?.src, 'assets/scu-logo.webp');
      expect(data.schools.first.logo?.darkTint, 'white');
      expect(data.honorPhotos.length, greaterThanOrEqualTo(7));
      expect(data.certificates.length, greaterThanOrEqualTo(10));
      expect(data.supportLinks.map((l) => l.icon), ['instapay', 'paypal']);
      expect(data.contactLinks.first.icon, 'download');
      expect(data.text(data.heroTitle, 'en'), contains('<em>'));
      expect(
        data.text(data.workHeading.title, 'xx'),
        data.text(data.workHeading.title, 'en'),
      );
    });

    test('every bundled image exists for every picture in the content', () {
      final missing = <String>[];
      void walk(Object? node) {
        if (node is Map) {
          for (final e in node.entries) {
            if ((e.key == 'src' || e.key == 'srcDark') && e.value is String) {
              final name = PortfolioImage.bundledName(e.value as String);
              if (!File('assets/images/$name').existsSync()) missing.add(name);
            }
            walk(e.value);
          }
        } else if (node is List) {
          node.forEach(walk);
        }
      }

      walk((jsonDecode(snapshot) as Map)['content']);
      expect(missing, isEmpty);
    });

    test('an image says how it is cropped', () {
      PortfolioImage img(Object? align) =>
          PortfolioImage.parse({'src': 'a.webp', 'align': align})!;
      expect(img('top').alignment, Alignment.topCenter);
      expect(img('bottom-right').alignment, Alignment.bottomRight);
      expect(img('center').alignment, Alignment.center);
      expect(img(null).alignment, Alignment.center);
      expect(img('sideways').alignment, Alignment.center);
      expect(img(3).align, isNull);
      final data = PortfolioData.parse(snapshot);
      expect(data.educationPhoto!.alignment, Alignment.topCenter);
    });

    test('a broken file is a FormatException', () {
      expect(() => PortfolioData.parse('{}'), throwsFormatException);
      expect(() => PortfolioData.parse('not json'), throwsFormatException);
    });
  });

  group('loader', () {
    test('falls back to the bundled copy when the fetch fails', () async {
      final loader = PortfolioLoader(
        config: const PortfolioConfig(),
        bundle: _DiskBundle(),
        client: MockClient((_) async => http.Response('nope', 500)),
      );
      final shown = await loader.load().toList();
      expect(shown, hasLength(1));
      expect(shown.single.projects, isNotEmpty);
    });

    test('falls back to the bundled copy when offline', () async {
      final loader = PortfolioLoader(
        config: const PortfolioConfig(),
        bundle: _DiskBundle(),
        client: MockClient((_) async => throw const SocketException('offline')),
      );
      expect(await loader.load().toList(), hasLength(1));
    });

    test('shows the cache, then the live copy, and caches it', () async {
      final live = snapshot.replaceFirst('"version":2', '"version":2,"x":1');
      String? saved;
      final loader = PortfolioLoader(
        config: PortfolioConfig(
          readCache: () async => snapshot,
          writeCache: (json) async => saved = json,
        ),
        bundle: _DiskBundle(),
        client: MockClient(
          (_) async => http.Response.bytes(utf8.encode(live), 200),
        ),
      );
      expect(await loader.load().toList(), hasLength(2));
      expect(saved, live);
    });

    test('a broken live file is ignored', () async {
      String? saved;
      final loader = PortfolioLoader(
        config: PortfolioConfig(writeCache: (json) async => saved = json),
        bundle: _DiskBundle(),
        client: MockClient((_) async => http.Response('<html>', 200)),
      );
      expect(await loader.load().toList(), hasLength(1));
      expect(saved, isNull);
    });
  });

  group('support', () {
    test('Android and iOS never get links', () {
      for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
        expect(
          PortfolioSupport.forPlatform(
            hasStoreBilling: false,
            platform: platform,
            isWeb: false,
          ),
          PortfolioSupport.hidden,
        );
        expect(
          PortfolioSupport.forPlatform(
            hasStoreBilling: true,
            platform: platform,
            isWeb: false,
          ),
          PortfolioSupport.custom,
        );
      }
    });

    test('the web, Windows, macOS and Linux get links', () {
      expect(
        PortfolioSupport.forPlatform(
          hasStoreBilling: false,
          platform: TargetPlatform.android,
          isWeb: true,
        ),
        PortfolioSupport.links,
      );
      for (final platform in [
        TargetPlatform.windows,
        TargetPlatform.macOS,
        TargetPlatform.linux,
      ]) {
        expect(
          PortfolioSupport.forPlatform(
            hasStoreBilling: true,
            platform: platform,
            isWeb: false,
          ),
          PortfolioSupport.links,
        );
      }
    });

    testWidgets('links shows InstaPay and PayPal', (tester) async {
      await pumpPage(
        tester,
        config: offline.copyWith(support: PortfolioSupport.links),
      );
      await scrollTo(tester, find.text('Tip with PayPal'));
      expect(find.text('Tip with InstaPay'), findsOneWidget);
    });

    testWidgets('custom renders the app builder instead of the links', (
      tester,
    ) async {
      await pumpPage(
        tester,
        config: offline.copyWith(
          support: PortfolioSupport.custom,
          supportBuilder: (_) => const Text('Store tips here'),
        ),
      );
      await scrollTo(tester, find.text('Store tips here'));
      expect(find.text('Tip with PayPal'), findsNothing);
    });

    testWidgets('hidden has no support section', (tester) async {
      await pumpPage(
        tester,
        config: offline.copyWith(support: PortfolioSupport.hidden),
      );
      await scrollTo(tester, find.byKey(PortfolioPage.sectionKey('footer')));
      expect(find.byKey(PortfolioPage.sectionKey('support')), findsNothing);
    });
  });

  group('page', () {
    testWidgets('the header follows the sections and scrolls', (tester) async {
      await pumpPage(
        tester,
        config: offline.copyWith(support: PortfolioSupport.hidden).without({
          PortfolioSectionId.studio,
        }),
      );
      final bar = find.byKey(PortfolioPage.headerKey);
      expect(
        find.descendant(of: bar, matching: find.text('Work')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: bar, matching: find.text('MazenX Studio')),
        findsNothing,
      );
      expect(
        find.descendant(of: bar, matching: find.text('Support')),
        findsNothing,
      );
      await tester.tap(
        find.descendant(of: bar, matching: find.text('Experience')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(PortfolioPage.sectionKey('experience')),
        findsOneWidget,
      );
      final scrollable = tester.state<ScrollableState>(
        find.byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
        ),
      );
      expect(scrollable.position.pixels, greaterThan(500));
    });

    testWidgets('the header can have a back arrow and drop its parts', (
      tester,
    ) async {
      var backs = 0;
      await pumpPage(
        tester,
        config: offline.copyWith(
          // With a back arrow the logo hides by default.
          onBack: () => backs++,
          showMenu: false,
        ),
      );
      final bar = find.byKey(PortfolioPage.headerKey);
      await tester.tap(
        find.descendant(
          of: bar,
          matching: find.byIcon(Icons.arrow_back_rounded),
        ),
      );
      expect(backs, 1);
      expect(
        find.descendant(of: bar, matching: find.text('Work')),
        findsNothing,
      );
      expect(
        find.descendant(of: bar, matching: find.text('MazenX')),
        findsNothing,
      );
    });

    testWidgets('the header hides while scrolling down', (tester) async {
      await pumpPage(
        tester,
        config: offline.copyWith(hideHeaderOnScroll: true),
      );
      expect(find.byKey(PortfolioPage.headerKey), findsOneWidget);
      final page = find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .first;
      await tester.drag(page, const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(find.byKey(PortfolioPage.headerKey), findsNothing);
      // A finger moving up the page, with frames while it moves (the header
      // floats back in only while the scroll is going up).
      final finger = await tester.startGesture(tester.getCenter(page));
      for (var i = 0; i < 10; i++) {
        await finger.moveBy(const Offset(0, 20));
        await tester.pump();
      }
      await finger.up();
      await tester.pumpAndSettle();
      expect(find.byKey(PortfolioPage.headerKey), findsOneWidget);
    });

    testWidgets('full-screen support fills the page and scrolls on', (
      tester,
    ) async {
      await pumpPage(
        tester,
        config: offline
            .copyWith(
              support: PortfolioSupport.links,
              supportStyle: PortfolioSupportStyle.fullScreen,
            )
            .moveBefore(PortfolioSectionId.support, PortfolioSectionId.hero),
      );
      expect(renderedSections(tester).first, 'support');
      final support = find.byKey(PortfolioPage.sectionKey('support'));
      // The page is 900 high: support takes all of it below the header.
      expect(tester.getSize(support).height, greaterThanOrEqualTo(900 - 68));
      expect(find.text('Tip with PayPal'), findsOneWidget);
      await tester.tap(find.text('See my work'));
      await tester.pumpAndSettle();
      final page = tester.state<ScrollableState>(
        find
            .byWidgetPredicate(
              (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
            )
            .first,
      );
      expect(page.position.pixels, greaterThan(600));
    });

    testWidgets('hidden projects stay hidden', (tester) async {
      await pumpPage(
        tester,
        config: offline.copyWith(hiddenProjects: {'myflix'}),
      );
      await scrollTo(tester, find.text('Samsarly'));
      expect(find.text('MyFlix Plus + Remote'), findsNothing);
    });

    testWidgets('hero actions and links are there', (tester) async {
      final opened = <String>[];
      await pumpPage(tester, config: offline.copyWith(onOpenLink: opened.add));
      expect(find.text('Explore selected work'), findsOneWidget);
      expect(find.textContaining('WHATSAPP'), findsOneWidget);
      await tester.tap(find.textContaining('WHATSAPP'));
      expect(opened, ['https://wa.me/201034343606']);
    });

    testWidgets('a custom style shows on the rendered text', (tester) async {
      await pumpPage(
        tester,
        theme: PortfolioTheme.myflixLight().copyWith(
          animate: false,
          styles: {
            PortfolioTextRole.sectionTitle: const TextStyle(fontSize: 77),
          },
        ),
      );
      await scrollTo(
        tester,
        find.textContaining('Selected work', findRichText: true),
      );
      final text = tester.widget<RichText>(
        find.byWidgetPredicate(
          (w) =>
              w is RichText && w.text.toPlainText().startsWith('Selected work'),
        ),
      );
      // The title's own span (under the default text style) has the size.
      expect(text.text.toStringDeep(), contains('size: 77.0'));
    });

    testWidgets('the image builder gets each picture\'s alignment', (
      tester,
    ) async {
      final specs = <PortfolioImageSpec>[];
      await pumpPage(
        tester,
        theme: PortfolioTheme.myflixDark().copyWith(
          animate: false,
          imageBuilder: (_, spec) {
            specs.add(spec);
            return spec.defaultImage;
          },
        ),
      );
      final photo = specs.firstWhere(
        (s) => s.asset.endsWith('graduation-photo.webp'),
      );
      expect(photo.alignment, Alignment.topCenter);
      expect(specs.where((s) => s.alignment == Alignment.center), isNotEmpty);
    });

    testWidgets('a button builder replaces the default buttons', (
      tester,
    ) async {
      await pumpPage(
        tester,
        theme: PortfolioTheme.myflixDark().copyWith(
          animate: false,
          buttonBuilder: (_, b) =>
              TextButton(onPressed: b.onPressed, child: Text('BTN ${b.label}')),
        ),
      );
      expect(find.text('BTN Explore selected work'), findsOneWidget);
    });

    testWidgets('the language menu switches the page language', (tester) async {
      final picked = <String>[];
      tester.view
        ..physicalSize = const Size(1280, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PortfolioPage(
              data: PortfolioData.parse(snapshot),
              config: offline,
              onLanguageChanged: picked.add,
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(
        find.descendant(
          of: find.byKey(PortfolioPage.headerKey),
          matching: find.text('English'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('العربية'));
      await tester.pumpAndSettle();
      expect(picked, ['ar']);
      final direction = tester.widget<Directionality>(
        find
            .ancestor(
              of: find.byType(CustomScrollView),
              matching: find.byType(Directionality),
            )
            .first,
      );
      expect(direction.textDirection, TextDirection.rtl);
    });

    testWidgets('the light / dark switch changes the look', (tester) async {
      final modes = <bool>[];
      tester.view
        ..physicalSize = const Size(1280, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PortfolioPage(
              data: PortfolioData.parse(snapshot),
              config: offline,
              dark: false,
              onDarkChanged: modes.add,
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.text('Dark mode'));
      await tester.pump();
      expect(modes, [true]);
      expect(find.text('Light mode'), findsOneWidget);
    });

    testWidgets('apps can hide the language menu and the switch', (
      tester,
    ) async {
      await pumpPage(
        tester,
        config: offline.copyWith(
          showLanguagePicker: false,
          showThemeToggle: false,
        ),
      );
      final header = find.byKey(PortfolioPage.headerKey);
      expect(header, findsOneWidget);
      expect(
        find.descendant(of: header, matching: find.text('English')),
        findsNothing,
      );
      expect(find.text('Light mode'), findsNothing);
      expect(find.text('Dark mode'), findsNothing);
    });

    testWidgets('one theme given hides the switch', (tester) async {
      await pumpPage(tester);
      expect(find.text('Light mode'), findsNothing);
      expect(find.text('Dark mode'), findsNothing);
    });

    testWidgets('Arabic reads right to left', (tester) async {
      await pumpPage(tester, language: 'ar', size: const Size(400, 900));
      final direction = tester.widget<Directionality>(
        find
            .ancestor(
              of: find.byType(CustomScrollView),
              matching: find.byType(Directionality),
            )
            .first,
      );
      expect(direction.textDirection, TextDirection.rtl);
    });

    testWidgets('a phone shows one column and no overflow', (tester) async {
      await pumpPage(
        tester,
        size: const Size(390, 844),
        theme: PortfolioTheme.myflixLight().copyWith(animate: false),
      );
      await scrollTo(tester, find.byKey(PortfolioPage.sectionKey('footer')));
      expect(tester.takeException(), isNull);
    });
  });

  group('sections', () {
    test('helpers edit the site order', () {
      List<Object> ids(PortfolioConfig c) => [
        for (final s in c.resolveSections())
          switch (s) {
            PortfolioBuiltInSection(:final id) => id,
            PortfolioCustomSection(:final id) => id,
          },
      ];
      const d = PortfolioConfig.defaults();
      expect(ids(d), PortfolioSectionId.values);
      expect(
        ids(d.without({PortfolioSectionId.studio})),
        isNot(contains(PortfolioSectionId.studio)),
      );
      final moved = ids(
        d.moveBefore(PortfolioSectionId.contact, PortfolioSectionId.projects),
      );
      expect(moved.take(3), [
        PortfolioSectionId.hero,
        PortfolioSectionId.contact,
        PortfolioSectionId.projects,
      ]);
      final added = ids(d.insertAfter(PortfolioSectionId.projects, faq));
      expect(
        added.indexOf('faq'),
        added.indexOf(PortfolioSectionId.projects) + 1,
      );
      final after = ids(
        d.moveAfter(PortfolioSectionId.hero, PortfolioSectionId.contact),
      );
      expect(after.last, PortfolioSectionId.hero);
      // On an explicit list the helpers edit that list.
      final explicit = ids(
        offline
            .copyWith(
              sections: const [
                PortfolioSection.builtIn(PortfolioSectionId.contact),
                PortfolioSection.builtIn(PortfolioSectionId.hero),
              ],
            )
            .without({PortfolioSectionId.hero}),
      );
      expect(explicit, [PortfolioSectionId.contact]);
    });

    test('the site order applies to the defaults, an app list wins', () {
      final site = [
        PortfolioSectionId.hero,
        PortfolioSectionId.contact,
        PortfolioSectionId.projects,
      ];
      final defaults = const PortfolioConfig.defaults().resolveSections(site);
      expect(
        [for (final s in defaults) (s as PortfolioBuiltInSection).id].take(3),
        site,
      );
      // Edits apply on top of the site's order.
      final edited = const PortfolioConfig.defaults()
          .without({PortfolioSectionId.contact})
          .resolveSections(site);
      expect(
        [for (final s in edited) (s as PortfolioBuiltInSection).id].take(2),
        [PortfolioSectionId.hero, PortfolioSectionId.projects],
      );
      const app = PortfolioConfig(
        sections: [
          PortfolioSection.builtIn(PortfolioSectionId.projects),
          PortfolioSection.builtIn(PortfolioSectionId.hero),
        ],
      );
      expect(app.resolveSections(site), app.sections);
    });

    testWidgets('the page follows the order', (tester) async {
      await pumpPage(
        tester,
        config: offline.moveBefore(
          PortfolioSectionId.contact,
          PortfolioSectionId.projects,
        ),
      );
      final order = renderedSections(tester);
      expect(order.indexOf('contact'), lessThan(order.indexOf('projects')));
      expect(order.indexOf('hero'), lessThan(order.indexOf('contact')));
    });

    testWidgets('the JSON order applies, an app list beats it', (tester) async {
      final json = jsonDecode(snapshot) as Map<String, Object?>;
      (json['content']! as Map)['sectionOrder'] = [
        'top',
        'experience',
        'work',
        'contact',
      ];
      final data = PortfolioData.parse(jsonEncode(json));
      Future<void> pump(PortfolioConfig config) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: PortfolioPage(
                data: data,
                config: config,
                theme: PortfolioTheme.myflixDark().copyWith(animate: false),
              ),
            ),
          ),
        );
        await tester.pump();
      }

      tester.view
        ..physicalSize = const Size(1280, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pump(offline);
      var order = renderedSections(tester);
      expect(order.indexOf('experience'), lessThan(order.indexOf('projects')));
      await pump(
        offline.copyWith(
          sections: const [
            PortfolioSection.builtIn(PortfolioSectionId.projects),
            PortfolioSection.builtIn(PortfolioSectionId.experience),
          ],
        ),
      );
      order = renderedSections(tester);
      expect(order, ['projects', 'experience', 'footer']);
    });

    testWidgets('a removed section is not drawn and has no header link', (
      tester,
    ) async {
      await pumpPage(
        tester,
        config: offline.without({
          PortfolioSectionId.experience,
          PortfolioSectionId.honors,
        }),
      );
      expect(renderedSections(tester), isNot(contains('experience')));
      expect(renderedSections(tester), isNot(contains('honors')));
      expect(inHeader('Experience'), findsNothing);
      expect(inHeader('Work'), findsOneWidget);
    });

    testWidgets('a custom section has its title, content and header link', (
      tester,
    ) async {
      await pumpPage(
        tester,
        config: offline.insertAfter(PortfolioSectionId.projects, faq),
      );
      final order = renderedSections(tester);
      expect(order.indexOf('faq'), order.indexOf('projects') + 1);
      expect(find.text('Asked often', skipOffstage: false), findsWidgets);
      expect(
        find.text('QUESTIONS', skipOffstage: false).evaluate().isNotEmpty ||
            find.text('Questions', skipOffstage: false).evaluate().isNotEmpty,
        isTrue,
      );
      expect(find.text('Custom body', skipOffstage: false), findsOneWidget);
      expect(inHeader('Asked often'), findsOneWidget);
      await tester.tap(inHeader('Asked often'));
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.byKey(PortfolioPage.sectionKey('faq'))).dy,
        lessThan(200),
      );
    });

    testWidgets('a title override renames the section and its link', (
      tester,
    ) async {
      await pumpPage(
        tester,
        config: offline.replace(
          PortfolioSectionId.experience,
          const PortfolioSection.builtIn(
            PortfolioSectionId.experience,
            titleOverride: 'Career',
          ),
        ),
      );
      expect(inHeader('Career'), findsOneWidget);
      expect(inHeader('Experience'), findsNothing);
      expect(find.text('Career', skipOffstage: false), findsNWidgets(2));
    });

    testWidgets('listing support does not beat the support mode', (
      tester,
    ) async {
      await pumpPage(
        tester,
        config: offline.copyWith(
          support: PortfolioSupport.hidden,
          sections: const [
            PortfolioSection.builtIn(PortfolioSectionId.support),
            PortfolioSection.builtIn(PortfolioSectionId.contact),
          ],
        ),
      );
      expect(renderedSections(tester), ['contact', 'footer']);
    });
  });
}
