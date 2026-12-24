import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

import '../core/services/analytics_service.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../data/models/bill_item.dart';
import '../state/bill_controller.dart';
import '../state/settings_controller.dart';
import '../widgets/bill_card.dart';
import '../widgets/category_breakdown_bar.dart';
import '../widgets/empty_state.dart';
import '../widgets/summary_metric_card.dart';
import 'calendar_screen.dart';

/// Expense Insights screen showing spend totals, paid vs pending ratio, and category breakdown.
class InsightsScreen extends StatelessWidget {
  const InsightsScreen({
    super.key,
    required this.billController,
    required this.settingsController,
    required this.onOpenBill,
  });

  final BillController billController;
  final SettingsController settingsController;
  final ValueChanged<BillItem> onOpenBill;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.statusColors;
    final currency = settingsController.currencySymbol;
    final total = billController.totalAmount;
    final paid = billController.totalPaidAmount;
    final pending = billController.totalPendingAmount;
    final categories = billController.categoryTotals;
    final renewals = billController.upcomingRenewals;
    final recentPayments = billController.payments;
    final paidPercent = (billController.paidProgress * 100).round();
    final monthlySeries = AnalyticsService.monthlySeries(
      billController.bills,
      monthsBack: 6,
    );
    final maxMonthTotal = monthlySeries.fold<double>(
      1,
      (best, point) => point.total > best ? point.total : best,
    );
    final yearly = AnalyticsService.yearlySummary(billController.bills);
    final highest = AnalyticsService.highestCategory(billController.bills);
    final anomalies = AnalyticsService.detectHighBills(
      billController.bills,
      thresholdPercent: settingsController.anomalyThresholdPercent,
    );

    if (billController.bills.isEmpty) {
      return const EmptyState(
        icon: Icons.insights_rounded,
        title: 'No spending data yet',
        message:
            'Add a few household bills to unlock paid vs. pending ratios and category breakdowns.',
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 920),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: SummaryMetricCard(
                    label: 'Total Tracked',
                    value: AppFormatters.currency(
                      total,
                      currencySymbol: currency,
                    ),
                    subtitle: '${billController.bills.length} household bills',
                    icon: Icons.account_balance_wallet_outlined,
                    accentColor: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SummaryMetricCard(
                    label: 'Pending Balance',
                    value: AppFormatters.currency(
                      pending,
                      currencySymbol: currency,
                    ),
                    subtitle: '$paidPercent% settled so far',
                    icon: Icons.pending_actions_rounded,
                    accentColor: theme.colorScheme.secondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            'Month-wise Spending (Last 6 Months)',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => CalendarScreen(
                                  billController: billController,
                                  settingsController: settingsController,
                                  onOpenBill: onOpenBill,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.calendar_month_rounded, size: 16),
                          label: const Text('Calendar'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 140,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: monthlySeries.map((point) {
                          final ratio = (point.total / maxMonthTotal).clamp(0.0, 1.0);
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: <Widget>[
                                  Text(
                                    point.total > 0
                                        ? AppFormatters.currency(
                                            point.total,
                                            currencySymbol: currency,
                                          )
                                        : '-',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      fontSize: 10,
                                      fontFeatures: const <FontFeature>[
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Flexible(
                                    child: Container(
                                      width: 24,
                                      height: (ratio * 90).clamp(6.0, 90.0),
                                      decoration: BoxDecoration(
                                        color: point.total > 0
                                            ? theme.colorScheme.primary
                                            : theme.colorScheme.outlineVariant,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    point.label,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          'Yearly Summary (${yearly.year})',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${AppFormatters.currency(yearly.total, currencySymbol: currency)} • ${yearly.billCount} bills',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.primary,
                            fontFeatures: const <FontFeature>[
                              FontFeature.tabularFigures(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (highest != null) ...<Widget>[
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  leading: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: highest.key.color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(highest.key.icon, color: highest.key.color),
                  ),
                  title: const Text(
                    'Highest Spending Category',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(highest.key.label),
                  trailing: Text(
                    AppFormatters.currency(
                      highest.value,
                      currencySymbol: currency,
                    ),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            if (anomalies.isNotEmpty) ...<Widget>[
              const SizedBox(height: 16),
              Card(
                color: palette.overdueContainer.withValues(alpha: 0.5),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Icon(Icons.trending_up_rounded,
                              color: palette.overdue),
                          const SizedBox(width: 8),
                          Text(
                            'Unusually High Bills (${anomalies.length})',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: palette.overdue,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      for (final item in anomalies.take(3)) ...<Widget>[
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            item.bill.title,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            '+${item.percentAboveBaseline}% vs avg ${AppFormatters.currency(item.baselineAverage, currencySymbol: currency)}',
                          ),
                          trailing: Text(
                            AppFormatters.currency(
                              item.bill.amount,
                              currencySymbol: currency,
                            ),
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: palette.overdue,
                            ),
                          ),
                          onTap: () => onOpenBill(item.bill),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Paid vs. Unpaid',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: billController.paidProgress,
                        minHeight: 12,
                        color: palette.paid,
                        backgroundColor:
                            theme.colorScheme.secondary.withValues(alpha: 0.16),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        _LegendStat(
                          color: palette.paid,
                          label: 'Paid',
                          amount: AppFormatters.currency(
                            paid,
                            currencySymbol: currency,
                          ),
                        ),
                        _LegendStat(
                          color: theme.colorScheme.secondary,
                          label: 'Unpaid',
                          amount: AppFormatters.currency(
                            pending,
                            currencySymbol: currency,
                          ),
                          alignEnd: true,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Spending by Category',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 16),
                    for (var i = 0; i < categories.length; i++) ...<Widget>[
                      CategoryBreakdownBar(
                        category: categories[i].key,
                        amount: categories[i].value,
                        total: total,
                        currencySymbol: currency,
                      ),
                      if (i < categories.length - 1) const SizedBox(height: 14),
                    ],
                  ],
                ),
              ),
            ),
            if (renewals.isNotEmpty) ...<Widget>[
              const SizedBox(height: 20),
              Text(
                'Upcoming Recurring Renewals',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              for (final bill in renewals.take(5)) ...<Widget>[
                BillCard(
                  bill: bill,
                  currencySymbol: currency,
                  onTap: () => onOpenBill(bill),
                ),
                const SizedBox(height: 10),
              ],
            ],
            if (recentPayments.isNotEmpty) ...<Widget>[
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              'Payment History',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            '${recentPayments.length} recorded',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      for (var i = 0;
                          i < recentPayments.take(6).length;
                          i++) ...<Widget>[
                        Builder(
                          builder: (context) {
                            final record = recentPayments[i];
                            return Row(
                              children: <Widget>[
                                Icon(
                                  record.category.icon,
                                  size: 18,
                                  color: record.category.color,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        record.billTitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        '${record.vendor} • Paid ${AppFormatters.shortDate(record.paidAt)}',
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                          color: theme
                                              .colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  AppFormatters.currency(
                                    record.amount,
                                    currencySymbol: currency,
                                  ),
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: palette.paid,
                                    fontFeatures: const <FontFeature>[
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        if (i < recentPayments.take(6).length - 1)
                          const Divider(height: 18),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LegendStat extends StatelessWidget {
  const _LegendStat({
    required this.color,
    required this.label,
    required this.amount,
    this.alignEnd = false,
  });

  final Color color;
  final String label;
  final String amount;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          amount,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
