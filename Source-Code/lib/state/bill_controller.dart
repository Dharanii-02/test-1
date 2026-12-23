import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../core/utils/formatters.dart';
import '../core/utils/id_generator.dart';
import '../data/models/bill_category.dart';
import '../data/models/bill_item.dart';
import '../data/models/payment_record.dart';
import '../data/repositories/bill_repository.dart';
import '../data/repositories/seed_data.dart';

/// Filter options for the Bills list screen.
enum BillFilter {
  all,
  unpaid,
  upcoming,
  overdue,
  paid,
}

/// Filter options for the Receipt & Warranty Vault screen.
enum VaultFilter {
  all,
  active,
  expiringSoon,
  expired,
}

/// Provider-style ChangeNotifier managing household bills and payment history offline.
class BillController extends ChangeNotifier {
  BillController(this._repository);

  final BillRepository _repository;

  List<BillItem> _bills = <BillItem>[];
  List<PaymentRecord> _payments = <PaymentRecord>[];
  bool _isLoading = false;
  String? _errorMessage;

  List<BillItem> get bills => List<BillItem>.unmodifiable(_bills);
  List<PaymentRecord> get payments =>
      List<PaymentRecord>.unmodifiable(_payments);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  /// Loads bills and payment history from local storage, optionally seeding demo data once.
  Future<void> initialize({required bool seedIfEmpty}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final loadedBills = await _repository.loadBills();
      final loadedPayments = await _repository.loadPayments();

      if (loadedBills.isEmpty && seedIfEmpty) {
        _bills = buildSeedBills();
        _payments = buildSeedPayments(_bills);
        await _repository.saveBills(_bills);
        await _repository.savePayments(_payments);
      } else {
        _bills = loadedBills;
        _payments = loadedPayments;
      }
      _sortBills();
      _sortPayments();
    } catch (error) {
      _errorMessage = 'Could not load saved bills: $error';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Reloads current bills and payment history from local storage.
  Future<void> reloadFromStorage() => initialize(seedIfEmpty: false);

  /// Adds a new bill and records a payment entry if created as already paid.
  Future<void> addBill(BillItem bill) async {
    _bills = <BillItem>[..._bills, bill];
    if (bill.isPaid) {
      _recordPaymentIfMissing(bill, paidAt: bill.paidAt ?? DateTime.now());
    }
    _sortBills();
    _sortPayments();
    await _persist();
  }

  /// Updates an existing bill matched by [BillItem.id].
  Future<void> updateBill(BillItem updated) async {
    final index = _bills.indexWhere((bill) => bill.id == updated.id);
    if (index == -1) return;
    final previous = _bills[index];
    final saved = updated.copyWith(updatedAt: DateTime.now());
    final next = List<BillItem>.from(_bills);
    next[index] = saved;
    _bills = next;

    if (!previous.isPaid && saved.isPaid) {
      _recordPaymentIfMissing(saved, paidAt: saved.paidAt ?? DateTime.now());
    }
    _sortBills();
    _sortPayments();
    await _persist();
  }

  /// Deletes a bill by [id] while preserving historical payment records.
  Future<void> deleteBill(String id) async {
    _bills = _bills.where((bill) => bill.id != id).toList();
    await _persist();
  }

  /// Marks a bill paid or unpaid; records payment history without duplicates
  /// and optionally schedules the next recurring cycle.
  Future<BillItem?> togglePaid(
    String id, {
    bool scheduleNextCycle = false,
    DateTime? paymentDate,
  }) async {
    final index = _bills.indexWhere((bill) => bill.id == id);
    if (index == -1) return null;

    final current = _bills[index];
    final now = paymentDate ?? DateTime.now();
    final markAsPaid = !current.isPaid;

    final updated = current.copyWith(
      isPaid: markAsPaid,
      paidAt: markAsPaid ? now : null,
      clearPaidAt: !markAsPaid,
      updatedAt: DateTime.now(),
    );

    final nextList = List<BillItem>.from(_bills);
    nextList[index] = updated;

    BillItem? createdNextCycle;
    if (markAsPaid) {
      _recordPaymentIfMissing(updated, paidAt: now);

      if (scheduleNextCycle) {
        final nextDue = current.recurrence.nextDueDate(current.dueDate);
        if (nextDue != null) {
          final alreadyExists = nextList.any(
            (item) =>
                !item.isPaid &&
                item.title.toLowerCase() == current.title.toLowerCase() &&
                item.vendor.toLowerCase() == current.vendor.toLowerCase() &&
                AppFormatters.dateOnly(item.dueDate) ==
                    AppFormatters.dateOnly(nextDue),
          );
          if (!alreadyExists) {
            createdNextCycle = BillItem(
              id: IdGenerator.next('bill'),
              title: current.title,
              vendor: current.vendor,
              amount: current.amount,
              billingDate: now,
              dueDate: nextDue,
              category: current.category,
              recurrence: current.recurrence,
              isPaid: false,
              notes: current.notes,
              createdAt: now,
              updatedAt: now,
            );
            nextList.add(createdNextCycle);
          }
        }
      }
    }

    _bills = nextList;
    _sortBills();
    _sortPayments();
    await _persist();
    return createdNextCycle;
  }

  /// Replaces current data with fresh sample household bills and payment history.
  Future<void> reseedDemoData() async {
    _bills = buildSeedBills();
    _payments = buildSeedPayments(_bills);
    _sortBills();
    _sortPayments();
    await _persist();
  }

  /// Clears all locally stored bills and payment history.
  Future<void> clearAllBills() async {
    _bills = <BillItem>[];
    _payments = <PaymentRecord>[];
    await _persist();
  }

  BillItem? findById(String id) {
    for (final bill in _bills) {
      if (bill.id == id) return bill;
    }
    return null;
  }

  /// Returns payment history entries belonging to [billId], newest first.
  List<PaymentRecord> paymentsForBill(String billId) {
    return _payments.where((record) => record.billId == billId).toList();
  }

  List<BillItem> filterBills({
    BillFilter filter = BillFilter.all,
    BillCategory? category,
    String query = '',
    DateTime? reference,
  }) {
    final normalizedQuery = query.trim().toLowerCase();
    return _bills.where((bill) {
      final status = bill.status(reference: reference);
      final matchesFilter = switch (filter) {
        BillFilter.all => true,
        BillFilter.unpaid => !bill.isPaid,
        BillFilter.upcoming => status == BillStatus.upcoming,
        BillFilter.overdue => status == BillStatus.overdue,
        BillFilter.paid => status == BillStatus.paid,
      };
      if (!matchesFilter) return false;

      if (category != null && bill.category != category) {
        return false;
      }

      if (normalizedQuery.isNotEmpty) {
        final hay =
            '${bill.title} ${bill.vendor} ${bill.category.label} ${bill.notes} ${bill.receiptRef ?? ''}'
                .toLowerCase();
        return hay.contains(normalizedQuery);
      }

      return true;
    }).toList();
  }

  List<BillItem> filterVaultItems({
    VaultFilter filter = VaultFilter.all,
    String query = '',
    DateTime? reference,
  }) {
    final normalizedQuery = query.trim().toLowerCase();
    final items = _bills.where((bill) {
      if (!bill.hasVaultEntry) return false;
      final wStatus = bill.warrantyStatus(reference: reference);
      final matchesFilter = switch (filter) {
        VaultFilter.all => true,
        VaultFilter.active => wStatus == WarrantyStatus.active,
        VaultFilter.expiringSoon => wStatus == WarrantyStatus.expiringSoon,
        VaultFilter.expired => wStatus == WarrantyStatus.expired,
      };
      if (!matchesFilter) return false;

      if (normalizedQuery.isNotEmpty) {
        final hay =
            '${bill.title} ${bill.vendor} ${bill.receiptRef ?? ''} ${bill.category.label}'
                .toLowerCase();
        return hay.contains(normalizedQuery);
      }
      return true;
    }).toList();

    items.sort((a, b) {
      final aDate = a.warrantyEndDate;
      final bDate = b.warrantyEndDate;
      if (aDate != null && bDate != null) return aDate.compareTo(bDate);
      if (aDate != null) return -1;
      if (bDate != null) return 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });
    return items;
  }

  List<BillItem> overdueBills({DateTime? reference}) =>
      filterBills(filter: BillFilter.overdue, reference: reference);

  List<BillItem> upcomingBills({DateTime? reference}) =>
      filterBills(filter: BillFilter.upcoming, reference: reference);

  List<BillItem> unpaidBills({DateTime? reference}) =>
      filterBills(filter: BillFilter.unpaid, reference: reference);

  List<BillItem> paidBills({DateTime? reference}) =>
      filterBills(filter: BillFilter.paid, reference: reference);

  /// Bills whose due date falls in the same calendar month as [reference].
  List<BillItem> monthlyBills({DateTime? reference}) {
    final target = reference ?? DateTime.now();
    return _bills
        .where(
          (bill) =>
              bill.dueDate.year == target.year &&
              bill.dueDate.month == target.month,
        )
        .toList();
  }

  double monthlyTotalAmount({DateTime? reference}) => monthlyBills(
        reference: reference,
      ).fold<double>(0, (sum, bill) => sum + bill.amount);

  double monthlyPaidAmount({DateTime? reference}) => monthlyBills(
        reference: reference,
      )
          .where((bill) => bill.isPaid)
          .fold<double>(0, (sum, bill) => sum + bill.amount);

  double monthlyPendingAmount({DateTime? reference}) => monthlyBills(
        reference: reference,
      )
          .where((bill) => !bill.isPaid)
          .fold<double>(0, (sum, bill) => sum + bill.amount);

  double get totalAmount =>
      _bills.fold<double>(0, (sum, bill) => sum + bill.amount);

  double get totalPaidAmount => _bills
      .where((bill) => bill.isPaid)
      .fold<double>(0, (sum, bill) => sum + bill.amount);

  double get totalPendingAmount => _bills
      .where((bill) => !bill.isPaid)
      .fold<double>(0, (sum, bill) => sum + bill.amount);

  double totalOverdueAmount({DateTime? reference}) => overdueBills(
        reference: reference,
      ).fold<double>(0, (sum, bill) => sum + bill.amount);

  double get totalPaymentHistoryAmount =>
      _payments.fold<double>(0, (sum, record) => sum + record.amount);

  double get paidProgress {
    if (totalAmount <= 0) return 0;
    return (totalPaidAmount / totalAmount).clamp(0.0, 1.0);
  }

  /// Totals grouped by category sorted highest spend first.
  List<MapEntry<BillCategory, double>> get categoryTotals {
    final map = <BillCategory, double>{};
    for (final bill in _bills) {
      map[bill.category] = (map[bill.category] ?? 0) + bill.amount;
    }
    final entries = map.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries;
  }

  /// Recurring bills that are currently unpaid and due soonest.
  List<BillItem> get upcomingRenewals {
    final renewals = _bills
        .where((bill) => !bill.isPaid && bill.recurrence != Recurrence.none)
        .toList();
    renewals.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return renewals;
  }

  int expiringWarrantyCount({DateTime? reference}) => _bills
      .where(
        (bill) =>
            bill.warrantyStatus(reference: reference) ==
            WarrantyStatus.expiringSoon,
      )
      .length;

  /// Pretty-printed JSON backup of all saved bills and payment history.
  String exportJsonBackup() {
    const encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(<String, dynamic>{
      'app': 'BillBox',
      'exportedAt': DateTime.now().toIso8601String(),
      'billCount': _bills.length,
      'paymentCount': _payments.length,
      'bills': _bills.map((bill) => bill.toJson()).toList(),
      'payments': _payments.map((record) => record.toJson()).toList(),
    });
  }

  void _recordPaymentIfMissing(BillItem bill, {required DateTime paidAt}) {
    final candidate = PaymentRecord(
      id: IdGenerator.next('pay'),
      billId: bill.id,
      billTitle: bill.title,
      vendor: bill.vendor,
      category: bill.category,
      amount: bill.amount,
      paidAt: paidAt,
      dueDate: bill.dueDate,
      note: bill.notes,
    );
    final exists = _payments.any(
      (existing) => existing.cycleKey == candidate.cycleKey,
    );
    if (!exists) {
      _payments = <PaymentRecord>[candidate, ..._payments];
    }
  }

  void _sortBills() {
    _bills.sort((a, b) {
      if (a.isPaid != b.isPaid) {
        return a.isPaid ? 1 : -1;
      }
      return a.dueDate.compareTo(b.dueDate);
    });
  }

  void _sortPayments() {
    _payments.sort((a, b) => b.paidAt.compareTo(a.paidAt));
  }

  Future<void> _persist() async {
    _errorMessage = null;
    try {
      await _repository.saveBills(_bills);
      await _repository.savePayments(_payments);
    } catch (error) {
      _errorMessage = 'Failed to save changes locally: $error';
    }
    notifyListeners();
  }
}
