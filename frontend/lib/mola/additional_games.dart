import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'additional_games_logic.dart';

enum AdditionalGameKind {
  xox,
  sos,
  tiles,
  slide,
  mines,
  hangman,
  number,
  simon,
}

extension AdditionalGameInfo on AdditionalGameKind {
  String get title => switch (this) {
    AdditionalGameKind.xox => 'XOX',
    AdditionalGameKind.sos => 'SOS',
    AdditionalGameKind.tiles => '2048',
    AdditionalGameKind.slide => '15 Taş Yapbozu',
    AdditionalGameKind.mines => 'Mayın Tarlası',
    AdditionalGameKind.hangman => 'Adam Asmaca',
    AdditionalGameKind.number => 'Sayı Tahmini',
    AdditionalGameKind.simon => 'Sıra Hafızası',
  };
  String get instructions => switch (this) {
    AdditionalGameKind.xox => 'Aynı cihazda iki kişi. Sırayla boş kare seçin. Yatay, dikey veya çapraz üç aynı işaret kazanır.',
    AdditionalGameKind.sos => 'Aynı cihazda iki kişi. S veya O seçip boş kareye koyun. Her yeni yatay, dikey veya çapraz SOS bir puan; puan alan tekrar oynar. Tahta dolunca en yüksek puan kazanır.',
    AdditionalGameKind.tiles => 'Yön düğmeleriyle eşit taşları birleştir, 2048’e ulaş. Bir taş hamlede yalnızca bir kez birleşir. Yön düğmesine tıkladıktan sonra ok tuşları da çalışır.',
    AdditionalGameKind.slide => 'Boşluğun yanındaki taşı seç. 1’den 15’e soldan sağa sırala, boşluğu sağ alta getir. Her yeni karışım çözülebilir.',
    AdditionalGameKind.mines => '5×5 alanda 4 mayın var. İlk açış güvenli. Sayılar komşu mayınları gösterir. Bayrak moduyla işaret koy; kazanmak için mayınsız 21 kareyi aç.',
    AdditionalGameKind.hangman => 'Doğayla ilgili Türkçe kelimeyi harf harf bul. Altı yanlış harfte tur biter. Ekran klavyesi veya fiziksel klavye ve Enter kullan.',
    AdditionalGameKind.number => '1–100 arasındaki gizli tam sayıyı 7 farklı tahminde bul. Daha büyük / daha küçük ipuçlarını izle. Enter veya Tahmin et ile gönder.',
    AdditionalGameKind.simon => 'Başlat’a bas, ışıklı numaraların sırasını izle. Sıra sende yazınca aynı düğmelere aynı sırayla bas. Her tur bir adım eklenir; 8 adımı tamamla. Yanlış seçim turu bitirir. Ses yok.',
  };
}

/// All rules live in pure model classes; this view owns only input and animation.
class AdditionalGame extends StatefulWidget {
  final AdditionalGameKind kind;
  final int? seed;
  @visibleForTesting
  final Object? initialState;
  const AdditionalGame({
    super.key,
    required this.kind,
    this.seed,
    this.initialState,
  });
  @override
  State<AdditionalGame> createState() => _AdditionalGameState();
}

class _AdditionalGameState extends State<AdditionalGame> {
  late final Object game;
  final input = TextEditingController();
  final inputFocus = FocusNode();
  final boardFocus = FocusNode();
  Timer? sequenceTimer;
  int? lit;
  int sequenceStep = 0;
  String letter = 'S';
  bool flagMode = false;
  String inputFeedback = '';
  XoxState get xox => game as XoxState;
  SosState get sos => game as SosState;
  TilesState get tiles => game as TilesState;
  SlideState get slide => game as SlideState;
  MinesState get mines => game as MinesState;
  HangmanState get hangman => game as HangmanState;
  NumberState get number => game as NumberState;
  SimonState get simon => game as SimonState;

  @override
  void initState() {
    super.initState();
    final random = widget.seed == null ? Random() : Random(widget.seed);
    game =
        widget.initialState ??
        switch (widget.kind) {
          AdditionalGameKind.xox => XoxState(),
          AdditionalGameKind.sos => SosState(),
          AdditionalGameKind.tiles => TilesState(random: random),
          AdditionalGameKind.slide => SlideState(random: random),
          AdditionalGameKind.mines => MinesState(random: random),
          AdditionalGameKind.hangman => HangmanState(random: random),
          AdditionalGameKind.number => NumberState(random: random),
          AdditionalGameKind.simon => SimonState(random: random),
        };
  }

