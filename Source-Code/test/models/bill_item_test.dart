import 'package:billbox/core/utils/formatters.dart';
import 'package:billbox/data/models/bill_category.dart';
import 'package:billbox/data/models/bill_item.dart';
import 'package:billbox/data/models/payment_record.dart';
import 'package:billbox/data/repositories/local_bill_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('BillItem', () {
    final reference = DateTime(2026, 12, 23);

    BillItem makeBill({
      DateTime? dueDate,
      bool isPaid = false,
      DateTime? warrantyEndDate,
      String? receiptRef = 'BESCOM-DEC.pdf',
      String? receiptMimeType,
      Recurrence recurrence = Recurrence.monthly,
    }) {
      return BillItem(
        id: 'b1',
        title: 'Electricity Bill',
        vendor: 'BESCOM',
        amount: 2480,
        billingDate: DateTime(2026, 12, 1),
        dueDate: dueDate ?? DateTime(2026, 12, 26),
        category: BillCategory.electricity,
        recurrence: recurrence,
        isPaid: isPaid,
        warrantyEndDate: warrantyEndDate,
        receiptRef: receiptRef,
        receiptMimeType: receiptMimeType,
        notes: 'Unit reading 412',
        createdAt: DateTime(2026, 12, 1),
        updatedAt: DateTime(2026, 12, 1),
      );
    }

    test('serializes to and from JSON accurately including receipt metadata', () {
      final original = makeBill(
        warrantyEndDate: DateTime(2027, 6, 1),
        receiptMimeType: 'application/pdf',
      );
      final restored = BillItem.fromJson(original.toJson());

      expect(restored.id, original.id);
      expect(restored.title, original.title);
      expect(restored.vendor, original.vendor);
      expect(restored.amount, original.amount);
      expect(restored.category, BillCategory.electricity);
      expect(restored.recurrence, Recurrence.monthly);
      expect(restored.warrantyEndDate, DateTime(2027, 6, 1));
      expect(restored.receiptRef, 'BESCOM-DEC.pdf');
      expect(restored.receiptMimeType, 'application/pdf');
      expect(restored.receiptAttachmentKind, 'PDF Document');
    });

    test('detects image and PDF receipt attachment kinds', () {
      expect(makeBill(receiptRef: 'bill.pdf').receiptAttachmentKind, 'PDF Document');
      expect(makeBill(receiptRef: 'receipt.jpg').receiptAttachmentKind, 'Image Receipt');
      expect(makeBill(receiptRef: 'invoice-note').receiptAttachmentKind, 'Local Reference');
      expect(makeBill(receiptRef: null).receiptAttachmentKind, 'None');
    });

    test('computes paid, upcoming, and overdue statuses', () {
      expect(
        makeBill(dueDate: DateTime(2026, 12, 20), isPaid: false)
            .status(reference: reference),
        BillStatus.overdue,
      );
      expect(
        makeBill(dueDate: DateTime(2026, 12, 23), isPaid: false)
            .status(reference: reference),
        BillStatus.upcoming,
      );
      expect(
        makeBill(dueDate: DateTime(2026, 12, 20), isPaid: true)
            .status(reference: reference),
        BillStatus.paid,
      );
    });

    test('computes warranty status thresholds and exact remaining days', () {
      final expired = makeBill(warrantyEndDate: DateTime(2026, 12, 10));
      final expiring = makeBill(warrantyEndDate: DateTime(2027, 1, 15));
      final active = makeBill(warrantyEndDate: DateTime(2027, 10, 1));

      expect(expired.warrantyStatus(reference: reference), WarrantyStatus.expired);
      expect(expired.warrantyDaysRemaining(reference: reference), -13);
      expect(expiring.warrantyStatus(reference: reference), WarrantyStatus.expiringSoon);
      expect(expiring.warrantyDaysRemaining(reference: reference), 23);
      expect(active.warrantyStatus(reference: reference), WarrantyStatus.active);
      expect(makeBill().warrantyStatus(reference: reference), WarrantyStatus.none);
    });

    test('computes next due date for weekly, monthly, quarterly, yearly', () {
      expect(
        Recurrence.weekly.nextDueDate(DateTime(2026, 12, 23)),
        DateTime(2026, 12, 30),
      );
      expect(
        Recurrence.monthly.nextDueDate(DateTime(2026, 1, 31)),
        DateTime(2026, 2, 28),
      );
      expect(
        Recurrence.quarterly.nextDueDate(DateTime(2026, 1, 15)),
        DateTime(2026, 4, 15),
      );
      expect(
        Recurrence.yearly.nextDueDate(DateTime(2026, 12, 23)),
        DateTime(2027, 12, 23),
      );
      expect(Recurrence.none.nextDueDate(DateTime(2026, 12, 23)), isNull);
    });
  });

  group('PaymentRecord & LocalBillRepository', () {
    test('generates stable cycleKey and persists across reopened instance',
        () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final repo = LocalBillRepository(prefs);

      final bill = BillItem(
        id: 'b_persist',
        title: 'Water Bill',
        vendor: 'BWSSB',
        amount: 420,
        dueDate: DateTime(2026, 12, 25),
        category: BillCategory.water,
        recurrence: Recurrence.monthly,
        isPaid: true,
        paidAt: DateTime(2026, 12, 20),
        createdAt: DateTime(2026, 12, 1),
        updatedAt: DateTime(2026, 12, 20),
      );
      final payment = PaymentRecord(
        id: 'p_1',
        billId: bill.id,
        billTitle: bill.title,
        vendor: bill.vendor,
        category: bill.category,
        amount: bill.amount,
        paidAt: DateTime(2026, 12, 20),
        dueDate: bill.dueDate,
      );

      expect(payment.cycleKey, 'b_persist_2026-12-25');

      await repo.saveBills(<BillItem>[bill]);
      await repo.savePayments(<PaymentRecord>[payment]);

      // Simulate app restart with a fresh repository handle on the same store.
      final reopenedPrefs = await SharedPreferences.getInstance();
      final reopenedRepo = LocalBillRepository(reopenedPrefs);
      final loadedBills = await reopenedRepo.loadBills();
      final loadedPayments = await reopenedRepo.loadPayments();

      expect(loadedBills.length, 1);
      expect(loadedBills.first.title, 'Water Bill');
      expect(loadedPayments.length, 1);
      expect(loadedPayments.first.cycleKey, payment.cycleKey);
    });
  });

  group('AppFormatters', () {
    test('formats INR currency with Indian digit grouping', () {
      expect(AppFormatters.currency(999), '₹999');
      expect(AppFormatters.currency(14800), '₹14,800');
      expect(AppFormatters.currency(124500), '₹1,24,500');
      expect(AppFormatters.currency(124500, currencySymbol: '\$'), '\$124,500');
    });

    test('formats warranty countdown with exact remaining days', () {
      final ref = DateTime(2026, 12, 23);
      expect(
        AppFormatters.warrantyCountdown(DateTime(2026, 12, 23), reference: ref),
        'Expires today',
      );
      expect(
        AppFormatters.warrantyCountdown(DateTime(2026, 12, 24), reference: ref),
        '1 day remaining',
      );
      expect(
        AppFormatters.warrantyCountdown(DateTime(2027, 1, 22), reference: ref),
        '30 days remaining',
      );
      expect(
        AppFormatters.warrantyCountdown(DateTime(2026, 12, 20), reference: ref),
        'Expired 3 days ago',
      );
    });
  });
}
