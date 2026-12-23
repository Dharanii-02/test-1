import '../../core/utils/formatters.dart';
import 'bill_category.dart';

/// Immutable representation of a household bill, receipt, or warranty record.
class BillItem {
  const BillItem({
    required this.id,
    required this.title,
    required this.vendor,
    required this.amount,
    required this.dueDate,
    required this.category,
    required this.recurrence,
    required this.isPaid,
    required this.createdAt,
    required this.updatedAt,
    this.billingDate,
    this.paidAt,
    this.warrantyEndDate,
    this.receiptRef,
    this.receiptMimeType,
    this.notes = '',
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String vendor;
  final double amount;
  final DateTime? billingDate;
  final DateTime dueDate;
  final BillCategory category;
  final Recurrence recurrence;
  final bool isPaid;
  final DateTime? paidAt;
  final DateTime? warrantyEndDate;
  final String? receiptRef;
  /// Optional MIME hint (e.g., `application/pdf`, `image/jpeg`) preparing for file attachments.
  final String? receiptMimeType;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  BillStatus status({DateTime? reference}) {
    if (isPaid) return BillStatus.paid;
    final today = AppFormatters.dateOnly(reference ?? DateTime.now());
    final due = AppFormatters.dateOnly(dueDate);
    return due.isBefore(today) ? BillStatus.overdue : BillStatus.upcoming;
  }

  bool isOverdue({DateTime? reference}) =>
      status(reference: reference) == BillStatus.overdue;

  int? warrantyDaysRemaining({DateTime? reference}) {
    final endDate = warrantyEndDate;
    if (endDate == null) return null;
    final today = AppFormatters.dateOnly(reference ?? DateTime.now());
    final end = AppFormatters.dateOnly(endDate);
    return end.difference(today).inDays;
  }

  WarrantyStatus warrantyStatus({
    DateTime? reference,
    int expiringThresholdDays = 45,
  }) {
    final diff = warrantyDaysRemaining(reference: reference);
    if (diff == null) return WarrantyStatus.none;
    if (diff < 0) return WarrantyStatus.expired;
    if (diff <= expiringThresholdDays) return WarrantyStatus.expiringSoon;
    return WarrantyStatus.active;
  }

  bool get hasReceiptAttachment =>
      receiptRef != null && receiptRef!.trim().isNotEmpty;

  bool get hasVaultEntry => warrantyEndDate != null || hasReceiptAttachment;

  String get receiptAttachmentKind {
    final mime = (receiptMimeType ?? '').toLowerCase();
    final ref = (receiptRef ?? '').toLowerCase();
    if (mime.contains('pdf') || ref.endsWith('.pdf')) return 'PDF Document';
    if (mime.startsWith('image/') ||
        ref.endsWith('.jpg') ||
        ref.endsWith('.jpeg') ||
        ref.endsWith('.png') ||
        ref.endsWith('.webp')) {
      return 'Image Receipt';
    }
    return hasReceiptAttachment ? 'Local Reference' : 'None';
  }

  BillItem copyWith({
    String? id,
    String? title,
    String? vendor,
    double? amount,
    DateTime? billingDate,
    bool clearBillingDate = false,
    DateTime? dueDate,
    BillCategory? category,
    Recurrence? recurrence,
    bool? isPaid,
    DateTime? paidAt,
    bool clearPaidAt = false,
    DateTime? warrantyEndDate,
    bool clearWarrantyEndDate = false,
    String? receiptRef,
    bool clearReceiptRef = false,
    String? receiptMimeType,
    bool clearReceiptMimeType = false,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BillItem(
      id: id ?? this.id,
      title: title ?? this.title,
      vendor: vendor ?? this.vendor,
      amount: amount ?? this.amount,
      billingDate: clearBillingDate ? null : (billingDate ?? this.billingDate),
      dueDate: dueDate ?? this.dueDate,
      category: category ?? this.category,
      recurrence: recurrence ?? this.recurrence,
      isPaid: isPaid ?? this.isPaid,
      paidAt: clearPaidAt ? null : (paidAt ?? this.paidAt),
      warrantyEndDate: clearWarrantyEndDate
          ? null
          : (warrantyEndDate ?? this.warrantyEndDate),
      receiptRef: clearReceiptRef ? null : (receiptRef ?? this.receiptRef),
      receiptMimeType: clearReceiptMimeType
          ? null
          : (receiptMimeType ?? this.receiptMimeType),
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'vendor': vendor,
      'amount': amount,
      'billingDate': billingDate?.toIso8601String(),
      'dueDate': dueDate.toIso8601String(),
      'category': category.name,
      'recurrence': recurrence.name,
      'isPaid': isPaid,
      'paidAt': paidAt?.toIso8601String(),
      'warrantyEndDate': warrantyEndDate?.toIso8601String(),
      'receiptRef': receiptRef,
      'receiptMimeType': receiptMimeType,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory BillItem.fromJson(Map<String, dynamic> json) {
    final now = DateTime.now();
    return BillItem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      vendor: json['vendor'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      billingDate: _parseDate(json['billingDate']),
      dueDate: _parseDate(json['dueDate']) ?? now,
      category: BillCategory.fromKey(json['category'] as String?),
      recurrence: Recurrence.fromKey(json['recurrence'] as String?),
      isPaid: json['isPaid'] as bool? ?? false,
      paidAt: _parseDate(json['paidAt']),
      warrantyEndDate: _parseDate(json['warrantyEndDate']),
      receiptRef: json['receiptRef'] as String?,
      receiptMimeType: json['receiptMimeType'] as String?,
      notes: json['notes'] as String? ?? '',
      createdAt: _parseDate(json['createdAt']) ?? now,
      updatedAt: _parseDate(json['updatedAt']) ?? now,
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value);
    }
    return null;
  }
}
