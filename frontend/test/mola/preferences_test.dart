import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mergen_frontend/mola/preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test('keeping a game restores it and persists the preference', () async {
    final prefs = await SharedPreferences.getInstance();
    final store = MolaPreferences(prefs);
    await store.setHidden('kod-kilidi', true);
    await store.setKept('kod-kilidi', true);
    expect(store.hidden, isEmpty);
    expect(MolaPreferences(prefs).kept, contains('kod-kilidi'));
    await store.setHidden('kod-kilidi', true);
    expect(store.kept, isEmpty);
  });
  test('hiding a game persists locally and can be reversed', () async {
    final prefs = await SharedPreferences.getInstance();
    final store = MolaPreferences(prefs);
    await store.setHidden('kod-kilidi', true);
    expect(MolaPreferences(prefs).hidden, contains('kod-kilidi'));
    await store.setHidden('kod-kilidi', false);
    expect(MolaPreferences(prefs).hidden, isEmpty);
  });
}
