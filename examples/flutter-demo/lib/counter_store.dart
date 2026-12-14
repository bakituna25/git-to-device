import 'package:shared_preferences/shared_preferences.dart';

/// Persists a single integer on the device so that an in-place update can be
/// shown to keep existing application data.
class CounterStore {
  CounterStore(this._prefs);

  static const String key = 'g2d_demo_counter';

  final SharedPreferencesAsync _prefs;

  Future<int> read() async => await _prefs.getInt(key) ?? 0;

  Future<int> increment() async {
    final next = await read() + 1;
    await _prefs.setInt(key, next);
    return next;
  }

  Future<void> reset() => _prefs.remove(key);
}
