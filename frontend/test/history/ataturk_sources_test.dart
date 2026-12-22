import 'package:flutter_test/flutter_test.dart';
import 'package:mergen_frontend/history/ataturk.dart';
import 'package:mergen_frontend/history/ataturk_quotes.dart';

void main() {
  test(
    'source allowlist covers every real quote and preserved history link',
    () {
      for (final url in [
        ...ataturkQuotes.map((q) => q.sourceUrl),
        'https://ata.msb.gov.tr/Sayfa/SayfaGoster/ataturk-kronolojisi',
        'https://www.ktb.gov.tr/EN-103908/biography-of-ataturk.html',
        'https://commons.wikimedia.org/wiki/File:Portrait_photograph_of_Mustafa_Kemal_in_military_uniform_1930.jpg',
      ]) {
        expect(isAllowedAtaturkSource(url), isTrue, reason: url);
      }
    },
  );
  test('source allowlist rejects unsafe schemes, deceptive authorities and malformed URLs', () {
    for (final url in [
      'http://atam.gov.tr/kultur-ve-bilim/',
      'javascript:alert(1)',
      'data:text/html,unsafe',
      '//atam.gov.tr/kultur-ve-bilim/',
      '/kultur-ve-bilim/',
      'https://atam.gov.tr.evil.example/',
      'https://evil.example/atam.gov.tr',
      'https://atam.gov.tr@evil.example/',
      'https://user:password@atam.gov.tr/',
      'https://atam.gov.tr:444/',
      'https://[broken',
      'https://atam.gov.tr/\nunsafe',
      ' https://atam.gov.tr/',
      r'https://atam.gov.tr\evil.example/',
    ]) {
      expect(isAllowedAtaturkSource(url), isFalse, reason: url);
    }
  });
}
