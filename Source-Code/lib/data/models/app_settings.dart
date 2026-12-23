import 'package:flutter/material.dart';

/// Persisted user preferences for BillBox.
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.currencySymbol = '₹',
    this.reminderDaysBefore = 3,
    this.hasSeededDemoData = false,
  });

  final ThemeMode themeMode;
  final String currencySymbol;
  final int reminderDaysBefore;
  final bool hasSeededDemoData;

  AppSettings copyWith({
    ThemeMode? themeMode,
    String? currencySymbol,
    int? reminderDaysBefore,
    bool? hasSeededDemoData,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      reminderDaysBefore: reminderDaysBefore ?? this.reminderDaysBefore,
      hasSeededDemoData: hasSeededDemoData ?? this.hasSeededDemoData,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'themeMode': themeMode.name,
      'currencySymbol': currencySymbol,
      'reminderDaysBefore': reminderDaysBefore,
      'hasSeededDemoData': hasSeededDemoData,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      themeMode: _parseThemeMode(json['themeMode'] as String?),
      currencySymbol: json['currencySymbol'] as String? ?? '₹',
      reminderDaysBefore: (json['reminderDaysBefore'] as num?)?.toInt() ?? 3,
      hasSeededDemoData: json['hasSeededDemoData'] as bool? ?? false,
    );
  }

  static ThemeMode _parseThemeMode(String? raw) {
    switch (raw) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }
}
