import 'package:shared_preferences/shared_preferences.dart';

class MolaPreferences {
  MolaPreferences(this.prefs);
  final SharedPreferences prefs;
  Set<String> get hidden =>
      (prefs.getStringList('mergen.mola.hidden.v1') ?? []).toSet();
  Set<String> get kept =>
      (prefs.getStringList('mergen.mola.kept.v1') ?? []).toSet();
  Future<void> setHidden(String id, bool value) async {
    final next = hidden;
    value ? next.add(id) : next.remove(id);
    if (!await prefs.setStringList(
      'mergen.mola.hidden.v1',
      next.toList()..sort(),
    )) {
      throw StateError('Tercih kaydedilemedi.');
    }
    if (value && kept.contains(id)) await setKept(id, false);
  }

  Future<void> setKept(String id, bool value) async {
    final next = kept;
    value ? next.add(id) : next.remove(id);
    if (!await prefs.setStringList(
      'mergen.mola.kept.v1',
      next.toList()..sort(),
    )) {
      throw StateError('Tercih kaydedilemedi.');
    }
    if (value && hidden.contains(id)) await setHidden(id, false);
  }
}
