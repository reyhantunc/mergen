import '../theme/app_theme.dart';
import 'mergen_brand.dart';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const mixedHomeDefault = bool.fromEnvironment(
  'MERGEN_MIXED_HOME',
  defaultValue: true,
);
const homePreferenceKey = 'mergen.mixed-home.v1';

typedef HomePreferenceLoader = Future<SharedPreferences> Function();

/// Production is classic-only and never reads or writes the archived layout
/// preference. The legacy test entry point retains the reversible experiment.
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.classicBuilder,
    required this.mixedBuilder,
    this.classicOnly = false,
    this.initialMixed = mixedHomeDefault,
    this.forceClassic = false,
    this.loadPreferences,
  });
  final WidgetBuilder classicBuilder, mixedBuilder;
  final bool initialMixed, forceClassic, classicOnly;
  final HomePreferenceLoader? loadPreferences;
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late bool mixed =
      !widget.classicOnly && !widget.forceClassic && widget.initialMixed;
  bool storageUnavailable = false;
  SharedPreferences? preferences;
  int revision = 0;
  Future<void> writes = Future.value();
  @override
  void initState() {
    super.initState();
    if (!widget.classicOnly) load();
  }

  Future<void> load() async {
    final request = revision;
    try {
      final store =
          await (widget.loadPreferences ?? SharedPreferences.getInstance)();
      if (!mounted) return;
      preferences = store;
      if (request == revision && !widget.forceClassic) {
        setState(
          () => mixed = store.getBool(homePreferenceKey) ?? widget.initialMixed,
        );
      }
    } catch (_) {
      if (mounted) setState(() => storageUnavailable = true);
    }
  }

  Future<void> toggle() async {
    final next = !mixed;
    revision++;
    setState(() => mixed = next);
    // Serialize writes so rapid toggles cannot persist an older choice last.
    writes = writes.then((_) async {
      try {
        final store =
            preferences ??
            await (widget.loadPreferences ?? SharedPreferences.getInstance)();
        preferences = store;
        final saved = await store.setBool(homePreferenceKey, next);
        if (!saved) throw StateError('Preference unavailable');
      } catch (_) {
        if (mounted) setState(() => storageUnavailable = true);
      }
    });
    await writes;
    if (mounted && widget.forceClassic && next) {
      Navigator.of(context).pushNamedAndRemoveUntil('/', (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: MergenColors.of(context).toolbar,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              children: [
                if (mixed)
                  const MergenBrand(key: ValueKey('mergen-brand'))
                else
                  const Text(
                    'MERGEN / Klasik haber görünümü',
                    style: TextStyle(fontSize: 12),
                  ),
                if (!widget.classicOnly)
                  TextButton.icon(
                    onPressed: toggle,
                    icon: Icon(
                      mixed
                          ? Icons.view_agenda_outlined
                          : Icons.dashboard_outlined,
                      size: 18,
                    ),
                    label: Text(
                      mixed ? 'Klasik görünüme dön' : 'Yeni ana sayfayı dene',
                    ),
                  ),
                if (ThemePreferenceScope.maybeOf(context) case final theme?)
                  TextButton.icon(
                    onPressed: theme.toggle,
                    icon: Icon(
                      theme.light
                          ? Icons.dark_mode_outlined
                          : Icons.light_mode_outlined,
                      size: 18,
                    ),
                    label: Text(theme.light ? 'Koyu tema' : 'Açık tema'),
                  ),
                if (ThemePreferenceScope.maybeOf(context)?.storageUnavailable ??
                    false)
                  const Text(
                    'Tema yalnızca bu oturumda; tarayıcı depolaması kullanılamıyor.',
                    style: TextStyle(fontSize: 11),
                  ),
                if (storageUnavailable)
                  const Text(
                    'Tercih yalnızca bu oturumda; tarayıcı depolaması kullanılamıyor.',
                    style: TextStyle(fontSize: 11),
                  ),
              ],
            ),
          ),
          Expanded(
            child: mixed
                ? widget.mixedBuilder(context)
                : widget.classicBuilder(context),
          ),
        ],
      ),
    ),
  );
}
