/// Lesson 91: Explained Firebase & Sqflite Services.
///
/// Sqflite = local SQLite database stored inside the device. Works fully
/// offline, no account, no internet; data stays on that one device and is
/// lost if the app is uninstalled. Best for notes, cached data, settings.
///
/// Firebase = Google cloud backend (Firestore database, Authentication,
/// Storage, etc.). Data syncs across devices and users in real time, but
/// needs internet and a Firebase project (google-services config). Best
/// for shared/multi-device data, login, chat, leaderboards.
///
/// This app uses Sqflite (Lessons 84-90). No Firebase project/config exists
/// in this environment, so Firebase is explained and compared here, not
/// connected — same honest limit as Week 4.
enum StorageService { sqflite, firebase }

class StorageChoice {
  const StorageChoice(this.service, this.reason);
  final StorageService service;
  final String reason;
}

/// Pick the right service for a requirement (Lesson 91 decision rule).
StorageChoice chooseStorage({
  required bool needsCloudSync,
  required bool needsUserAccounts,
  required bool mustWorkOfflineOnly,
}) {
  if (needsCloudSync || needsUserAccounts) {
    return const StorageChoice(
      StorageService.firebase,
      'Firebase: cloud sync / user accounts across devices.',
    );
  }
  if (mustWorkOfflineOnly) {
    return const StorageChoice(
      StorageService.sqflite,
      'Sqflite: local-only data, works fully offline on this device.',
    );
  }
  return const StorageChoice(
    StorageService.sqflite,
    'Sqflite: simple local records need no cloud backend.',
  );
}

const firebaseVsSqflite = <String, Map<String, String>>{
  'location': {'sqflite': 'On the device', 'firebase': 'Google cloud'},
  'internet': {'sqflite': 'Not needed', 'firebase': 'Needed for sync'},
  'accounts': {'sqflite': 'None', 'firebase': 'Firebase Authentication'},
  'sharing': {'sqflite': 'Single device only', 'firebase': 'Many devices/users'},
  'setup': {'sqflite': 'Add sqflite package', 'firebase': 'Firebase project + config files'},
};
