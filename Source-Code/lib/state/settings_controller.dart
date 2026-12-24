import 'package:flutter/material.dart';

import '../data/models/app_settings.dart';
import '../data/repositories/bill_repository.dart';

/// Provider-style ChangeNotifier managing persisted BillBox preferences and local profile.
class SettingsController extends ChangeNotifier {
  SettingsController(this._repository);

  final BillRepository _repository;

  AppSettings _settings = const AppSettings();
  bool _isLoaded = false;

  AppSettings get settings => _settings;
  bool get isLoaded => _isLoaded;
  ThemeMode get themeMode => _settings.themeMode;
  String get currencySymbol => _settings.currencySymbol;
  int get reminderDaysBefore => _settings.reminderDaysBefore;
  bool get hasSeededDemoData => _settings.hasSeededDemoData;
  String get ownerName => _settings.ownerName;
  String get householdName => _settings.householdName;
  bool get remindersEnabled => _settings.remindersEnabled;
  List<int> get reminderDaysList => _settings.reminderDaysList;
  bool get overdueAlertsEnabled => _settings.overdueAlertsEnabled;
  int get anomalyThresholdPercent => _settings.anomalyThresholdPercent;

  Future<void> initialize() async {
    _settings = await _repository.loadSettings();
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_settings.themeMode == mode) return;
    await _save(_settings.copyWith(themeMode: mode));
  }

  Future<void> setCurrencySymbol(String symbol) async {
    if (_settings.currencySymbol == symbol) return;
    await _save(_settings.copyWith(currencySymbol: symbol));
  }

  Future<void> setReminderDaysBefore(int days) async {
    if (_settings.reminderDaysBefore == days) return;
    await _save(_settings.copyWith(reminderDaysBefore: days));
  }

  Future<void> updateProfile({
    required String ownerName,
    required String householdName,
  }) async {
    await _save(
      _settings.copyWith(
        ownerName: ownerName.trim().isEmpty
            ? _settings.ownerName
            : ownerName.trim(),
        householdName: householdName.trim().isEmpty
            ? _settings.householdName
            : householdName.trim(),
      ),
    );
  }

  Future<void> setRemindersEnabled(bool enabled) async {
    await _save(_settings.copyWith(remindersEnabled: enabled));
  }

  Future<void> toggleReminderDay(int days) async {
    final next = List<int>.from(_settings.reminderDaysList);
    if (next.contains(days)) {
      if (next.length == 1) return; // keep at least one active interval
      next.remove(days);
    } else {
      next.add(days);
    }
    next.sort((a, b) => b.compareTo(a));
    await _save(_settings.copyWith(reminderDaysList: next));
  }

  Future<void> setOverdueAlertsEnabled(bool enabled) async {
    await _save(_settings.copyWith(overdueAlertsEnabled: enabled));
  }

  Future<void> setAnomalyThresholdPercent(int percent) async {
    await _save(_settings.copyWith(anomalyThresholdPercent: percent));
  }

  Future<void> markDemoDataSeeded() async {
    if (_settings.hasSeededDemoData) return;
    await _save(_settings.copyWith(hasSeededDemoData: true));
  }

  Future<void> _save(AppSettings updated) async {
    _settings = updated;
    notifyListeners();
    await _repository.saveSettings(_settings);
  }
}
