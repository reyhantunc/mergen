import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mergen_frontend/api.dart';
import 'package:mergen_frontend/discover/artwork.dart';
import 'package:mergen_frontend/main.dart';

import 'api_test.dart' show fictionalArticle;

void main() {
  testWidgets(
    'same-category articles use distinct original source image URLs',
    (tester) async {
      const urls = [
        'https://images.ntv.com.tr/news/one.jpg',
        'https://images.ntv.com.tr/news/two.jpg',
      ];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  for (var i = 0; i < urls.length; i++)
                    ArticleCard(
                      article: Article.fromJson({
                        ...fictionalArticle,
                        'id': '$i',
                        'imageUrl': urls[i],
                      }),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
      final images = tester.widgetList<Image>(find.byType(Image)).toList();
      expect(images.length, 2);
      expect(images.map((image) => (image.image as NetworkImage).url), urls);
      expect(images.map((image) => image.key).toSet().length, 2);
      expect(
        images.every(
          (image) => image.semanticLabel!.contains(
            fictionalArticle['title'] as String,
          ),
        ),
        isTrue,
      );
      expect(
        images.every(
          (image) =>
              (image.image as NetworkImage).webHtmlElementStrategy ==
              WebHtmlElementStrategy.prefer,
        ),
        isTrue,
      );
      expect(find.byType(CategoryArtwork), findsNothing);
      expect(
        find.text('Görsel: Kurgusal Kaynak · Kaynak akışından'),
        findsNWidgets(2),
      );
      for (final image in images) {
        final error = image.errorBuilder!(
          tester.element(find.byType(Image).first),
          Exception('broken'),
          StackTrace.empty,
        );
        expect(error, isA<SizedBox>());
        expect((error as SizedBox).height, 0);
      }
      await tester.pumpAndSettle();
      expect(find.text('Temsili fotoğraf'), findsNothing);
      expect(find.byType(ErrorWidget), findsNothing);
      expect(
        find.text('Görsel: Kurgusal Kaynak · Kaynak akışından'),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'missing and malformed source images allocate no image or artwork space',
    (tester) async {
      Future<double> measure(Object? imageUrl) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ArticleCard(
                article: Article.fromJson({
                  ...fictionalArticle,
                  'imageUrl': imageUrl,
                }),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(Image), findsNothing);
        expect(find.byType(CategoryArtwork), findsNothing);
        expect(find.text('Temsili fotoğraf'), findsNothing);
        expect(find.text('Kaynağa git'), findsOneWidget);
        expect(tester.takeException(), isNull);
        return tester.getSize(find.byType(ArticleCard)).height;
      }

      final missingHeight = await measure(null);
      expect(await measure('https://localhost/private.jpg'), missingHeight);
      expect(
        await measure('https://images.ntv.com.tr.evil.test/a.jpg'),
        missingHeight,
      );
    },
  );
}
