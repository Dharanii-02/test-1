import '../../data/models/bill_category.dart';
import '../../data/models/bill_item.dart';
import '../utils/formatters.dart';

/// Monthly aggregate bucket for month-wise spending comparison charts.
class MonthlySpendPoint {
  const MonthlySpendPoint({
    required this.year,
    required this.month,
    required this.label,
    required this.total,
    required this.paid,
    required this.pending,
    required this.billCount,
  });

  final int year;
  final int month;
  final String label;
  final double total;
  final double paid;
  final double pending;
  final int billCount;
}

/// Flag raised when a bill appears unusually high compared with past bills.
class HighBillAnomaly {
  const HighBillAnomaly({
    required this.bill,
    required this.baselineAverage,
    required this.percentAboveBaseline,
  });

  final BillItem bill;
  final double baselineAverage;
  final int percentAboveBaseline;
}

/// Yearly household expense rollup.
class YearlySpendSummary {
  const YearlySpendSummary({
    required this.year,
    required this.total,
    required this.paid,
    required this.pending,
    required this.billCount,
  });

  final int year;
  final double total;
  final double paid;
  final double pending;
  final int billCount;
}

/// Pure-Dart analytics engine for monthly/yearly summaries and anomaly flags.
abstract final class AnalyticsService {
  /// Returns spend totals for the last [monthsBack] months ending at [reference].
  static List<MonthlySpendPoint> monthlySeries(
    List<BillItem> bills, {
    int monthsBack = 6,
    DateTime? reference,
  }) {
    final anchor = reference ?? DateTime.now();
    final points = <MonthlySpendPoint>[];

    for (var i = monthsBack - 1; i >= 0; i--) {
      final bucketDate = DateTime(anchor.year, anchor.month - i, 1);
      final inMonth = bills.where(
        (b) =>
            b.dueDate.year == bucketDate.year &&
            b.dueDate.month == bucketDate.month,
      );
      final total = inMonth.fold<double>(0, (sum, b) => sum + b.amount);
      final paid = inMonth
          .where((b) => b.isPaid)
          .fold<double>(0, (sum, b) => sum + b.amount);

      points.add(
        MonthlySpendPoint(
          year: bucketDate.year,
          month: bucketDate.month,
          label: AppFormatters.monthYear(bucketDate).split(' ').first,
          total: total,
          paid: paid,
          pending: total - paid,
          billCount: inMonth.length,
        ),
      );
    }
    return points;
  }

  /// Summarizes total, paid, and pending spend for [year].
  static YearlySpendSummary yearlySummary(
    List<BillItem> bills, {
    int? year,
  }) {
    final targetYear = year ?? DateTime.now().year;
    final inYear = bills.where((b) => b.dueDate.year == targetYear).toList();
    final total = inYear.fold<double>(0, (sum, b) => sum + b.amount);
    final paid = inYear
        .where((b) => b.isPaid)
        .fold<double>(0, (sum, b) => sum + b.amount);

    return YearlySpendSummary(
      year: targetYear,
      total: total,
      paid: paid,
      pending: total - paid,
      billCount: inYear.length,
    );
  }

  /// Returns the single highest-spending category, or `null` when empty.
  static MapEntry<BillCategory, double>? highestCategory(List<BillItem> bills) {
    if (bills.isEmpty) return null;
    final map = <BillCategory, double>{};
    for (final bill in bills) {
      map[bill.category] = (map[bill.category] ?? 0) + bill.amount;
    }
    final sorted = map.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted.first;
  }

  /// Flags bills that exceed the average of other bills in the same category
  /// by at least [thresholdPercent] (e.g., 30%).
  static List<HighBillAnomaly> detectHighBills(
    List<BillItem> bills, {
    int thresholdPercent = 30,
  }) {
    final byCategory = <BillCategory, List<BillItem>>{};
    for (final bill in bills) {
      byCategory.putIfAbsent(bill.category, () => <BillItem>[]).add(bill);
    }

    final anomalies = <HighBillAnomaly>[];
    for (final entry in byCategory.entries) {
      final group = entry.value;
      if (group.length < 2) continue;

      for (final bill in group) {
        final peers = group.where((other) => other.id != bill.id).toList();
        if (peers.isEmpty) continue;
        final avg = peers.fold<double>(0, (s, p) => s + p.amount) / peers.length;
        if (avg <= 0) continue;
        final pctAbove = ((bill.amount - avg) / avg) * 100;
        if (pctAbove >= thresholdPercent) {
          anomalies.add(
            HighBillAnomaly(
              bill: bill,
              baselineAverage: avg,
              percentAboveBaseline: pctAbove.round(),
            ),
          );
        }
      }
    }

    anomalies.sort(
      (a, b) => b.percentAboveBaseline.compareTo(a.percentAboveBaseline),
    );
    return anomalies;
  }
}
