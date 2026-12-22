import 'package:flutter/material.dart';

import '../api.dart';
import 'hub.dart';
import 'headline_game.dart';
import 'core_games.dart';
import 'extras.dart';
import 'additional_games.dart';

List<MolaEntry> molaCatalog(NewsApi api) => [
  MolaEntry(
    id: 'manset',
    title: 'Manşet Yapbozu',
    description: 'Gerçek teknoloji haberinin kelimelerini sırala, sonra haberi kaynağından oku.',
    icon: Icons.newspaper,
    builder: (_) => HeadlineGame(api: api),
  ),
  MolaEntry(
    id: 'kelime',
    title: 'Günün Kelimesi',
    description: 'Günlük Türkçe kelimeyi bul veya alıştırma yap. Türkçe klavye ve harf ipuçlarıyla.',
    icon: Icons.abc,
    builder: (_) => const WordGame(),
  ),
  MolaEntry(
    id: 'kod-kilidi',
    title: 'Kod Kilidi',
    description: 'Gizli sayı dizisini mantıkla çöz. Bu yalnızca bir bulmaca; gerçek sistemlere bağlanmaz.',
    icon: Icons.lock_outline,
    builder: (_) => const CodeLockGame(),
  ),
  MolaEntry(
    id: 'refleks',
    title: 'Refleks Rotası',
    description: 'Hedef yıldızı yakala, dikkat dağıtıcıları geç. Fare veya klavyeyle kısa bir tur.',
    icon: Icons.bolt,
    builder: (_) => const ReflexGame(),
  ),
  MolaEntry(
    id: 'hafiza',
    title: 'Hafıza Eşleştirme',
    description: 'Kapalı simgeleri eşleştir. Hamlelerini azalt, yeni bir karışımla tekrar dene.',
    icon: Icons.grid_view,
    builder: (_) => const MemoryGame(),
  ),
  MolaEntry(
    id: 'karar',
    title: 'Karar Araçları',
    description: 'Rastgele seçim, yazı/tura veya kendi ölçütlerinle puanlı karşılaştırma.',
    icon: Icons.alt_route,
    builder: (_) => const DecisionTools(),
  ),
  MolaEntry(
    id: 'xox',
    title: 'XOX',
    description: 'Aynı cihazda iki kişi: üç işareti aynı çizgide birleştir.',
    icon: Icons.close,
    builder: (_) => const AdditionalGame(kind: AdditionalGameKind.xox),
  ),
  MolaEntry(
    id: 'sos',
    title: 'SOS',
    description: 'İki kişilik harf taktiği: her yeni SOS puan kazandırır ve sıranı korur.',
    icon: Icons.text_fields,
    builder: (_) => const AdditionalGame(kind: AdditionalGameKind.sos),
  ),
  MolaEntry(
    id: '2048',
    title: '2048',
    description:
        'Sayı taşlarını dört yöne kaydır, eşitleri birleştir ve 2048’e ulaş.',
    icon: Icons.numbers,
    builder: (_) => const AdditionalGame(kind: AdditionalGameKind.tiles),
  ),
  MolaEntry(
    id: 'onbes-tas',
    title: '15 Taş Yapbozu',
    description: 'Çözülebilir karışımdaki 15 taşı boşluğu kullanarak sırala.',
    icon: Icons.grid_4x4,
    builder: (_) => const AdditionalGame(kind: AdditionalGameKind.slide),
  ),
  MolaEntry(
    id: 'mayin-tarlasi',
    title: 'Mayın Tarlası',
    description: 'İlk açış güvenli: komşu sayılarını izle, 5×5 alandaki dört mayından kaçın.',
    icon: Icons.flag_outlined,
    builder: (_) => const AdditionalGame(kind: AdditionalGameKind.mines),
  ),
  MolaEntry(
    id: 'adam-asmaca',
    title: 'Adam Asmaca',
    description: 'Doğadan Türkçe kelimeleri altı yanlış harften önce bul; Türkçe klavye hazır.',
    icon: Icons.spellcheck,
    builder: (_) => const AdditionalGame(kind: AdditionalGameKind.hangman),
  ),
  MolaEntry(
    id: 'sayi-tahmini',
    title: 'Sayı Tahmini',
    description: '1–100 arasındaki sayıyı daha büyük / daha küçük ipuçlarıyla yedi denemede bul.',
    icon: Icons.exposure,
    builder: (_) => const AdditionalGame(kind: AdditionalGameKind.number),
  ),
  MolaEntry(
    id: 'sira-hafizasi',
    title: 'Sıra Hafızası',
    description: 'Işıklanan numaraları sırayla tekrarla; her tur uzayan dizide sekiz adıma ulaş.',
    icon: Icons.touch_app_outlined,
    builder: (_) => const AdditionalGame(kind: AdditionalGameKind.simon),
  ),
];
