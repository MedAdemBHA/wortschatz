import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_strings.dart';

enum AppThemeMode { light, dark, system }

class SettingsState {
  final AppLanguage language;
  final AppThemeMode themeMode;
  final int dailyNewCards;
  final int dailyReviews;
  final bool notificationsEnabled;
  final int reminderHour;
  final int reminderMinute;
  final bool backupReminderEnabled;

  const SettingsState({
    this.language = AppLanguage.english,
    this.themeMode = AppThemeMode.system,
    this.dailyNewCards = 10,
    this.dailyReviews = 50,
    this.notificationsEnabled = true,
    this.reminderHour = 20,
    this.reminderMinute = 0,
    this.backupReminderEnabled = false,
  });

  String get reminderTimeLabel {
    final hh = reminderHour.toString().padLeft(2, '0');
    final mm = reminderMinute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  bool get isRTL =>
      language == AppLanguage.derja || language == AppLanguage.arabic;

  ThemeMode get flutterThemeMode {
    switch (themeMode) {
      case AppThemeMode.light:
        return ThemeMode.light;
      case AppThemeMode.dark:
        return ThemeMode.dark;
      case AppThemeMode.system:
        return ThemeMode.system;
    }
  }

  Locale get locale {
    switch (language) {
      case AppLanguage.derja:
        return const Locale('ar', 'TN');
      case AppLanguage.arabic:
        return const Locale('ar');
      case AppLanguage.english:
        return const Locale('en');
      case AppLanguage.deutsch:
        return const Locale('de');
    }
  }

  SettingsState copyWith({
    AppLanguage? language,
    AppThemeMode? themeMode,
    int? dailyNewCards,
    int? dailyReviews,
    bool? notificationsEnabled,
    int? reminderHour,
    int? reminderMinute,
    bool? backupReminderEnabled,
  }) =>
      SettingsState(
        language: language ?? this.language,
        themeMode: themeMode ?? this.themeMode,
        dailyNewCards: dailyNewCards ?? this.dailyNewCards,
        dailyReviews: dailyReviews ?? this.dailyReviews,
        notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
        reminderHour: reminderHour ?? this.reminderHour,
        reminderMinute: reminderMinute ?? this.reminderMinute,
        backupReminderEnabled:
            backupReminderEnabled ?? this.backupReminderEnabled,
      );
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  SettingsNotifier() : super(const SettingsState()) {
    _load();
  }

  static const _kLanguage = 'settings_language';
  static const _kTheme = 'settings_theme';
  static const _kDailyNew = 'settings_daily_new';
  static const _kDailyReview = 'settings_daily_review';
  static const _kNotifications = 'settings_notifications';
  static const _kReminderHour = 'settings_reminder_hour';
  static const _kReminderMinute = 'settings_reminder_minute';
  static const _kBackupReminder = 'settings_backup_reminder';

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final langIndex = prefs.getInt(_kLanguage) ?? AppLanguage.english.index;
    final themeIndex = prefs.getInt(_kTheme) ?? 2;
    final dailyNew = prefs.getInt(_kDailyNew) ?? 10;
    final dailyReview = prefs.getInt(_kDailyReview) ?? 50;
    final notif = prefs.getBool(_kNotifications) ?? true;
    final hour = prefs.getInt(_kReminderHour) ?? 20;
    final minute = prefs.getInt(_kReminderMinute) ?? 0;
    final backupReminder = prefs.getBool(_kBackupReminder) ?? false;
    state = SettingsState(
      language:
          AppLanguage.values[langIndex.clamp(0, AppLanguage.values.length - 1)],
      themeMode: AppThemeMode
          .values[themeIndex.clamp(0, AppThemeMode.values.length - 1)],
      dailyNewCards: dailyNew,
      dailyReviews: dailyReview,
      notificationsEnabled: notif,
      reminderHour: hour.clamp(0, 23),
      reminderMinute: minute.clamp(0, 59),
      backupReminderEnabled: backupReminder,
    );
  }

  Future<void> setLanguage(AppLanguage language) async {
    state = state.copyWith(language: language);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kLanguage, language.index);
  }

  Future<void> setThemeMode(AppThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kTheme, mode.index);
  }

  Future<void> setDailyNewCards(int value) async {
    state = state.copyWith(dailyNewCards: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kDailyNew, value);
  }

  Future<void> setDailyReviews(int value) async {
    state = state.copyWith(dailyReviews: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kDailyReview, value);
  }

  Future<void> setNotificationsEnabled(bool value) async {
    state = state.copyWith(notificationsEnabled: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kNotifications, value);
  }

  Future<void> setReminderTime(int hour, int minute) async {
    state = state.copyWith(reminderHour: hour, reminderMinute: minute);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kReminderHour, hour);
    await prefs.setInt(_kReminderMinute, minute);
  }

  Future<void> setBackupReminderEnabled(bool value) async {
    state = state.copyWith(backupReminderEnabled: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kBackupReminder, value);
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  return SettingsNotifier();
});
