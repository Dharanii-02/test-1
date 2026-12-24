import 'package:flutter/material.dart';

/// Persisted user profile, notification, and display preferences for BillBox.
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.currencySymbol = '₹',
    this.reminderDaysBefore = 3,
    this.hasSeededDemoData = false,
    this.ownerName = 'Household Admin',
    this.householdName = 'My Home',
    this.remindersEnabled = true,
    this.reminderDaysList = const <int>[7, 3, 1],
    this.overdueAlertsEnabled = true,
    this.anomalyThresholdPercent = 30,
  });

  final ThemeMode themeMode;
  final String currencySymbol;
  final int reminderDaysBefore;
  final bool hasSeededDemoData;
  final String ownerName;
  final String householdName;
  final bool remindersEnabled;
  final List<int> reminderDaysList;
  final bool overdueAlertsEnabled;
  final int anomalyThresholdPercent;

  AppSettings copyWith({
    ThemeMode? themeMode,
    String? currencySymbol,
    int? reminderDaysBefore,
    bool? hasSeededDemoData,
    String? ownerName,
    String? householdName,
    bool? remindersEnabled,
    List<int>? reminderDaysList,
    bool? overdueAlertsEnabled,
    int? anomalyThresholdPercent,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      reminderDaysBefore: reminderDaysBefore ?? this.reminderDaysBefore,
      hasSeededDemoData: hasSeededDemoData ?? this.hasSeededDemoData,
      ownerName: ownerName ?? this.ownerName,
      householdName: householdName ?? this.householdName,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      reminderDaysList: reminderDaysList ?? this.reminderDaysList,
      overdueAlertsEnabled: overdueAlertsEnabled ?? this.overdueAlertsEnabled,
      anomalyThresholdPercent:
          anomalyThresholdPercent ?? this.anomalyThresholdPercent,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'themeMode': themeMode.name,
      'currencySymbol': currencySymbol,
      'reminderDaysBefore': reminderDaysBefore,
      'hasSeededDemoData': hasSeededDemoData,
      'ownerName': ownerName,
      'householdName': householdName,
      'remindersEnabled': remindersEnabled,
      'reminderDaysList': reminderDaysList,
      'overdueAlertsEnabled': overdueAlertsEnabled,
      'anomalyThresholdPercent': anomalyThresholdPercent,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final rawDays = json['reminderDaysList'];
    final parsedDays = rawDays is List<dynamic>
        ? rawDays.whereType<num>().map((e) => e.toInt()).toList()
        : const <int>[7, 3, 1];

    return AppSettings(
      themeMode: _parseThemeMode(json['themeMode'] as String?),
      currencySymbol: json['currencySymbol'] as String? ?? '₹',
      reminderDaysBefore: (json['reminderDaysBefore'] as num?)?.toInt() ?? 3,
      hasSeededDemoData: json['hasSeededDemoData'] as bool? ?? false,
      ownerName: json['ownerName'] as String? ?? 'Household Admin',
      householdName: json['householdName'] as String? ?? 'My Home',
      remindersEnabled: json['remindersEnabled'] as bool? ?? true,
      reminderDaysList: parsedDays.isEmpty ? const <int>[7, 3, 1] : parsedDays,
      overdueAlertsEnabled: json['overdueAlertsEnabled'] as bool? ?? true,
      anomalyThresholdPercent:
          (json['anomalyThresholdPercent'] as num?)?.toInt() ?? 30,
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
