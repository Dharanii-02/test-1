import 'package:flutter/material.dart';

import '../data/models/app_settings.dart';
import '../data/repositories/bill_repository.dart';

/// Provider-style ChangeNotifier managing persisted BillBox preferences.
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

  Future<void> initialize() async {
    _settings = await _repository.loadSettings();
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_settings.themeMode == mode) return;
    _settings = _settings.copyWith(themeMode: mode);
    notifyListeners();
    await _repository.saveSettings(_settings);
  }

  Future<void> setCurrencySymbol(String symbol) async {
    if (_settings.currencySymbol == symbol) return;
    _settings = _settings.copyWith(currencySymbol: symbol);
    notifyListeners();
    await _repository.saveSettings(_settings);
  }

  Future<void> setReminderDaysBefore(int days) async {
    if (_settings.reminderDaysBefore == days) return;
    _settings = _settings.copyWith(reminderDaysBefore: days);
    notifyListeners();
    await _repository.saveSettings(_settings);
  }

  Future<void> markDemoDataSeeded() async {
    if (_settings.hasSeededDemoData) return;
    _settings = _settings.copyWith(hasSeededDemoData: true);
    notifyListeners();
    await _repository.saveSettings(_settings);
  }
}
