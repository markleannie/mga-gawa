import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Reader preferences such as text size and narration speed.
///
/// These are device settings rather than content, so they live in
/// SharedPreferences instead of the story database.
class ReadingSettingsProvider extends ChangeNotifier {
  static const _textSizeKey = 'reading_text_size';
  static const _narrationRateKey = 'reading_narration_rate';
  static const _nightModeKey = 'reading_night_mode';
  static const _compactIllustrationsKey = 'reading_compact_illustrations';

  /// Bounds mirror the reader's slider so a saved value is always valid.
  static const double minTextSize = 17;
  static const double maxTextSize = 29;
  static const double defaultTextSize = 21;

  double _textSize = defaultTextSize;
  double _narrationRate = 0.45;
  bool _nightMode = false;
  bool _compactIllustrations = false;

  double get textSize => _textSize;
  double get narrationRate => _narrationRate;
  bool get nightMode => _nightMode;
  bool get compactIllustrations => _compactIllustrations;

  Future<void> load() async {
    final preferences = await SharedPreferences.getInstance();
    _textSize = (preferences.getDouble(_textSizeKey) ?? defaultTextSize).clamp(
      minTextSize,
      maxTextSize,
    );
    _narrationRate =
        (preferences.getDouble(_narrationRateKey) ?? 0.45).clamp(0.0, 1.0);
    _nightMode = preferences.getBool(_nightModeKey) ?? false;
    _compactIllustrations =
        preferences.getBool(_compactIllustrationsKey) ?? false;
    notifyListeners();
  }

  Future<void> setTextSize(double value) async {
    _textSize = value.clamp(minTextSize, maxTextSize);
    notifyListeners();
    final preferences = await SharedPreferences.getInstance();
    await preferences.setDouble(_textSizeKey, _textSize);
  }

  Future<void> setNarrationRate(double value) async {
    _narrationRate = value.clamp(0.0, 1.0);
    notifyListeners();
    final preferences = await SharedPreferences.getInstance();
    await preferences.setDouble(_narrationRateKey, _narrationRate);
  }

  Future<void> setNightMode(bool enabled) async {
    _nightMode = enabled;
    notifyListeners();
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_nightModeKey, enabled);
  }

  Future<void> setCompactIllustrations(bool enabled) async {
    _compactIllustrations = enabled;
    notifyListeners();
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_compactIllustrationsKey, enabled);
  }
}
