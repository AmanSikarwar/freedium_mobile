import 'package:flutter_test/flutter_test.dart';
import 'package:freedium_mobile/core/utils/preferences_recovery.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test_helpers.dart';

void main() {
  const snapshotKey = 'snapshot';
  const recoveryKey = 'recovery';

  Future<void> preserve(SharedPreferencesWithCache prefs) =>
      preserveSnapshotForRecovery(
        prefs,
        snapshotKey: snapshotKey,
        recoveryKey: recoveryKey,
      );

  test('does nothing without a snapshot', () async {
    final prefs = await mockPrefs();

    await preserve(prefs);

    expect(prefs.keys, isEmpty);
  });

  test('keeps earlier copies and fills the next numbered slot', () async {
    final prefs = await mockPrefs({snapshotKey: 'first'});

    await preserve(prefs);
    await prefs.setString(snapshotKey, 'second');
    await preserve(prefs);
    await prefs.setString(snapshotKey, 'third');
    await preserve(prefs);

    expect(prefs.getString(recoveryKey), 'first');
    expect(prefs.getString('${recoveryKey}_1'), 'second');
    expect(prefs.getString('${recoveryKey}_2'), 'third');
  });

  test('skips a snapshot already preserved in a numbered slot', () async {
    final prefs = await mockPrefs({
      snapshotKey: 'second',
      recoveryKey: 'first',
      '${recoveryKey}_1': 'second',
    });

    await preserve(prefs);

    expect(prefs.keys, {snapshotKey, recoveryKey, '${recoveryKey}_1'});
  });
}
