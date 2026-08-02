import 'package:shared_preferences/shared_preferences.dart';
import '../models/match_model.dart';

class LocalStorageService {
  static final LocalStorageService _instance = LocalStorageService._internal();
  factory LocalStorageService() => _instance;
  LocalStorageService._internal();

  static const String _matchesKey = 'matches';

  /// Save a completed match to local storage.
  Future<void> saveMatch(MatchModel match) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getStringList(_matchesKey) ?? [];
    // Prepend so newest is first
    existing.insert(0, match.toJson());
    await prefs.setStringList(_matchesKey, existing);
  }

  /// Load all saved matches (newest first).
  Future<List<MatchModel>> loadMatches() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_matchesKey) ?? [];
    return raw.map((json) => MatchModel.fromJson(json)).toList();
  }

  /// Clear all match history.
  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_matchesKey);
  }
}
