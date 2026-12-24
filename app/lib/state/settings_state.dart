import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Preferences of the app itself; everything about a Gateway lives with its host.
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.language,
    this.returnKeySends = false,
    this.loaded = false,
  });

  final ThemeMode themeMode;

  /// `zh` or `en`; null follows the system.
  final String? language;

  /// The software keyboard's Return action sends instead of inserting a newline.
  final bool returnKeySends;
  final bool loaded;

  AppSettings copyWith({ThemeMode? themeMode, String? Function()? language, bool? returnKeySends}) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    language: language == null ? this.language : language(),
    returnKeySends: returnKeySends ?? this.returnKeySends,
    loaded: loaded,
  );
}

class SettingsController extends Notifier<AppSettings> {
  static const _themeKey = 'theme_mode';
  static const _languageKey = 'app_language';
  static const _returnKeyKey = 'return_key_sends';
  late Future<void> _loaded;

  @override
  AppSettings build() {
    _loaded = _load();
    return const AppSettings();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!ref.mounted) return;
    state = AppSettings(
      themeMode: ThemeMode.values.asNameMap()[prefs.getString(_themeKey)] ?? ThemeMode.system,
      language: switch (prefs.getString(_languageKey)) {
        final code? when code == 'zh' || code == 'en' => code,
        _ => null,
      },
      returnKeySends: prefs.getBool(_returnKeyKey) ?? false,
      loaded: true,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _loaded;
    if (!ref.mounted) return;
    state = state.copyWith(themeMode: mode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, mode.name);
  }

  Future<void> setLanguage(String? code) async {
    await _loaded;
    if (!ref.mounted) return;
    state = state.copyWith(language: () => code);
    final prefs = await SharedPreferences.getInstance();
    code == null ? await prefs.remove(_languageKey) : await prefs.setString(_languageKey, code);
  }

  Future<void> setReturnKeySends(bool value) async {
    await _loaded;
    if (!ref.mounted) return;
    state = state.copyWith(returnKeySends: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_returnKeyKey, value);
  }
}

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(SettingsController.new);
