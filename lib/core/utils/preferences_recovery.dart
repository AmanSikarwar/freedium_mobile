import 'package:shared_preferences/shared_preferences.dart';

/// Copies [snapshotKey] to the first free numbered [recoveryKey] slot.
Future<void> preserveSnapshotForRecovery(
  SharedPreferencesWithCache prefs, {
  required String snapshotKey,
  required String recoveryKey,
}) async {
  final raw = prefs.getString(snapshotKey);
  if (raw == null) return;

  var index = 0;
  while (true) {
    final key = index == 0 ? recoveryKey : '${recoveryKey}_$index';
    final existing = prefs.get(key);
    if (existing == raw) return;
    if (existing == null) {
      try {
        await prefs.setString(key, raw);
      } catch (_) {
        await prefs.reloadCache();
        rethrow;
      }
      return;
    }
    index++;
  }
}
