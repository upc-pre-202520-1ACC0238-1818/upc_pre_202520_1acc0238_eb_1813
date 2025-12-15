import 'package:shared_preferences/shared_preferences.dart';

class AppPreferences {
  static const _selectedCountKey = 'selected_count';

  Future<int> getSelectedCount() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_selectedCountKey) ?? 0;
  }

  Future<void> setSelectedCount(int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_selectedCountKey, value);
  }

  Future<void> incrementSelectedCount() async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt(_selectedCountKey) ?? 0;
    await prefs.setInt(_selectedCountKey, current + 1);
  }

  Future<void> decrementSelectedCount() async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt(_selectedCountKey) ?? 0;
    final next = current > 0 ? current - 1 : 0;
    await prefs.setInt(_selectedCountKey, next);
  }
}