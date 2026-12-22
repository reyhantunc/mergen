import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const themePreferenceKey = 'mergen.theme.light.v1';
typedef ThemePreferenceLoader = Future<SharedPreferences> Function();

/// Theme-only state; never clears or writes layout/game preferences.
class ThemePreferences extends StatefulWidget {
  const ThemePreferences({
    super.key,
    required this.builder,
    this.loadPreferences,
  });
  final Widget Function(BuildContext, ThemeMode) builder;
  final ThemePreferenceLoader? loadPreferences;
  @override
  State<ThemePreferences> createState() => _ThemePreferencesState();
}

class _ThemePreferencesState extends State<ThemePreferences> {
  bool light = false, storageUnavailable = false;
  int revision = 0;
  SharedPreferences? preferences;
  Future<void> writes = Future.value();
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final request = revision;
    try {
      final store =
          await (widget.loadPreferences ?? SharedPreferences.getInstance)();
      if (!mounted) return;
      preferences = store;
      if (request == revision) {
        setState(() => light = store.getBool(themePreferenceKey) ?? false);
      }
    } catch (_) {
      if (mounted) setState(() => storageUnavailable = true);
    }
  }

  void toggle() {
    final next = !light;
    revision++;
    setState(() => light = next);
    writes = writes.then((_) async {
      try {
        final store =
            preferences ??
            await (widget.loadPreferences ?? SharedPreferences.getInstance)();
        preferences = store;
        if (!await store.setBool(themePreferenceKey, next)) {
          throw StateError('Theme storage unavailable');
        }
      } catch (_) {
        if (mounted) setState(() => storageUnavailable = true);
      }
    });
  }

  @override
  Widget build(BuildContext context) => ThemePreferenceScope(
    light: light,
    storageUnavailable: storageUnavailable,
    toggle: toggle,
    child: widget.builder(context, light ? ThemeMode.light : ThemeMode.dark),
  );
}

class ThemePreferenceScope extends InheritedWidget {
  const ThemePreferenceScope({
    super.key,
    required super.child,
    required this.light,
    required this.storageUnavailable,
    required this.toggle,
  });
  final bool light, storageUnavailable;
  final VoidCallback toggle;
  static ThemePreferenceScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ThemePreferenceScope>();
  @override
  bool updateShouldNotify(ThemePreferenceScope oldWidget) =>
      light != oldWidget.light ||
      storageUnavailable != oldWidget.storageUnavailable;
}

class MergenColors {
  const MergenColors(this.light);
  final bool light;
  static MergenColors of(BuildContext context) =>
      MergenColors(Theme.of(context).brightness == Brightness.light);
  Color get ink => light ? const Color(0xFFF7F9FC) : const Color(0xFF0B1018);
  Color get panel => light ? Colors.white : const Color(0xFF131B27);
  Color get text => light ? const Color(0xFF172333) : const Color(0xFFF1F5FA);
  Color get accent => light ? const Color(0xFF006A50) : const Color(0xFF69E4BB);
  Color get muted => light ? const Color(0xFF526174) : const Color(0xFFAFBED0);
  Color get border => light ? const Color(0xFFCCD5DF) : const Color(0xFF253144);
  Color get toolbar =>
      light ? const Color(0xFFEDF2F7) : const Color(0xFF172333);
  Color get gold => light ? const Color(0xFF795610) : const Color(0xFFD2B783);
  Color get warning =>
      light ? const Color(0xFF805000) : const Color(0xFFFFC88A);
  Color get warningSurface =>
      light ? const Color(0xFFFFF1D6) : const Color(0xFF342B23);
}

ThemeData mergenTheme(Brightness brightness) {
  final p = MergenColors(brightness == Brightness.light);
  final scheme = ColorScheme.fromSeed(
    seedColor: p.accent,
    brightness: brightness,
    primary: p.accent,
    surface: p.panel,
    onSurface: p.text,
  );
  return ThemeData(
    brightness: brightness,
    fontFamily: 'MergenSans',
    useMaterial3: true,
    scaffoldBackgroundColor: p.ink,
    colorScheme: scheme,
    dividerColor: p.border,
    textTheme: Typography.material2021().black.apply(
      bodyColor: p.text,
      displayColor: p.text,
      fontFamily: 'MergenSans',
    ),
    appBarTheme: AppBarTheme(backgroundColor: p.ink, foregroundColor: p.text),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.panel,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    ),
  );
}
