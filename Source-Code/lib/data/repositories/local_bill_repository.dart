import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';
import '../models/bill_item.dart';
import '../models/payment_record.dart';
import 'bill_repository.dart';

/// Offline-first repository backed by [SharedPreferences] JSON strings.
class LocalBillRepository implements BillRepository {
  LocalBillRepository(this._prefs);

  static const String billsKey = 'billbox_bills_v1';
  static const String paymentsKey = 'billbox_payments_v1';
  static const String settingsKey = 'billbox_settings_v1';

  final SharedPreferences _prefs;

  @override
  Future<List<BillItem>> loadBills() async {
    final raw = _prefs.getString(billsKey);
    if (raw == null || raw.isEmpty) {
      return <BillItem>[];
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List<dynamic>) {
        return <BillItem>[];
      }
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(BillItem.fromJson)
          .toList();
    } catch (_) {
      return <BillItem>[];
    }
  }

  @override
  Future<void> saveBills(List<BillItem> bills) async {
    final payload = jsonEncode(bills.map((bill) => bill.toJson()).toList());
    await _prefs.setString(billsKey, payload);
  }

  @override
  Future<List<PaymentRecord>> loadPayments() async {
    final raw = _prefs.getString(paymentsKey);
    if (raw == null || raw.isEmpty) {
      return <PaymentRecord>[];
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List<dynamic>) {
        return <PaymentRecord>[];
      }
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(PaymentRecord.fromJson)
          .toList();
    } catch (_) {
      return <PaymentRecord>[];
    }
  }

  @override
  Future<void> savePayments(List<PaymentRecord> payments) async {
    final payload =
        jsonEncode(payments.map((record) => record.toJson()).toList());
    await _prefs.setString(paymentsKey, payload);
  }

  @override
  Future<AppSettings> loadSettings() async {
    final raw = _prefs.getString(settingsKey);
    if (raw == null || raw.isEmpty) {
      return const AppSettings();
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return const AppSettings();
      }
      return AppSettings.fromJson(decoded);
    } catch (_) {
      return const AppSettings();
    }
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    await _prefs.setString(settingsKey, jsonEncode(settings.toJson()));
  }
}
