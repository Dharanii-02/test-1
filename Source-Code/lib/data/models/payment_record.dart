import '../../core/utils/formatters.dart';
import 'bill_category.dart';

/// Offline record of a settled bill payment maintained in payment history.
class PaymentRecord {
  const PaymentRecord({
    required this.id,
    required this.billId,
    required this.billTitle,
    required this.vendor,
    required this.category,
    required this.amount,
    required this.paidAt,
    required this.dueDate,
    this.note = '',
  });

  final String id;
  final String billId;
  final String billTitle;
  final String vendor;
  final BillCategory category;
  final double amount;
  final DateTime paidAt;
  final DateTime dueDate;
  final String note;

  /// Canonical key preventing duplicate payment entries for the same bill cycle.
  String get cycleKey {
    final due = AppFormatters.dateOnly(dueDate);
    final month = due.month.toString().padLeft(2, '0');
    final day = due.day.toString().padLeft(2, '0');
    return '${billId}_${due.year}-$month-$day';
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'billId': billId,
      'billTitle': billTitle,
      'vendor': vendor,
      'category': category.name,
      'amount': amount,
      'paidAt': paidAt.toIso8601String(),
      'dueDate': dueDate.toIso8601String(),
      'note': note,
    };
  }

  factory PaymentRecord.fromJson(Map<String, dynamic> json) {
    final now = DateTime.now();
    return PaymentRecord(
      id: json['id'] as String? ?? '',
      billId: json['billId'] as String? ?? '',
      billTitle: json['billTitle'] as String? ?? '',
      vendor: json['vendor'] as String? ?? '',
      category: BillCategory.fromKey(json['category'] as String?),
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      paidAt: _parseDate(json['paidAt']) ?? now,
      dueDate: _parseDate(json['dueDate']) ?? now,
      note: json['note'] as String? ?? '',
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value);
    }
    return null;
  }
}
