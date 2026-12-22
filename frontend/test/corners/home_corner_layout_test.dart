import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mergen_frontend/corners/home_corner_layout.dart';

Widget host(double width) => MaterialApp(
  home: Scaffold(
    body: SingleChildScrollView(
      child: SizedBox(
        width: width,
        child: const HomeCornerLayout(
          content: SizedBox(
            key: ValueKey('news-body'),
            height: 300,
            child: Text('Haber içeriği'),
          ),
          corners: SizedBox(
            key: ValueKey('home-corners'),
            height: 180,
            child: Text('Köşe içeriği'),
          ),
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets(
    'wide homepage keeps corners alongside news, not above the feed',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(host(1100));
      await tester.pumpAndSettle();
      final news = tester.getRect(find.byKey(const ValueKey('news-body')));
      final corners = tester.getRect(
        find.byKey(const ValueKey('home-corners')),
      );
      expect(corners.left, greaterThan(news.right));
      expect(corners.top, news.top);
      expect(corners.width, 280);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    '320px layout offers collapsible corners without overflow or losing news',
    (tester) async {
      tester.view.physicalSize = const Size(320, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(host(320));
      await tester.pumpAndSettle();
      expect(find.text('Haber içeriği'), findsOneWidget);
      expect(find.text('Sayfa köşeleri'), findsOneWidget);
      expect(find.text('Köşe içeriği'), findsNothing);
      await tester.tap(find.text('Sayfa köşeleri'));
      await tester.pumpAndSettle();
      expect(find.text('Köşe içeriği'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
