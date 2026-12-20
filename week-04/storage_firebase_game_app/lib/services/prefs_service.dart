// MGD401 — Week 4, Lesson 80: Introduction to the Shared Preferences.
// Small key-value data saved on the device: player name, game high score
// and a dark-mode flag. Survives app restart; not for large/secret data.
import 'package:shared_preferences/shared_preferences.dart';

class PrefsService {
  PrefsService(this._prefs);

  static Future<PrefsService> load() async {
    return PrefsService(await SharedPreferences.getInstance());
  }

  final SharedPreferences _prefs;

  static const _playerNameKey = 'player_name';
  static const _highScoreKey = 'high_score';
  static const _darkModeKey = 'dark_mode';

  String get playerName => _prefs.getString(_playerNameKey) ?? '';
  Future<void> setPlayerName(String name) =>
      _prefs.setString(_playerNameKey, name);

  int get highScore => _prefs.getInt(_highScoreKey) ?? 0;

  /// Saves [score] only if it beats the stored high score.
  /// Returns true when a new high score was saved.
  Future<bool> saveScoreIfHigh(int score) async {
    if (score <= highScore) return false;
    await _prefs.setInt(_highScoreKey, score);
    return true;
  }

  bool get darkMode => _prefs.getBool(_darkModeKey) ?? false;
  Future<void> setDarkMode(bool value) => _prefs.setBool(_darkModeKey, value);

  Future<void> clearAll() => _prefs.clear();
}
