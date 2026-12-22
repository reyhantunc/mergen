import 'quiz_data.dart';
import 'quiz_expansion.dart';
export 'quiz_models.dart';

/// Single public catalog: stable IDs, covers, metadata and playable content.
final quizCatalog = <QuizDefinition>[
  QuizDefinition(
    "mola-karakterin",
    "Mola karakterin",
    "Küçük bir ara, kocaman bir hayal. Molanın sahnesini sen kur.",
    "quizzes",
    originalQuizContents[0],
  ),
  QuizDefinition(
    "hayali-hafta-sonun",
    "Hayali hafta sonun",
    "Takvim boş, hayal gücü dolu. İki günlük kaçamağını tasarla.",
    "weekend",
    originalQuizContents[1],
  ),
  QuizDefinition(
    "ekip-super-gucun",
    "Bir ekipteki süper gücün",
    "Birlikte bir şey üretirken hikâyeye hangi rengi katarsın?",
    "team",
    originalQuizContents[2],
  ),
  QuizDefinition(
    "hayali-kafe",
    "Hayali kafe köşen",
    "Menüyü, müziği, masayı sen seç. Hayalindeki küçük kafe açılsın.",
    "quizzes",
    originalQuizContents[3],
  ),
  QuizDefinition(
    "dijital-avatar",
    "Dijital dünyadaki avatarın",
    "Bir piksel evreninde hangi hikâyenin kahramanı olurdun?",
    "games",
    originalQuizContents[4],
  ),
  QuizDefinition(
    "festival-stilin",
    "Festivaldeki stilin",
    "Sahneler, ışıklar ve çimenler: kendi festival gününü kurgula.",
    "magazin",
    originalQuizContents[5],
  ),
  ...additionalQuizCatalog,
];

/// Turkish-aware case folding keeps I/İ searches predictable.
String quizSearchKey(String text) =>
    text.replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase();
