import 'dart:convert';

import 'package:flutter/services.dart';

// Deliberately fictional fixture records. Never part of the production bundle.
class CultureFixtureBundle extends CachingAssetBundle {
  CultureFixtureBundle({this.broken = false});
  final bool broken;
  @override
  Future<ByteData> load(String key) async {
    if (key.startsWith('assets/culture/portraits/')) {
      return rootBundle.load('assets/brand/mergen-logo-light.png');
    }
    Object? payload;
    if (key == 'assets/culture/figures.json') {
      payload = {
        'version': 1,
        'cycleNote': 'Deneme döngüsü',
        'figures': [
          for (final n in [1, 2])
            {
              'id': 'test-figure-$n',
              'name': 'Deneme Yazarı $n',
              'description': 'Yalnızca test kişisi',
              'quote': 'Kaynaklı deneme sözü $n.',
              'quoteContext': 'Deneme kitabı',
              'quoteSourceUrl': 'https://example.org/book-$n',
              'imageAsset': 'assets/culture/portraits/test-$n.jpg',
              'imageDescription': 'Yalnızca test portresi',
              'imageCredit': {
                'author': 'Test',
                'sourceUrl': 'https://example.org/file-$n',
                'license': 'Test lisansı',
                'licenseUrl': 'https://example.org/license',
                'downloadUrl': 'https://example.org/test.jpg',
                'sha256': List.filled(64, '0').join(),
                'modifications': 'Test',
              },
            },
        ],
      };
    }
    if (key == 'assets/culture/mythology.json') {
      payload = {
        'version': 1,
        'cycleNote': 'Deneme döngüsü',
        'characters': [
          for (final n in [1, 2])
            {
              'id': 'test-myth-$n',
              'name': 'Deneme Karakteri $n',
              'tradition': 'Yalnızca test anlatısı',
              'summary':
                  'Bu yalnızca testte kullanılan bir anlatı açıklamasıdır.',
              'sources': [
                {
                  'title': 'Deneme araştırması',
                  'author': 'Test',
                  'url': 'https://example.org/myth-$n',
                  'locator': 'Test bölümü',
                },
              ],
            },
        ],
      };
    }
    if (payload == null) return rootBundle.load(key);
    final bytes = Uint8List.fromList(
      utf8.encode(broken ? '{}' : jsonEncode(payload)),
    );
    return ByteData.sublistView(bytes);
  }
}
