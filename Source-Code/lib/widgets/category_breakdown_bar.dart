import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

import '../core/utils/formatters.dart';
import '../data/models/bill_category.dart';

/// Horizontal proportional breakdown bar used on the Insights screen.
class CategoryBreakdownBar extends StatelessWidget {
  const CategoryBreakdownBar({
    super.key,
    required this.category,
    required this.amount,
    required this.total,
    required this.currencySymbol,
  });

  final BillCategory category;
  final double amount;
  final double total;
  final String currencySymbol;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fraction = total <= 0 ? 0.0 : (amount / total).clamp(0.0, 1.0);
    final percent = (fraction * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(category.icon, size: 18, color: category.color),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                category.label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              '$percent%',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(width: 10),
            Text(
              AppFormatters.currency(amount, currencySymbol: currencySymbol),
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: fraction,
            minHeight: 8,
            color: category.color,
            backgroundColor: category.color.withValues(alpha: 0.14),
          ),
        ),
      ],
    );
  }
}
