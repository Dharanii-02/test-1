import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../data/models/bill_category.dart';

/// Compact rounded pill showing payment or warranty status.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.foregroundColor,
    required this.backgroundColor,
    this.icon,
  });

  final String label;
  final Color foregroundColor;
  final Color backgroundColor;
  final IconData? icon;

  factory StatusBadge.forBillStatus(
    BuildContext context,
    BillStatus status,
  ) {
    final palette = context.statusColors;
    switch (status) {
      case BillStatus.paid:
        return StatusBadge(
          label: 'Paid',
          foregroundColor: palette.paid,
          backgroundColor: palette.paidContainer,
          icon: Icons.check_circle_rounded,
        );
      case BillStatus.upcoming:
        return StatusBadge(
          label: 'Upcoming',
          foregroundColor: palette.upcoming,
          backgroundColor: palette.upcomingContainer,
          icon: Icons.schedule_rounded,
        );
      case BillStatus.overdue:
        return StatusBadge(
          label: 'Overdue',
          foregroundColor: palette.overdue,
          backgroundColor: palette.overdueContainer,
          icon: Icons.error_rounded,
        );
    }
  }

  factory StatusBadge.forWarranty(
    BuildContext context,
    WarrantyStatus status,
  ) {
    final palette = context.statusColors;
    switch (status) {
      case WarrantyStatus.active:
        return StatusBadge(
          label: 'Active Warranty',
          foregroundColor: palette.paid,
          backgroundColor: palette.paidContainer,
          icon: Icons.verified_user_rounded,
        );
      case WarrantyStatus.expiringSoon:
        return StatusBadge(
          label: 'Expiring Soon',
          foregroundColor: palette.expiring,
          backgroundColor: palette.expiringContainer,
          icon: Icons.warning_amber_rounded,
        );
      case WarrantyStatus.expired:
        return StatusBadge(
          label: 'Expired',
          foregroundColor: palette.overdue,
          backgroundColor: palette.overdueContainer,
          icon: Icons.gpp_bad_rounded,
        );
      case WarrantyStatus.none:
        return StatusBadge(
          label: 'Receipt Saved',
          foregroundColor: Theme.of(context).colorScheme.secondary,
          backgroundColor:
              Theme.of(context).colorScheme.secondary.withValues(alpha: 0.14),
          icon: Icons.attach_file_rounded,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 13, color: foregroundColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: foregroundColor,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}
