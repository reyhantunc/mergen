import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'astrology_content.dart';

const _palettes = <(String, int, String, int, String)>[
  ('Mercan', 0xffd65a4a, 'Altın', 0xffd3a34b, 'Kırmızı jasper'),
  ('Orman yeşili', 0xff356b50, 'Pudra', 0xffd4a6ad, 'Yeşil aventurin'),
  ('Sarı', 0xffe2bf51, 'Gök mavisi', 0xff75b6cc, 'Sitrin'),
  ('Sedef', 0xffded9d0, 'Deniz mavisi', 0xff609cae, 'Pembe kuvars'),
  ('Altın', 0xffd3a34b, 'Kehribar tonu', 0xffa66827, 'Karnelyan'),
  ('Zeytin', 0xff78854f, 'Kum', 0xffc4b38f, 'Yosun akik'),
  ('Gül kurusu', 0xffc28c9c, 'Açık mavi', 0xff91b7cf, 'Pembe kuvars'),
  ('Bordo', 0xff81384d, 'Gece mavisi', 0xff34445f, 'Lal'),
  ('İndigo', 0xff565394, 'Turkuaz', 0xff48a9a2, 'Turkuaz'),
  ('Arduvaz', 0xff5c6771, 'Toprak', 0xff8d705b, 'Oniks'),
  ('Elektrik mavisi', 0xff477fbd, 'Gümüş', 0xffb6bfc7, 'Akvamarin'),
  ('Lavanta', 0xffa18ac1, 'Deniz köpüğü', 0xff8bbdb3, 'Akvamarin'),
];

class SignProfile extends StatelessWidget {
  const SignProfile({super.key, required this.index, required this.sourceLink});
  final int index;
  final Widget sourceLink;

  @override
  Widget build(BuildContext context) {
    final sign = signEditorials[index];
    final palette = _palettes[index];
    final colors = MergenColors.of(context);
    Widget swatch(String label, int value) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: Color(value),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: colors.border),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(label)),
        ],
      ),
    );
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'BURÇ REHBERİ',
              style: TextStyle(
                color: colors.accent,
                fontSize: 11,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            Semantics(
              header: true,
              child: Text(
                sign.name,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${sign.element} • ${sign.modality}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 18),
            const Text(
              'Renkler',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            swatch(palette.$1, palette.$2),
            swatch(palette.$3, palette.$4),
            const SizedBox(height: 8),
            const Text(
              'Sembolik taşlar',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              'Dekoratif taş: ${sign.stone}. ${sign.stoneNote}',
              style: const TextStyle(height: 1.6),
            ),
            const SizedBox(height: 8),
            Text(
              'Diğer eşleştirme: ${palette.$5}',
              style: const TextStyle(height: 1.6),
            ),
            const SizedBox(height: 12),
            Text(
              'Taşlar ve renkler bu sayfanın sembolik/dekoratif seçimleridir; sağlık, enerji veya şans etkisi vaat etmez.',
              style: TextStyle(color: colors.muted, fontSize: 12, height: 1.6),
            ),
            const SizedBox(height: 12),
            Text(
              'Element ve nitelik geleneksel Batı astrolojisi sınıflamasıdır; bilimsel kişilik ölçümü değildir.',
              style: TextStyle(color: colors.muted, fontSize: 12, height: 1.6),
            ),
            sourceLink,
          ],
        ),
      ),
    );
  }
}