  @override
  void dispose() {
    sequenceTimer?.cancel();
    input.dispose();
    inputFocus.dispose();
    boardFocus.dispose();
    super.dispose();
  }

  void update(VoidCallback action) => setState(action);
  void restoreInput() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? true)) return;
      final enabled = widget.kind == AdditionalGameKind.number
          ? !number.won && !number.lost
          : !hangman.won && !hangman.lost;
      if (enabled) {
        input.selection = TextSelection.collapsed(offset: input.text.length);
        inputFocus.requestFocus();
      }
    });
  }

  void restart() {
    sequenceTimer?.cancel();
    update(() {
      switch (game) {
        case XoxState g:
          g.reset();
        case SosState g:
          g.reset();
        case TilesState g:
          g.reset();
        case SlideState g:
          g.reset();
        case MinesState g:
          g.reset();
        case HangmanState g:
          g.reset();
        case NumberState g:
          g.reset();
        case SimonState g:
          g.reset();
      }
      lit = null;
      sequenceStep = 0;
      letter = 'S';
      flagMode = false;
      input.clear();
      inputFeedback = '';
    });
    if (widget.kind == AdditionalGameKind.number ||
        widget.kind == AdditionalGameKind.hangman) {
      restoreInput();
    }
  }

  void submit([String? value]) {
    update(() {
      if (widget.kind == AdditionalGameKind.number) {
        number.guess(value ?? input.text);
      } else {
        inputFeedback = hangman.guess(value ?? input.text)
            ? ''
            : 'Tek, denenmemiş bir Türkçe harf seç.';
      }
      input.clear();
    });
    restoreInput();
  }

  void moveTiles(String direction) {
    update(() {
      tiles.move(direction);
    });
    boardFocus.requestFocus();
  }

  void showSequence() {
    sequenceTimer?.cancel();
    sequenceStep = 0;
    lit = null;
    // Each tick is a lit or blank interval, so repeated numbers stay distinct.
    sequenceTimer = Timer.periodic(const Duration(milliseconds: 450), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        if (sequenceStep >= simon.sequence.length * 2) {
          lit = null;
          simon.finishShowing();
          timer.cancel();
        } else {
          lit = sequenceStep.isEven ? simon.sequence[sequenceStep ~/ 2] : null;
          sequenceStep++;
        }
      });
    });
  }

  void pressPad(int i) {
    update(() {
      simon.press(i);
    });
    if (simon.showing) showSequence();
  }

  Widget status(String text) => Semantics(
    liveRegion: true,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(
        text,
        key: const ValueKey('game-status'),
        style: Theme.of(context).textTheme.titleMedium,
      ),
    ),
  );
  Widget action(String key, String text, VoidCallback? onPressed) =>
      OutlinedButton(
        key: ValueKey(key),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(44, 48),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        ),
        onPressed: onPressed,
        child: Text(text, textAlign: TextAlign.center),
      );
  Widget board(
    int columns,
    int count,
    String Function(int) text,
    void Function(int)? play, {
    bool Function(int)? enabled,
    bool Function(int)? highlighted,
  }) {
    final colors = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = min(constraints.maxWidth, columns == 5 ? 360.0 : 400.0);
        final size = (width - (columns - 1) * 4) / columns;
        return Align(
          alignment: Alignment.centerLeft,
          child: SizedBox(
            width: width,
            child: Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                for (var i = 0; i < count; i++)
                  SizedBox(
                    width: size,
                    height: max(48, size),
                    child: Semantics(
                      label:
                          'Satır ${i ~/ columns + 1}, sütun ${i % columns + 1}: ${text(i).isEmpty ? 'boş' : text(i)}',
                      button: play != null,
                      excludeSemantics: true,
                      enabled: play != null && (enabled?.call(i) ?? true),
                      onTap: play != null && (enabled?.call(i) ?? true)
                          ? () => play(i)
                          : null,
                      child: OutlinedButton(
                        key: ValueKey('cell-$i'),
                        style: ButtonStyle(
                          padding: const WidgetStatePropertyAll(
                            EdgeInsets.all(4),
                          ),
                          minimumSize: const WidgetStatePropertyAll(
                            Size(44, 44),
                          ),
                          backgroundColor: WidgetStatePropertyAll(
                            highlighted?.call(i) == true
                                ? colors.primaryContainer
                                : colors.surfaceContainerLow,
                          ),
                          foregroundColor: WidgetStatePropertyAll(
                            highlighted?.call(i) == true
                                ? colors.onPrimaryContainer
                                : colors.onSurface,
                          ),
                          side: WidgetStatePropertyAll(
                            BorderSide(color: colors.outline),
                          ),
                        ),
                        onPressed: play != null && (enabled?.call(i) ?? true)
                            ? () => play(i)
                            : null,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            text(i),
                            maxLines: 1,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget inputField({required bool enabled, required bool numeric}) =>
      TextField(
        key: const ValueKey('guess-input'),
        controller: input,
        focusNode: inputFocus,
        autofocus: true,
        enabled: enabled,
        selectAllOnFocus: false,
        keyboardType: numeric ? TextInputType.number : TextInputType.text,
        textInputAction: TextInputAction.done,
        onEditingComplete: input.clearComposing,
        onSubmitted: (_) => submit(),
        decoration: InputDecoration(
          border: const OutlineInputBorder(),
          labelText: numeric ? 'Tahminin (1–100)' : 'Bir Türkçe harf',
        ),
      );
  List<Widget> content() {
    switch (widget.kind) {
      case AdditionalGameKind.xox:
        return [
          status(xox.result.isEmpty ? 'Sıra: ${xox.player}' : xox.result),
          board(
            3,
            9,
            (i) => xox.board[i],
            (i) => update(() => xox.play(i)),
            enabled: (i) => xox.result.isEmpty && xox.board[i].isEmpty,
          ),
        ];
      case AdditionalGameKind.sos:
        return [
          status(
            sos.result.isEmpty ? 'Sıra: ${sos.player + 1}. oyuncu' : sos.result,
          ),
          Text('Puan: 1. oyuncu ${sos.scores[0]} • 2. oyuncu ${sos.scores[1]}'),
          Wrap(
            spacing: 8,
            children: [
              for (final l in ['S', 'O'])
                action(
                  'letter-$l',
                  '${letter == l ? 'Seçili: ' : ''}$l',
                  () => update(() => letter = l),
                ),
            ],
          ),
          const SizedBox(height: 12),
          board(
            3,
            9,
            (i) => sos.board[i],
            (i) => update(() => sos.play(i, letter)),
            enabled: (i) => sos.result.isEmpty && sos.board[i].isEmpty,
          ),
        ];
      case AdditionalGameKind.tiles:
        return [
          status(
            tiles.won
                ? '2048! Kazandın.'
                : tiles.lost
                ? 'Hamle kalmadı.'
                : 'Puan: ${tiles.score}',
          ),
          Focus(
            focusNode: boardFocus,
            onKeyEvent: (_, event) {
              if (event is! KeyDownEvent) return KeyEventResult.ignored;
              final direction = {
                LogicalKeyboardKey.arrowLeft: 'left',
                LogicalKeyboardKey.arrowRight: 'right',
                LogicalKeyboardKey.arrowUp: 'up',
                LogicalKeyboardKey.arrowDown: 'down',
              }[event.logicalKey];
              if (direction == null) return KeyEventResult.ignored;
              moveTiles(direction);
              return KeyEventResult.handled;
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                board(
                  4,
                  16,
                  (i) => tiles.tiles[i] == 0 ? '' : '${tiles.tiles[i]}',
                  null,
                  highlighted: (i) => tiles.tiles[i] >= 4,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final entry in {
                      'up': '↑ Yukarı',
                      'left': '← Sol',
                      'down': '↓ Aşağı',
                      'right': '→ Sağ',
                    }.entries)
                      action(
                        'move-${entry.key}',
                        entry.value,
                        tiles.won || tiles.lost
                            ? null
                            : () => moveTiles(entry.key),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ];
      case AdditionalGameKind.slide:
        return [
          status(slide.won ? 'Sıraladın!' : 'Hamle: ${slide.moves}'),
          board(
            4,
            16,
            (i) => slide.tiles[i] == 0 ? '' : '${slide.tiles[i]}',
            (i) => update(() => slide.slide(i)),
            enabled: (i) => !slide.won && slide.adjacent.contains(i),
          ),
        ];
      case AdditionalGameKind.mines:
        return [
          status(
            mines.won
                ? 'Tüm güvenli kareleri buldun!'
                : mines.lost
                ? 'Mayına bastın.'
                : 'Açılan: ${mines.opened.length}/21 • Bayrak: ${mines.flags.length}',
          ),
          action(
            'flag-mode',
            flagMode ? 'Mod: Bayrak (açmaya geç)' : 'Mod: Aç (bayrağa geç)',
            () => update(() => flagMode = !flagMode),
          ),
          const SizedBox(height: 12),
          board(
            5,
            25,
            (i) => mines.lost && mines.mines.contains(i)
                ? '✹'
                : mines.flags.contains(i)
                ? '⚑'
                : mines.opened.contains(i)
                ? '${mines.near(i)}'
                : '?',
            (i) => update(() => flagMode ? mines.flag(i) : mines.reveal(i)),
            enabled: (i) =>
                !mines.won && !mines.lost && !mines.opened.contains(i),
            highlighted: mines.opened.contains,
          ),
        ];
      case AdditionalGameKind.hangman:
        final ended = hangman.won || hangman.lost;
        return [
          status(
            hangman.won
                ? 'Kelimeyi buldun!'
                : hangman.lost
                ? 'Tur bitti. Kelime: ${hangman.word}'
                : 'Yanlış: ${hangman.errors}/6',
          ),
          Text(
            hangman.masked,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          Text('Denenen: ${hangman.guessed.join(', ')}'),
          const SizedBox(height: 12),
          inputField(enabled: !ended, numeric: false),
          const SizedBox(height: 8),
          action('guess', 'Harf dene', ended ? null : () => submit()),
          if (inputFeedback.isNotEmpty) Text(inputFeedback),
          const SizedBox(height: 12),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              for (final l in HangmanState.alphabet.split(''))
                SizedBox(
                  width: 52,
                  height: 52,
                  child: OutlinedButton(
                    key: ValueKey('key-$l'),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(44, 44),
                    ),
                    onPressed: ended || hangman.guessed.contains(l)
                        ? null
                        : () => submit(l),
                    child: FittedBox(fit: BoxFit.scaleDown, child: Text(l)),
                  ),
                ),
            ],
          ),
        ];
      case AdditionalGameKind.number:
        return [
          status(
            number.won
                ? 'Buldun!'
                : number.lost
                ? 'Hak bitti. Sayı: ${number.answer}'
                : 'Tahmin: ${number.attempts}/7',
          ),
          if (!number.won && number.message.isNotEmpty) Text(number.message),
          Text('Denenen: ${number.guesses.join(', ')}'),
          const SizedBox(height: 12),
          inputField(enabled: !number.won && !number.lost, numeric: true),
          const SizedBox(height: 8),
          action(
            'guess',
            'Tahmin et',
            number.won || number.lost ? null : () => submit(),
          ),
        ];
      case AdditionalGameKind.simon:
        final colors = Theme.of(context).colorScheme;
        return [
          status(
            simon.won
                ? '8 adımı tamamladın!'
                : simon.lost
                ? 'Sıra bozuldu. Tekrar dene.'
                : !simon.started
                ? 'Hazır olduğunda başlat.'
                : simon.showing
                ? 'İzle • ${simon.sequence.length}/8 adım'
                : 'Sıra sende • ${simon.position}/${simon.sequence.length}',
          ),
          if (!simon.started)
            action('start-sequence', 'Başlat', () {
              update(simon.start);
              showSequence();
            }),
          if (simon.showing)
            Semantics(
              liveRegion: true,
              child: Text(
                lit == null ? '…' : 'Işık: ${lit! + 1}',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (var i = 0; i < 4; i++)
                SizedBox(
                  width: 112,
                  height: 80,
                  child: OutlinedButton(
                    key: ValueKey('pad-$i'),
                    style: ButtonStyle(
                      backgroundColor: WidgetStatePropertyAll(
                        lit == i ? colors.primary : colors.secondaryContainer,
                      ),
                      foregroundColor: WidgetStatePropertyAll(
                        lit == i
                            ? colors.onPrimary
                            : colors.onSecondaryContainer,
                      ),
                    ),
                    onPressed:
                        !simon.started ||
                            simon.showing ||
                            simon.won ||
                            simon.lost
                        ? null
                        : () => pressPad(i),
                    child: Text(
                      '${i + 1}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ];
    }
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(16),
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.kind.title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(widget.kind.instructions),
            const SizedBox(height: 12),
            action('restart', 'Yeniden başlat', restart),
            ...content(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    ),
  );
}
