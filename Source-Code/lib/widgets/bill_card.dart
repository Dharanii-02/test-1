import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../data/models/bill_category.dart';
import '../data/models/bill_item.dart';
import 'status_badge.dart';

/// Reusable household bill card with category icon, amount, status badge, and quick toggle.
class BillCard extends StatelessWidget {
  const BillCard({
    super.key,
    required this.bill,
    required this.currencySymbol,
    required this.onTap,
    this.onTogglePaid,
  });

  final BillItem bill;
  final String currencySymbol;
  final VoidCallback onTap;
  final VoidCallback? onTogglePaid;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = bill.status();
    final palette = context.statusColors;

    final relativeText = bill.isPaid
        ? (bill.paidAt != null
            ? 'Paid ${AppFormatters.shortDate(bill.paidAt!)}'
            : 'Paid')
        : AppFormatters.dueRelative(bill.dueDate);

    final relativeColor = switch (status) {
      BillStatus.paid => palette.paid,
      BillStatus.overdue => palette.overdue,
      BillStatus.upcoming => theme.colorScheme.onSurfaceVariant,
    };

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: <Widget>[
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: bill.category.color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  bill.category.icon,
                  color: bill.category.color,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      bill.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${bill.vendor} • ${bill.category.label}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        StatusBadge.forBillStatus(context, status),
                        Text(
                          relativeText,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: relativeColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(
                    AppFormatters.currency(
                      bill.amount,
                      currencySymbol: currencySymbol,
                    ),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                    ),
                  ),
                  if (onTogglePaid != null) ...<Widget>[
                    const SizedBox(height: 4),
                    IconButton(
                      onPressed: onTogglePaid,
                      tooltip: bill.isPaid ? 'Mark unpaid' : 'Mark paid',
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                        bill.isPaid
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        color: bill.isPaid
                            ? palette.paid
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
