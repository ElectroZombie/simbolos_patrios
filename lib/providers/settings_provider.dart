import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Reading preferences: text size, high contrast and (persisted) state.
class SettingsProvider extends ChangeNotifier {
  static const _kFontScale = 'fontScale';
  static const _kHighContrast = 'highContrast';

  double fontScale = 1.0;
  bool highContrast = false;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    fontScale = prefs.getDouble(_kFontScale) ?? 1.0;
    highContrast = prefs.getBool(_kHighContrast) ?? false;
    notifyListeners();
  }

  Future<void> changeFontScale(double delta) async {
    fontScale = (fontScale + delta).clamp(0.9, 1.5);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_kFontScale, fontScale);
    notifyListeners();
  }

  Future<void> toggleHighContrast() async {
    highContrast = !highContrast;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kHighContrast, highContrast);
    notifyListeners();
  }
}
