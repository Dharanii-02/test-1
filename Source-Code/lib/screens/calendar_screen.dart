import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

import '../core/services/analytics_service.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../data/models/bill_category.dart';
import '../data/models/bill_item.dart';
import '../state/bill_controller.dart';
import '../state/settings_controller.dart';
import '../widgets/bill_card.dart';

/// Monthly deadline calendar, overdue highlights, and monthly/yearly summaries.
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({
    super.key,
    required this.billController,
    required this.settingsController,
    required this.onOpenBill,
  });

  final BillController billController;
  final SettingsController settingsController;
  final ValueChanged<BillItem> onOpenBill;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _visibleMonth;
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _visibleMonth = DateTime(now.year, now.month, 1);
    _selectedDay = AppFormatters.dateOnly(now);
  }

  void _shiftMonth(int delta) {
    setState(() {
      _visibleMonth = DateTime(
        _visibleMonth.year,
        _visibleMonth.month + delta,
        1,
      );
      _selectedDay = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[
        widget.billController,
        widget.settingsController,
      ]),
      builder: (context, _) {
        final theme = Theme.of(context);
        final palette = context.statusColors;
        final currency = widget.settingsController.currencySymbol;
        final bills = widget.billController.bills;

        final billsByDay = <int, List<BillItem>>{};
        for (final bill in bills) {
          if (bill.dueDate.year == _visibleMonth.year &&
              bill.dueDate.month == _visibleMonth.month) {
            billsByDay
                .putIfAbsent(bill.dueDate.day, () => <BillItem>[])
                .add(bill);
          }
        }

        final firstWeekdayOffset = _visibleMonth.weekday % 7;
        final daysInMonth =
            DateTime(_visibleMonth.year, _visibleMonth.month + 1, 0).day;
        final totalCells = firstWeekdayOffset + daysInMonth;

        final monthTotal =
            widget.billController.monthlyTotalAmount(reference: _visibleMonth);
        final monthPaid =
            widget.billController.monthlyPaidAmount(reference: _visibleMonth);
        final monthPending = widget.billController
            .monthlyPendingAmount(reference: _visibleMonth);
        final yearly =
            AnalyticsService.yearlySummary(bills, year: _visibleMonth.year);

        final selectedBills = _selectedDay != null &&
                _selectedDay!.year == _visibleMonth.year &&
                _selectedDay!.month == _visibleMonth.month
            ? (billsByDay[_selectedDay!.day] ?? <BillItem>[])
            : bills
                .where(
                  (b) =>
                      b.dueDate.year == _visibleMonth.year &&
                      b.dueDate.month == _visibleMonth.month,
                )
                .toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Payment Calendar'),
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 920),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
                children: <Widget>[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              IconButton(
                                tooltip: 'Previous month',
                                onPressed: () => _shiftMonth(-1),
                                icon: const Icon(Icons.chevron_left_rounded),
                              ),
                              Expanded(
                                child: Text(
                                  AppFormatters.monthYear(_visibleMonth),
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Next month',
                                onPressed: () => _shiftMonth(1),
                                icon: const Icon(Icons.chevron_right_rounded),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          const Row(
                            children: <Widget>[
                              _WeekdayHeader('S'),
                              _WeekdayHeader('M'),
                              _WeekdayHeader('T'),
                              _WeekdayHeader('W'),
                              _WeekdayHeader('T'),
                              _WeekdayHeader('F'),
                              _WeekdayHeader('S'),
                            ],
                          ),
                          const SizedBox(height: 6),
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: totalCells,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 7,
                              mainAxisSpacing: 6,
                              crossAxisSpacing: 6,
                            ),
                            itemBuilder: (context, index) {
                              if (index < firstWeekdayOffset) {
                                return const SizedBox.shrink();
                              }
                              final day = index - firstWeekdayOffset + 1;
                              final cellDate = DateTime(
                                _visibleMonth.year,
                                _visibleMonth.month,
                                day,
                              );
                              final dayBills =
                                  billsByDay[day] ?? const <BillItem>[];
                              final hasOverdue = dayBills.any(
                                (b) => b.status() == BillStatus.overdue,
                              );
                              final hasUpcoming = dayBills.any(
                                (b) => b.status() == BillStatus.upcoming,
                              );
                              final hasPaid = dayBills.any((b) => b.isPaid);
                              final isSelected = _selectedDay != null &&
                                  _selectedDay == cellDate;

                              final dotColor = hasOverdue
                                  ? palette.overdue
                                  : hasUpcoming
                                      ? palette.upcoming
                                      : hasPaid
                                          ? palette.paid
                                          : null;

                              return InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () =>
                                    setState(() => _selectedDay = cellDate),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? theme.colorScheme.primary
                                            .withValues(alpha: 0.16)
                                        : hasOverdue
                                            ? palette.overdueContainer
                                                .withValues(alpha: 0.55)
                                            : Colors.transparent,
                                    borderRadius: BorderRadius.circular(12),
                                    border: isSelected
                                        ? Border.all(
                                            color: theme.colorScheme.primary,
                                            width: 1.5,
                                          )
                                        : null,
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: <Widget>[
                                      Text(
                                        '$day',
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                          fontWeight:
                                              isSelected || dayBills.isNotEmpty
                                                  ? FontWeight.w800
                                                  : FontWeight.w500,
                                          color: hasOverdue
                                              ? palette.overdue
                                              : null,
                                        ),
                                      ),
                                      if (dotColor != null) ...<Widget>[
                                        const SizedBox(height: 3),
                                        Container(
                                          width: 6,
                                          height: 6,
                                          decoration: BoxDecoration(
                                            color: dotColor,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 14,
                            runSpacing: 6,
                            children: <Widget>[
                              _LegendDot(
                                color: palette.overdue,
                                label: 'Overdue',
                              ),
                              _LegendDot(
                                color: palette.upcoming,
                                label: 'Upcoming',
                              ),
                              _LegendDot(
                                color: palette.paid,
                                label: 'Paid',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _SummaryMiniCard(
                          title: AppFormatters.monthYear(_visibleMonth),
                          total: AppFormatters.currency(
                            monthTotal,
                            currencySymbol: currency,
                          ),
                          detail:
                              'Paid ${AppFormatters.currency(monthPaid, currencySymbol: currency)} • Due ${AppFormatters.currency(monthPending, currencySymbol: currency)}',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _SummaryMiniCard(
                          title: 'Year ${yearly.year}',
                          total: AppFormatters.currency(
                            yearly.total,
                            currencySymbol: currency,
                          ),
                          detail:
                              '${yearly.billCount} bills • Due ${AppFormatters.currency(yearly.pending, currencySymbol: currency)}',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    _selectedDay != null
                        ? 'Deadlines on ${AppFormatters.shortDate(_selectedDay!)}'
                        : 'Deadlines in ${AppFormatters.monthYear(_visibleMonth)}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (selectedBills.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text(
                          'No bills scheduled for this selection.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    )
                  else
                    for (final bill in selectedBills) ...<Widget>[
                      BillCard(
                        bill: bill,
                        currencySymbol: currency,
                        onTap: () => widget.onOpenBill(bill),
                      ),
                      const SizedBox(height: 10),
                    ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _WeekdayHeader extends StatelessWidget {
  const _WeekdayHeader(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ],
    );
  }
}

class _SummaryMiniCard extends StatelessWidget {
  const _SummaryMiniCard({
    required this.title,
    required this.total,
    required this.detail,
  });

  final String title;
  final String total;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              title,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              total,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              detail,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
