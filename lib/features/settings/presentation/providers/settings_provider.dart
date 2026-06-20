import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/service_providers.dart';
import '../../../../core/services/storage_service.dart';

/// App-wide settings: theme mode, locale, biometric login and notifications.
class SettingsState extends Equatable {
  const SettingsState({
    this.themeMode = ThemeMode.system,
    this.locale = 'en',
    this.biometricEnabled = false,
    this.notificationsEnabled = true,
    this.onboardingSeen = false,
  });

  final ThemeMode themeMode;
  final String locale;
  final bool biometricEnabled;
  final bool notificationsEnabled;
  final bool onboardingSeen;

  SettingsState copyWith({
    ThemeMode? themeMode,
    String? locale,
    bool? biometricEnabled,
    bool? notificationsEnabled,
    bool? onboardingSeen,
  }) =>
      SettingsState(
        themeMode: themeMode ?? this.themeMode,
        locale: locale ?? this.locale,
        biometricEnabled: biometricEnabled ?? this.biometricEnabled,
        notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
        onboardingSeen: onboardingSeen ?? this.onboardingSeen,
      );

  @override
  List<Object?> get props => <Object?>[
        themeMode,
        locale,
        biometricEnabled,
        notificationsEnabled,
        onboardingSeen,
      ];
}

final settingsProvider =
    NotifierProvider<SettingsNotifier, SettingsState>(SettingsNotifier.new);

class SettingsNotifier extends Notifier<SettingsState> {
  late final StorageService _storage = ref.read(storageServiceProvider);

  @override
  SettingsState build() {
    final String themeName =
        _storage.getSetting<String>(AppConstants.themeModeKey) ?? 'system';
    return SettingsState(
      themeMode: _themeFromName(themeName),
      locale: _storage.getSetting<String>(AppConstants.localeKey) ?? 'en',
      biometricEnabled:
          _storage.getSetting<bool>(AppConstants.biometricEnabledKey) ?? false,
      notificationsEnabled: _storage
              .getSetting<bool>(AppConstants.notificationsEnabledKey) ??
          true,
      onboardingSeen:
          _storage.getSetting<bool>(AppConstants.onboardingSeenKey) ?? false,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _storage.setSetting(AppConstants.themeModeKey, mode.name);
  }

  Future<void> toggleDarkMode(bool dark) =>
      setThemeMode(dark ? ThemeMode.dark : ThemeMode.light);

  Future<void> setLocale(String locale) async {
    state = state.copyWith(locale: locale);
    await _storage.setSetting(AppConstants.localeKey, locale);
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    state = state.copyWith(biometricEnabled: enabled);
    await _storage.setSetting(AppConstants.biometricEnabledKey, enabled);
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    state = state.copyWith(notificationsEnabled: enabled);
    await _storage.setSetting(AppConstants.notificationsEnabledKey, enabled);
  }

  Future<void> completeOnboarding() async {
    state = state.copyWith(onboardingSeen: true);
    await _storage.setSetting(AppConstants.onboardingSeenKey, true);
  }

  ThemeMode _themeFromName(String name) => switch (name) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
}
