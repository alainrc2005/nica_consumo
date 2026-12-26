import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Preferencias locales del usuario (tema, tamaño de lectura y checklist).
class AppSettings {
  const AppSettings({
    required this.themeMode,
    required this.readerFontScale,
    required this.checkedSteps,
  });

  final ThemeMode themeMode;
  final double readerFontScale;
  final Set<String> checkedSteps;

  bool isStepChecked(String stepId) => checkedSteps.contains(stepId);

  int checkedCountForGuide(String guideId) =>
      checkedSteps.where((id) => id.startsWith('$guideId-')).length;

  AppSettings copyWith({
    ThemeMode? themeMode,
    double? readerFontScale,
    Set<String>? checkedSteps,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      readerFontScale: readerFontScale ?? this.readerFontScale,
      checkedSteps: checkedSteps ?? this.checkedSteps,
    );
  }
}

class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier(this._prefs) : super(_load(_prefs));

  final SharedPreferences _prefs;

  static const String _themeKey = 'theme_mode';
  static const String _scaleKey = 'reader_font_scale';
  static const String _checklistKey = 'checked_steps';

  static const double minScale = 0.8;
  static const double maxScale = 1.6;

  static AppSettings _load(SharedPreferences prefs) {
    final themeMode = switch (prefs.getString(_themeKey)) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    final scale = (prefs.getDouble(_scaleKey) ?? 1.0).clamp(minScale, maxScale).toDouble();
    final checked = (prefs.getStringList(_checklistKey) ?? const <String>[]).toSet();
    return AppSettings(
      themeMode: themeMode,
      readerFontScale: scale,
      checkedSteps: checked,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (state.themeMode == mode) return;
    state = state.copyWith(themeMode: mode);
    await _prefs.setString(_themeKey, mode.name);
  }

  Future<void> setReaderFontScale(double scale) async {
    final clamped = scale.clamp(minScale, maxScale).toDouble();
    if ((clamped - state.readerFontScale).abs() < 0.001) return;
    state = state.copyWith(readerFontScale: clamped);
    await _prefs.setDouble(_scaleKey, clamped);
  }

  Future<void> adjustReaderFontScale(double delta) => setReaderFontScale(state.readerFontScale + delta);

  Future<void> toggleStep(String stepId) async {
    final next = Set<String>.from(state.checkedSteps);
    if (!next.add(stepId)) {
      next.remove(stepId);
    }
    state = state.copyWith(checkedSteps: next);
    final sorted = next.toList()..sort();
    await _prefs.setStringList(_checklistKey, sorted);
  }

  Future<void> clearChecklist() async {
    state = state.copyWith(checkedSteps: <String>{});
    await _prefs.remove(_checklistKey);
  }
}
