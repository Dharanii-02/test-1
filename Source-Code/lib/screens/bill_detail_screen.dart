import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../data/models/bill_category.dart';
import '../data/models/bill_item.dart';
import '../state/bill_controller.dart';
import '../state/settings_controller.dart';
import '../widgets/status_badge.dart';
import 'add_edit_bill_screen.dart';

/// Detail view for a single household bill, receipt, or warranty entry.
class BillDetailScreen extends StatelessWidget {
  const BillDetailScreen({
    super.key,
    required this.billId,
    required this.billController,
    required this.settingsController,
  });

  final String billId;
  final BillController billController;
  final SettingsController settingsController;

  Future<void> _confirmDelete(BuildContext context, BillItem bill) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete bill?'),
        content: Text(
          'Remove "${bill.title}" from local storage? This cannot be undone.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    await billController.deleteBill(bill.id);
    if (!context.mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Deleted "${bill.title}".')),
    );
  }

  Future<void> _togglePaid(BuildContext context, BillItem bill) async {
    var scheduleNext = false;
    if (!bill.isPaid && bill.recurrence != Recurrence.none) {
      final result = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Schedule next cycle?'),
          content: Text(
            'This is a ${bill.recurrence.label.toLowerCase()} bill. Create the next unpaid cycle automatically?',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Paid Only'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Schedule Next'),
            ),
          ],
        ),
      );
      if (result == null) return;
      scheduleNext = result;
    }

    final createdNext = await billController.togglePaid(
      bill.id,
      scheduleNextCycle: scheduleNext,
    );
    if (!context.mounted) return;
    final message = bill.isPaid
        ? 'Marked as unpaid.'
        : createdNext != null
            ? 'Paid & scheduled next bill for ${AppFormatters.shortDate(createdNext.dueDate)}.'
            : 'Marked as paid.';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[
        billController,
        settingsController,
      ]),
      builder: (context, _) {
        final bill = billController.findById(billId);
        if (bill == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Bill Details')),
            body: const Center(child: Text('This bill is no longer available.')),
          );
        }

        final theme = Theme.of(context);
        final palette = context.statusColors;
        final currency = settingsController.currencySymbol;
        final status = bill.status();
        final warrantyStatus = bill.warrantyStatus();
        final billPayments = billController.paymentsForBill(bill.id);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Bill Details'),
            actions: <Widget>[
              IconButton(
                tooltip: 'Edit bill',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => AddEditBillScreen(
                        billController: billController,
                        settingsController: settingsController,
                        existingBill: bill,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.edit_rounded),
              ),
              IconButton(
                tooltip: 'Delete bill',
                onPressed: () => _confirmDelete(context, bill),
                icon: Icon(
                  Icons.delete_outline_rounded,
                  color: theme.colorScheme.error,
                ),
              ),
            ],
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
                children: <Widget>[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  color: bill.category.color
                                      .withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Icon(
                                  bill.category.icon,
                                  color: bill.category.color,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      bill.title,
                                      style:
                                          theme.textTheme.titleLarge?.copyWith(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${bill.vendor} • ${bill.category.label}',
                                      style:
                                          theme.textTheme.bodyMedium?.copyWith(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Text(
                            AppFormatters.currency(
                              bill.amount,
                              currencySymbol: currency,
                            ),
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.6,
                              fontFeatures: const <FontFeature>[
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: <Widget>[
                              StatusBadge.forBillStatus(context, status),
                              if (warrantyStatus != WarrantyStatus.none)
                                StatusBadge.forWarranty(
                                  context,
                                  warrantyStatus,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        children: <Widget>[
                          _DetailRow(
                            icon: Icons.event_rounded,
                            label: 'Due Date',
                            value:
                                '${AppFormatters.shortDate(bill.dueDate)} (${bill.isPaid ? 'settled' : AppFormatters.dueRelative(bill.dueDate)})',
                          ),
                          if (bill.billingDate != null) ...<Widget>[
                            const Divider(height: 24),
                            _DetailRow(
                              icon: Icons.calendar_today_rounded,
                              label: 'Billing Date',
                              value: AppFormatters.shortDate(bill.billingDate!),
                            ),
                          ],
                          const Divider(height: 24),
                          _DetailRow(
                            icon: Icons.repeat_rounded,
                            label: 'Billing Cycle',
                            value: bill.recurrence.label,
                          ),
                          if (bill.paidAt != null) ...<Widget>[
                            const Divider(height: 24),
                            _DetailRow(
                              icon: Icons.check_circle_outline_rounded,
                              label: 'Paid On',
                              value: AppFormatters.shortDate(bill.paidAt!),
                              valueColor: palette.paid,
                            ),
                          ],
                          if (bill.warrantyEndDate != null) ...<Widget>[
                            const Divider(height: 24),
                            _DetailRow(
                              icon: Icons.verified_user_outlined,
                              label: 'Warranty Ends',
                              value:
                                  '${AppFormatters.shortDate(bill.warrantyEndDate!)} • ${AppFormatters.warrantyCountdown(bill.warrantyEndDate!)}',
                            ),
                          ],
                          if (bill.receiptRef != null &&
                              bill.receiptRef!.trim().isNotEmpty) ...<Widget>[
                            const Divider(height: 24),
                            _DetailRow(
                              icon: Icons.attach_file_rounded,
                              label: 'Receipt (${bill.receiptAttachmentKind})',
                              value: bill.receiptRef!,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  if (billPayments.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 14),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Payment History (${billPayments.length})',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 10),
                            for (var i = 0; i < billPayments.length; i++) ...<Widget>[
                              Row(
                                children: <Widget>[
                                  Icon(
                                    Icons.check_circle_rounded,
                                    size: 18,
                                    color: palette.paid,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'Paid ${AppFormatters.shortDate(billPayments[i].paidAt)} (due ${AppFormatters.shortDate(billPayments[i].dueDate)})',
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    AppFormatters.currency(
                                      billPayments[i].amount,
                                      currencySymbol: currency,
                                    ),
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: palette.paid,
                                      fontFeatures: const <FontFeature>[
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              if (i < billPayments.length - 1)
                                const Divider(height: 16),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                  if (bill.notes.trim().isNotEmpty) ...<Widget>[
                    const SizedBox(height: 14),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Notes',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              bill.notes,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 22),
                  FilledButton.icon(
                    onPressed: () => _togglePaid(context, bill),
                    icon: Icon(
                      bill.isPaid
                          ? Icons.undo_rounded
                          : Icons.check_circle_rounded,
                    ),
                    label: Text(
                      bill.isPaid ? 'Mark as Unpaid' : 'Mark as Paid',
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: 12),
        SizedBox(
          width: 118,
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: valueColor ?? theme.colorScheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}
