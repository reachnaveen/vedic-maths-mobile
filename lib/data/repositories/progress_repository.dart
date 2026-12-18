import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/progress_model.dart';

class ProgressRepository {
  static const String _storageKey = 'speed_math_adventure_mobile_v1';

  Future<ProgressModel> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null || raw.isEmpty) {
        return const ProgressModel();
      }
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return ProgressModel.fromJson(map);
    } catch (_) {
      return const ProgressModel();
    }
  }

  Future<void> save(ProgressModel progress) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, jsonEncode(progress.toJson()));
    } catch (_) {
      // Ignore persistence errors in restricted environments.
    }
  }
}
