import '../../data/models/app_settings.dart';
import '../../data/models/bill_item.dart';
import '../utils/formatters.dart';

enum ReminderSeverity {
  overdue,
  urgent, // 1 day or today
  soon, // 3 days
  upcoming, // 7 days
}

/// Scheduled local notification preview item generated from bill due dates.
class BillReminder {
  const BillReminder({
    required this.bill,
    required this.daysUntilDue,
    required this.severity,
    required this.title,
    required this.message,
  });

  final BillItem bill;
  final int daysUntilDue;
  final ReminderSeverity severity;
  final String title;
  final String message;
}

/// Pure-Dart smart reminder engine computing 7/3/1-day and overdue alerts.
///
/// Designed as a platform-agnostic scheduler so `flutter_local_notifications`
/// or WorkManager can bind directly to [buildReminders] on Android builds.
abstract final class ReminderService {
  static const List<int> supportedLeadDays = <int>[7, 3, 1];

  static List<BillReminder> buildReminders(
    List<BillItem> bills,
    AppSettings settings, {
    DateTime? reference,
  }) {
    if (!settings.remindersEnabled) return <BillReminder>[];

    final today = AppFormatters.dateOnly(reference ?? DateTime.now());
    final activeLeads = settings.reminderDaysList.toSet();
    final reminders = <BillReminder>[];

    for (final bill in bills) {
      if (bill.isPaid) continue;
      final due = AppFormatters.dateOnly(bill.dueDate);
      final diff = due.difference(today).inDays;

      if (diff < 0 && settings.overdueAlertsEnabled) {
        final daysLate = diff.abs();
        reminders.add(
          BillReminder(
            bill: bill,
            daysUntilDue: diff,
            severity: ReminderSeverity.overdue,
            title: 'Overdue: ${bill.title}',
            message:
                '${bill.vendor} bill of ${AppFormatters.currency(bill.amount, currencySymbol: settings.currencySymbol)} is $daysLate day${daysLate == 1 ? '' : 's'} overdue.',
          ),
        );
        continue;
      }

      if (diff >= 0 && _matchesLeadWindow(diff, activeLeads)) {
        final severity = diff <= 1
            ? ReminderSeverity.urgent
            : diff <= 3
                ? ReminderSeverity.soon
                : ReminderSeverity.upcoming;
        final label = diff == 0
            ? 'due today'
            : diff == 1
                ? 'due tomorrow'
                : 'due in $diff days';
        reminders.add(
          BillReminder(
            bill: bill,
            daysUntilDue: diff,
            severity: severity,
            title: 'Reminder: ${bill.title}',
            message:
                '${bill.vendor} • ${AppFormatters.currency(bill.amount, currencySymbol: settings.currencySymbol)} is $label.',
          ),
        );
      }
    }

    reminders.sort((a, b) => a.daysUntilDue.compareTo(b.daysUntilDue));
    return reminders;
  }

  static bool _matchesLeadWindow(int diff, Set<int> activeLeads) {
    if (diff == 0) return true;
    for (final lead in activeLeads) {
      if (diff <= lead) return true;
    }
    return false;
  }
}
