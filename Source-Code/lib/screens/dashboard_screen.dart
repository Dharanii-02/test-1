import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

import '../core/services/reminder_service.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../data/models/bill_category.dart';
import '../data/models/bill_item.dart';
import '../state/bill_controller.dart';
import '../state/settings_controller.dart';
import '../widgets/bill_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/summary_metric_card.dart';

/// Home overview screen showing pending totals, paid progress, overdue alerts, and upcoming bills.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.billController,
    required this.settingsController,
    required this.onAddBill,
    required this.onOpenBill,
    required this.onViewAllBills,
    required this.onOpenVault,
  });

  final BillController billController;
  final SettingsController settingsController;
  final VoidCallback onAddBill;
  final ValueChanged<BillItem> onOpenBill;
  final VoidCallback onViewAllBills;
  final VoidCallback onOpenVault;

  Future<void> _handleTogglePaid(BuildContext context, BillItem bill) async {
    final createdNext = await billController.togglePaid(
      bill.id,
      scheduleNextCycle: !bill.isPaid && bill.recurrence != Recurrence.none,
    );
    if (!context.mounted) return;
    final message = bill.isPaid
        ? 'Marked "${bill.title}" as unpaid.'
        : createdNext != null
            ? 'Marked paid & scheduled next cycle for ${AppFormatters.shortDate(createdNext.dueDate)}.'
            : 'Marked "${bill.title}" as paid.';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.statusColors;
    final currency = settingsController.currencySymbol;
    final overdue = billController.overdueBills();
    final upcoming = billController.upcomingBills();
    final expiringCount = billController.expiringWarrantyCount();
    final monthlyTotal = billController.monthlyTotalAmount();
    final monthlyPaid = billController.monthlyPaidAmount();
    final monthlyPending = billController.monthlyPendingAmount();
    final progressPercent = (billController.paidProgress * 100).round();
    final reminders = ReminderService.buildReminders(
      billController.bills,
      settingsController.settings,
    );

    if (billController.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (billController.bills.isEmpty) {
      return EmptyState(
        icon: Icons.receipt_long_rounded,
        title: 'Your BillBox is empty',
        message:
            'Add your first household bill to track due dates, receipts, and warranties offline.',
        actionLabel: 'Add First Bill',
        onAction: onAddBill,
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 920),
        child: RefreshIndicator(
          onRefresh: billController.reloadFromStorage,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            children: <Widget>[
              _HeroSummaryCard(
                totalPending: billController.totalPendingAmount,
                totalPaid: billController.totalPaidAmount,
                totalAmount: billController.totalAmount,
                monthlyTotal: monthlyTotal,
                monthlyPaid: monthlyPaid,
                monthlyPending: monthlyPending,
                paidProgress: billController.paidProgress,
                progressPercent: progressPercent,
                currencySymbol: currency,
                pendingCount: overdue.length + upcoming.length,
              ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 600;
                final cards = <Widget>[
                  SummaryMetricCard(
                    label: 'Overdue',
                    value: AppFormatters.currency(
                      billController.totalOverdueAmount(),
                      currencySymbol: currency,
                    ),
                    subtitle: overdue.isEmpty
                        ? 'All caught up'
                        : '${overdue.length} bill${overdue.length == 1 ? '' : 's'} need attention',
                    icon: Icons.error_outline_rounded,
                    accentColor: palette.overdue,
                  ),
                  SummaryMetricCard(
                    label: 'Paid This Cycle',
                    value: AppFormatters.currency(
                      billController.totalPaidAmount,
                      currencySymbol: currency,
                    ),
                    subtitle: '${billController.paidBills().length} settled',
                    icon: Icons.check_circle_outline_rounded,
                    accentColor: palette.paid,
                  ),
                  SummaryMetricCard(
                    label: 'Warranty Watch',
                    value: '$expiringCount',
                    subtitle: expiringCount == 1
                        ? 'Expiring in 45 days'
                        : 'Expiring soon',
                    icon: Icons.verified_user_outlined,
                    accentColor: theme.colorScheme.secondary,
                  ),
                ];

                if (isWide) {
                  return Row(
                    children: <Widget>[
                      for (var i = 0; i < cards.length; i++) ...<Widget>[
                        Expanded(child: cards[i]),
                        if (i < cards.length - 1) const SizedBox(width: 12),
                      ],
                    ],
                  );
                }
                return Column(
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(child: cards[0]),
                        const SizedBox(width: 12),
                        Expanded(child: cards[1]),
                      ],
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: onOpenVault,
                      child: cards[2],
                    ),
                  ],
                );
              },
            ),
            if (reminders.isNotEmpty) ...<Widget>[
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Icon(
                            Icons.notifications_active_rounded,
                            size: 18,
                            color: theme.colorScheme.secondary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Smart Reminders (${reminders.length})',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            settingsController.reminderDaysList
                                .map((d) => '${d}d')
                                .join(' / '),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      for (final reminder in reminders.take(3)) ...<Widget>[
                        InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => onOpenBill(reminder.bill),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: <Widget>[
                                Icon(
                                  reminder.severity == ReminderSeverity.overdue
                                      ? Icons.error_rounded
                                      : Icons.schedule_rounded,
                                  size: 16,
                                  color: reminder.severity ==
                                          ReminderSeverity.overdue
                                      ? palette.overdue
                                      : palette.upcoming,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    reminder.message,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
            if (overdue.isNotEmpty) ...<Widget>[
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: palette.overdueContainer.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: palette.overdue.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(Icons.warning_rounded, color: palette.overdue),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${overdue.length} overdue bill${overdue.length == 1 ? '' : 's'} totaling ${AppFormatters.currency(billController.totalOverdueAmount(), currencySymbol: currency)}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: palette.overdue,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: onViewAllBills,
                      child: Text(
                        'View',
                        style: TextStyle(
                          color: palette.overdue,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              for (final bill in overdue.take(2)) ...<Widget>[
                BillCard(
                  bill: bill,
                  currencySymbol: currency,
                  onTap: () => onOpenBill(bill),
                  onTogglePaid: () => _handleTogglePaid(context, bill),
                ),
                const SizedBox(height: 10),
              ],
            ],
            const SizedBox(height: 20),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'Upcoming Bills',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: onViewAllBills,
                  child: const Text('See all'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (upcoming.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: <Widget>[
                      Icon(Icons.celebration_rounded, color: palette.paid),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'No upcoming unpaid bills right now. Everything is up to date.',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              for (final bill in upcoming.take(4)) ...<Widget>[
                BillCard(
                  bill: bill,
                  currencySymbol: currency,
                  onTap: () => onOpenBill(bill),
                  onTogglePaid: () => _handleTogglePaid(context, bill),
                ),
                const SizedBox(height: 10),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroSummaryCard extends StatelessWidget {
  const _HeroSummaryCard({
    required this.totalPending,
    required this.totalPaid,
    required this.totalAmount,
    required this.monthlyTotal,
    required this.monthlyPaid,
    required this.monthlyPending,
    required this.paidProgress,
    required this.progressPercent,
    required this.currencySymbol,
    required this.pendingCount,
  });

  final double totalPending;
  final double totalPaid;
  final double totalAmount;
  final double monthlyTotal;
  final double monthlyPaid;
  final double monthlyPending;
  final double paidProgress;
  final int progressPercent;
  final String currencySymbol;
  final int pendingCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: <Color>[Color(0xFF0F766E), Color(0xFF312E81)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF0F766E).withValues(alpha: 0.25),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                'Total Pending • ${AppFormatters.monthYear(DateTime.now())}',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: Colors.white.withValues(alpha: 0.86),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$pendingCount open',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            AppFormatters.currency(
              totalPending,
              currencySymbol: currencySymbol,
            ),
            style: theme.textTheme.headlineLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                'Paid ${AppFormatters.currency(totalPaid, currencySymbol: currencySymbol)} of ${AppFormatters.currency(totalAmount, currencySymbol: currencySymbol)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.88),
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
              Text(
                '$progressPercent%',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: paidProgress,
              minHeight: 8,
              color: const Color(0xFF5EEAD4),
              backgroundColor: Colors.white.withValues(alpha: 0.22),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: _HeroMiniStat(
                    label: 'This Month Total',
                    value: AppFormatters.currency(
                      monthlyTotal,
                      currencySymbol: currencySymbol,
                    ),
                  ),
                ),
                Expanded(
                  child: _HeroMiniStat(
                    label: 'Month Paid',
                    value: AppFormatters.currency(
                      monthlyPaid,
                      currencySymbol: currencySymbol,
                    ),
                  ),
                ),
                Expanded(
                  child: _HeroMiniStat(
                    label: 'Month Pending',
                    value: AppFormatters.currency(
                      monthlyPending,
                      currencySymbol: currencySymbol,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroMiniStat extends StatelessWidget {
  const _HeroMiniStat({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.78),
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
