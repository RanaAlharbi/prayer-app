import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  final SharedPreferences _prefs;

  SettingsCubit({required SharedPreferences prefs})
      : _prefs = prefs,
        super(const SettingsState());

  static const supportedLocales = [
    Locale('en'),
    Locale('ar'),
    Locale('ur'),
    Locale('fr'),
    Locale('tr'),
  ];

  Future<void> loadSettings() async {
    final themeModeStr = _prefs.getString('theme_mode') ?? 'dark';
    final languageCode = _prefs.getString('language_code') ?? 'en';
    final notificationsEnabled = _prefs.getBool('notifications_enabled') ?? true;
    emit(SettingsState(
      themeMode: _parseThemeMode(themeModeStr),
      languageCode: languageCode,
      notificationsEnabled: notificationsEnabled,
    ));
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _prefs.setString('theme_mode', mode.name);
    emit(state.copyWith(themeMode: mode));
  }

  Future<void> setLanguage(String languageCode) async {
    await _prefs.setString('language_code', languageCode);
    emit(state.copyWith(languageCode: languageCode));
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    await _prefs.setBool('notifications_enabled', enabled);
    if (enabled) {
      await OneSignal.Notifications.requestPermission(true);
      OneSignal.User.pushSubscription.optIn();
    } else {
      OneSignal.User.pushSubscription.optOut();
    }
    emit(state.copyWith(notificationsEnabled: enabled));
  }

  ThemeMode _parseThemeMode(String str) {
    switch (str) {
      case 'light':  return ThemeMode.light;
      case 'system': return ThemeMode.system;
      default:       return ThemeMode.dark;
    }
  }
}
