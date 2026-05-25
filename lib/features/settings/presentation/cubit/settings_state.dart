import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class SettingsState extends Equatable {
  final ThemeMode themeMode;
  final String languageCode;
  final bool notificationsEnabled;

  const SettingsState({
    this.themeMode = ThemeMode.dark,
    this.languageCode = 'en',
    this.notificationsEnabled = true,
  });

  Locale get locale => Locale(languageCode);

  SettingsState copyWith({
    ThemeMode? themeMode,
    String? languageCode,
    bool? notificationsEnabled,
  }) =>
      SettingsState(
        themeMode: themeMode ?? this.themeMode,
        languageCode: languageCode ?? this.languageCode,
        notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      );

  @override
  List<Object> get props => [themeMode, languageCode, notificationsEnabled];
}
