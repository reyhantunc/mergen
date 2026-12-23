import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:mergen_frontend/api.dart';
import 'package:mergen_frontend/main.dart';
import 'package:mergen_frontend/discover/artwork.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_test.dart' show pageBody;
import 'widget_test.dart' show jsonResponse, categoriesBody;
import 'sports/super_lig_api_test.dart' show sample, response;

NewsApi news() => NewsApi(
  client: MockClient((r) async {
    if (r.url.path.endsWith('categories')) return jsonResponse(categoriesBody);
    if (r.url.path.contains('super-lig')) return response(sample());
    return jsonResponse(pageBody());
  }),
);

void main() {
  testWidgets(
    'theme survives reload without changing layout or game preferences',
    (t) async {
      SharedPreferences.setMockInitialValues({
        'mergen.mixed-home.v1': false,
        'mergen.mola.hidden.v1': ['word'],
      });
      await t.pumpWidget(MergenApp(api: news()));
      await t.pumpAndSettle();
      expect(find.byType(NewsHome), findsOneWidget);
      await t.tap(find.text('Açık tema'));
      await t.pumpAndSettle();
      final store = await SharedPreferences.getInstance();
      expect(store.getBool('mergen.theme.light.v1'), true);
      expect(store.getBool('mergen.mixed-home.v1'), false);
      expect(store.getStringList('mergen.mola.hidden.v1'), ['word']);
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(MergenApp(api: news()));
      await t.pumpAndSettle();
      expect(
        Theme.of(t.element(find.byType(NewsHome))).brightness,
        Brightness.light,
      );
      expect(find.text('Koyu tema'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'failed theme storage retains session switch and mounted safety',
    (t) async {
      await t.pumpWidget(
        MergenApp(
          api: news(),
          loadThemePreferences: () async => throw StateError('blocked'),
        ),
      );
      await t.pumpAndSettle();
      await t.tap(find.text('Açık tema'));
      await t.pumpAndSettle();
      expect(
        Theme.of(t.element(find.byType(NewsHome))).brightness,
        Brightness.light,
      );
      expect(find.textContaining('Tema yalnızca bu oturumda'), findsOneWidget);
      await t.tap(find.text('Koyu tema'));
      await t.pumpAndSettle();
      expect(
        Theme.of(t.element(find.byType(NewsHome))).brightness,
        Brightness.dark,
      );
      await t.pumpWidget(const SizedBox());
      expect(t.takeException(), isNull);
    },
  );
  testWidgets('late preference read cannot overwrite rapid session choices', (
    t,
  ) async {
    SharedPreferences.setMockInitialValues({'mergen.theme.light.v1': true});
    final pending = Completer<SharedPreferences>();
    await t.pumpWidget(
      MergenApp(api: news(), loadThemePreferences: () => pending.future),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('Açık tema'));
    await t.pumpAndSettle();
    await t.tap(find.text('Koyu tema'));
    await t.pumpAndSettle();
    pending.complete(await SharedPreferences.getInstance());
    await t.pumpAndSettle();
    expect(
      Theme.of(t.element(find.byType(NewsHome))).brightness,
      Brightness.dark,
    );
    expect(
      (await SharedPreferences.getInstance()).getBool('mergen.theme.light.v1'),
      false,
    );
    await t.pumpWidget(const SizedBox());
    expect(t.takeException(), isNull);
  });
  testWidgets('major routes render at 320px double text in both themes', (
    t,
  ) async {
    t.view.physicalSize = const Size(320, 1000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final dispatcher = t.platformDispatcher;
    dispatcher.textScaleFactorTestValue = 2;
    addTearDown(dispatcher.clearTextScaleFactorTestValue);
    for (final light in [false, true]) {
      SharedPreferences.setMockInitialValues({'mergen.theme.light.v1': light});
      for (final route in [
        '/',
        '/klasik',
        '/spor-haberleri',
        '/super-lig',
        '/ataturk',
        '/astroloji',
        '/mola',
      ]) {
        await t.pumpWidget(
          MergenApp(
            key: ValueKey('$light$route'),
            api: news(),
            initialRoute: route,
          ),
        );
        await t.pumpAndSettle();
        final theme = Theme.of(t.element(find.byType(Scaffold).last));
        expect(
          theme.brightness,
          light ? Brightness.light : Brightness.dark,
          reason: route,
        );
        expect(t.takeException(), isNull, reason: '$light$route');
        await t.pumpWidget(const SizedBox());
        await t.pumpAndSettle();
      }
    }
  });
  testWidgets(
    'light named destinations inherit white surfaces and readable text',
    (t) async {
      SharedPreferences.setMockInitialValues({'mergen.theme.light.v1': true});
      for (final route in [
        '/astroloji',
        '/mola',
        '/ataturk',
        '/super-lig',
        '/haberler',
        '/spor-haberleri',
      ]) {
        await t.pumpWidget(
          MergenApp(key: ValueKey(route), api: news(), initialRoute: route),
        );
        await t.pumpAndSettle();
        final scaffold = find.byType(Scaffold).last;
        final theme = Theme.of(t.element(scaffold));
        expect(theme.brightness, Brightness.light, reason: route);
        expect(
          theme.scaffoldBackgroundColor.computeLuminance(),
          greaterThan(.9),
          reason: route,
        );
        for (final element in find.byType(Text).evaluate()) {
          // Source-photo badges deliberately retain their dark scrim.
          var photoBadge = false;
          element.visitAncestorElements((ancestor) {
            if (ancestor.widget is LocalPhoto) photoBadge = true;
            return !photoBadge;
          });
          if (photoBadge) continue;
          final text = element.widget as Text;
          final color = text.style?.color;
          if (color != null && color.a > .8) {
            expect(
              color.computeLuminance(),
              lessThan(.6),
              reason: '$route: ${text.data}',
            );
          }
        }
        expect(t.takeException(), isNull, reason: route);
        await t.pumpWidget(const SizedBox());
        await t.pumpAndSettle();
      }
    },
  );
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets(
    'real root defaults dark and visible theme switch makes white panels',
    (t) async {
      t.view.physicalSize = const Size(1440, 1000);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      await t.pumpWidget(MergenApp(api: news()));
      await t.pumpAndSettle();
      expect(
        Theme.of(t.element(find.byType(NewsHome))).brightness,
        Brightness.dark,
      );
      expect(find.text('Açık tema'), findsOneWidget);
      await t.tap(find.text('Açık tema'));
      await t.pumpAndSettle();
      final theme = Theme.of(t.element(find.byType(NewsHome)));
      expect(theme.brightness, Brightness.light);
      expect(theme.scaffoldBackgroundColor.computeLuminance(), greaterThan(.9));
      expect(theme.colorScheme.onSurface.computeLuminance(), lessThan(.15));
      final panel = t.widget<Container>(
        find
            .descendant(
              of: find.byType(ArticleCard),
              matching: find.byType(Container),
            )
            .first,
      );
      expect((panel.decoration! as BoxDecoration).color, Colors.white);
      expect(find.text('Koyu tema'), findsOneWidget);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
    },
  );
}
