import 'package:flutter/material.dart';

/// Household bill categories supported by BillBox.
enum BillCategory {
  electricity,
  water,
  gas,
  broadband,
  dth,
  propertyTax,
  other;

  String get label {
    switch (this) {
      case BillCategory.electricity:
        return 'Electricity';
      case BillCategory.water:
        return 'Water';
      case BillCategory.gas:
        return 'Gas';
      case BillCategory.broadband:
        return 'Broadband';
      case BillCategory.dth:
        return 'DTH';
      case BillCategory.propertyTax:
        return 'Property Tax';
      case BillCategory.other:
        return 'Other';
    }
  }

  IconData get icon {
    switch (this) {
      case BillCategory.electricity:
        return Icons.bolt_rounded;
      case BillCategory.water:
        return Icons.water_drop_rounded;
      case BillCategory.gas:
        return Icons.local_fire_department_rounded;
      case BillCategory.broadband:
        return Icons.wifi_rounded;
      case BillCategory.dth:
        return Icons.tv_rounded;
      case BillCategory.propertyTax:
        return Icons.home_work_rounded;
      case BillCategory.other:
        return Icons.receipt_long_rounded;
    }
  }

  Color get color {
    switch (this) {
      case BillCategory.electricity:
        return const Color(0xFFD97706);
      case BillCategory.water:
        return const Color(0xFF0284C7);
      case BillCategory.gas:
        return const Color(0xFFEA580C);
      case BillCategory.broadband:
        return const Color(0xFF4F46E5);
      case BillCategory.dth:
        return const Color(0xFF7C3AED);
      case BillCategory.propertyTax:
        return const Color(0xFF0F766E);
      case BillCategory.other:
        return const Color(0xFF475569);
    }
  }

  static BillCategory fromKey(String? raw) {
    for (final value in BillCategory.values) {
      if (value.name == raw) return value;
    }
    return BillCategory.other;
  }
}

/// Billing cycle recurrence options.
enum Recurrence {
  none,
  weekly,
  monthly,
  quarterly,
  yearly;

  String get label {
    switch (this) {
      case Recurrence.none:
        return 'One-time';
      case Recurrence.weekly:
        return 'Weekly';
      case Recurrence.monthly:
        return 'Monthly';
      case Recurrence.quarterly:
        return 'Quarterly';
      case Recurrence.yearly:
        return 'Yearly';
    }
  }

  /// Computes the next due date from [current], returning `null` for one-time bills.
  DateTime? nextDueDate(DateTime current) {
    switch (this) {
      case Recurrence.none:
        return null;
      case Recurrence.weekly:
        return DateTime(current.year, current.month, current.day + 7);
      case Recurrence.monthly:
        return _addMonths(current, 1);
      case Recurrence.quarterly:
        return _addMonths(current, 3);
      case Recurrence.yearly:
        return _addMonths(current, 12);
    }
  }

  static DateTime _addMonths(DateTime date, int monthsToAdd) {
    final totalMonths = (date.year * 12) + (date.month - 1) + monthsToAdd;
    final newYear = totalMonths ~/ 12;
    final newMonth = (totalMonths % 12) + 1;
    final maxDay = DateTime(newYear, newMonth + 1, 0).day;
    final clampedDay = date.day > maxDay ? maxDay : date.day;
    return DateTime(newYear, newMonth, clampedDay);
  }

  static Recurrence fromKey(String? raw) {
    for (final value in Recurrence.values) {
      if (value.name == raw) return value;
    }
    return Recurrence.monthly;
  }
}

/// Derived payment status for a bill.
enum BillStatus {
  paid,
  upcoming,
  overdue,
}

/// Derived warranty state for vault items.
enum WarrantyStatus {
  active,
  expiringSoon,
  expired,
  none,
}
