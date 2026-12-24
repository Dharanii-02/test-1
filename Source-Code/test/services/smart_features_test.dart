import 'package:billbox/core/services/analytics_service.dart';
import 'package:billbox/core/services/bill_scanner_service.dart';
import 'package:billbox/core/services/reminder_service.dart';
import 'package:billbox/data/models/app_settings.dart';
import 'package:billbox/data/models/bill_category.dart';
import 'package:billbox/data/models/bill_item.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final ref = DateTime(2026, 12, 23);

  BillItem makeBill({
    required String id,
    required String title,
    required double amount,
    required DateTime dueDate,
    BillCategory category = BillCategory.electricity,
    bool isPaid = false,
  }) {
    return BillItem(
      id: id,
      title: title,
      vendor: 'BESCOM',
      amount: amount,
      dueDate: dueDate,
      category: category,
      recurrence: Recurrence.monthly,
      isPaid: isPaid,
      createdAt: ref,
      updatedAt: ref,
    );
  }

  group('ReminderService', () {
    test('creates overdue and 7/3/1-day reminders and skips paid bills', () {
      const settings = AppSettings(
        remindersEnabled: true,
        reminderDaysList: <int>[7, 3, 1],
        overdueAlertsEnabled: true,
      );
      final bills = <BillItem>[
        makeBill(id: '1', title: 'Overdue Elec', amount: 2400, dueDate: DateTime(2026, 12, 20)),
        makeBill(id: '2', title: 'Tomorrow Net', amount: 999, dueDate: DateTime(2026, 12, 24)),
        makeBill(id: '3', title: 'Six Days Gas', amount: 650, dueDate: DateTime(2026, 12, 29)),
        makeBill(id: '4', title: 'Far Tax', amount: 14000, dueDate: DateTime(2027, 1, 20)),
        makeBill(id: '5', title: 'Paid Water', amount: 420, dueDate: DateTime(2026, 12, 20), isPaid: true),
      ];

      final reminders = ReminderService.buildReminders(
        bills,
        settings,
        reference: ref,
      );

      expect(reminders.length, 3);
      expect(reminders.first.severity, ReminderSeverity.overdue);
      expect(reminders[1].severity, ReminderSeverity.urgent);
      expect(reminders[2].severity, ReminderSeverity.upcoming);
    });
  });

  group('BillScannerService', () {
    test('extracts provider, amount, due date, and category from OCR text', () {
      final draft = BillScannerService.parseExtractedText(
        'BESCOM Electricity Invoice\nTotal Amount Due: ₹2,890.50\nDue Date: 28/12/2026',
        fileName: 'bescom-bill.jpg',
        mimeType: 'image/jpeg',
      );

      expect(draft.vendor, 'BESCOM');
      expect(draft.amount, 2890.50);
      expect(draft.dueDate, DateTime(2026, 12, 28));
      expect(draft.category, BillCategory.electricity);
      expect(draft.confidence, 1.0);
    });
  });

  group('AnalyticsService', () {
    test('computes yearly summary, highest category, and flags high bills', () {
      final bills = <BillItem>[
        makeBill(id: 'e1', title: 'Elec Nov', amount: 1800, dueDate: DateTime(2026, 11, 20), isPaid: true),
        makeBill(id: 'e2', title: 'Elec Dec', amount: 3600, dueDate: DateTime(2026, 12, 20)),
        makeBill(id: 'w1', title: 'Water', amount: 400, dueDate: DateTime(2026, 12, 15), category: BillCategory.water, isPaid: true),
      ];

      final yearly = AnalyticsService.yearlySummary(bills, year: 2026);
      expect(yearly.total, 5800);
      expect(yearly.paid, 2200);
      expect(yearly.pending, 3600);

      final highest = AnalyticsService.highestCategory(bills);
      expect(highest?.key, BillCategory.electricity);

      final anomalies = AnalyticsService.detectHighBills(bills, thresholdPercent: 30);
      expect(anomalies.length, 1);
      expect(anomalies.first.bill.id, 'e2');
      expect(anomalies.first.percentAboveBaseline, 100);
    });
  });
}
