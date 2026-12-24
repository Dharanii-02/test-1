import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/bill_controller.dart';
import '../state/settings_controller.dart';

/// App settings screen for theme mode, currency, reminder lead days, and local backup/data controls.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.billController,
    required this.settingsController,
  });

  final BillController billController;
  final SettingsController settingsController;

  static const List<String> _currencies = <String>['₹', '\$', '€', '£'];
  static const List<int> _reminderOptions = <int>[7, 3, 1];
  static const List<int> _anomalyThresholds = <int>[20, 30, 50];

  Future<void> _editProfile(BuildContext context) async {
    final ownerCtrl = TextEditingController(text: settingsController.ownerName);
    final homeCtrl =
        TextEditingController(text: settingsController.householdName);

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Household Profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            TextField(
              controller: ownerCtrl,
              decoration: const InputDecoration(labelText: 'Profile Name'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: homeCtrl,
              decoration: const InputDecoration(labelText: 'Household Label'),
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (saved == true) {
      await settingsController.updateProfile(
        ownerName: ownerCtrl.text,
        householdName: homeCtrl.text,
      );
    }
    ownerCtrl.dispose();
    homeCtrl.dispose();
  }

  Future<void> _copyBackup(BuildContext context) async {
    final payload = billController.exportJsonBackup();
    await Clipboard.setData(ClipboardData(text: payload));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('JSON backup copied to clipboard.'),
      ),
    );
  }

  Future<void> _confirmReseed(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Load sample household bills?'),
        content: const Text(
          'This replaces your current local bills with realistic sample ₹ INR household bills and warranties.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Load Samples'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await billController.reseedDemoData();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Sample household bills loaded.')),
    );
  }

  Future<void> _confirmClearAll(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear all local bills?'),
        content: const Text(
          'All bills stored on this device will be permanently removed. Copy a JSON backup first if needed.',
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
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await billController.clearAllBills();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('All local bills cleared.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[
        billController,
        settingsController,
      ]),
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Settings'),
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
                children: <Widget>[
                  Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: theme.colorScheme.primaryContainer,
                        child: Icon(
                          Icons.home_rounded,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      title: Text(
                        settingsController.ownerName,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        '${settingsController.householdName} • Local offline profile (no cloud login)',
                      ),
                      trailing: IconButton(
                        tooltip: 'Edit profile',
                        onPressed: () => _editProfile(context),
                        icon: const Icon(Icons.edit_rounded),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Appearance',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: SegmentedButton<ThemeMode>(
                              segments: const <ButtonSegment<ThemeMode>>[
                                ButtonSegment<ThemeMode>(
                                  value: ThemeMode.system,
                                  label: Text('System'),
                                  icon: Icon(Icons.brightness_auto_rounded),
                                ),
                                ButtonSegment<ThemeMode>(
                                  value: ThemeMode.light,
                                  label: Text('Light'),
                                  icon: Icon(Icons.light_mode_rounded),
                                ),
                                ButtonSegment<ThemeMode>(
                                  value: ThemeMode.dark,
                                  label: Text('Dark'),
                                  icon: Icon(Icons.dark_mode_rounded),
                                ),
                              ],
                              selected: <ThemeMode>{
                                settingsController.themeMode,
                              },
                              onSelectionChanged: (selection) {
                                if (selection.isNotEmpty) {
                                  settingsController
                                      .setThemeMode(selection.first);
                                }
                              },
                            ),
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
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Currency & Reminders',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Default Currency',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            children: _currencies
                                .map(
                                  (symbol) => ChoiceChip(
                                    label: Text(
                                      symbol == '₹' ? '₹ INR' : symbol,
                                    ),
                                    selected:
                                        settingsController.currencySymbol ==
                                            symbol,
                                    onSelected: (_) => settingsController
                                        .setCurrencySymbol(symbol),
                                  ),
                                )
                                .toList(),
                          ),
                          const SizedBox(height: 16),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            value: settingsController.remindersEnabled,
                            onChanged: settingsController.setRemindersEnabled,
                            title: const Text('Smart Due-Date Reminders'),
                            subtitle: const Text(
                              'Local deadline alerts before bills are due',
                            ),
                          ),
                          if (settingsController.remindersEnabled) ...<Widget>[
                            Text(
                              'Remind me before due date',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              children: _reminderOptions
                                  .map(
                                    (days) => FilterChip(
                                      label: Text(
                                        days == 1
                                            ? '1 day before'
                                            : '$days days before',
                                      ),
                                      selected: settingsController
                                          .reminderDaysList
                                          .contains(days),
                                      onSelected: (_) => settingsController
                                          .toggleReminderDay(days),
                                    ),
                                  )
                                  .toList(),
                            ),
                            const SizedBox(height: 6),
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              value: settingsController.overdueAlertsEnabled,
                              onChanged:
                                  settingsController.setOverdueAlertsEnabled,
                              title: const Text('Overdue Payment Alerts'),
                              subtitle: const Text(
                                'Highlight bills past their due date',
                              ),
                            ),
                          ],
                          const SizedBox(height: 8),
                          Text(
                            'High-Bill Alert Threshold',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            children: _anomalyThresholds
                                .map(
                                  (pct) => ChoiceChip(
                                    label: Text('+$pct% above avg'),
                                    selected: settingsController
                                            .anomalyThresholdPercent ==
                                        pct,
                                    onSelected: (_) => settingsController
                                        .setAnomalyThresholdPercent(pct),
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Card(
                    child: Column(
                      children: <Widget>[
                        ListTile(
                          leading: Icon(
                            Icons.copy_all_rounded,
                            color: theme.colorScheme.primary,
                          ),
                          title: const Text('Copy JSON Backup'),
                          subtitle: Text(
                            'Export ${billController.bills.length} local bills as JSON',
                          ),
                          onTap: () => _copyBackup(context),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: Icon(
                            Icons.restart_alt_rounded,
                            color: theme.colorScheme.secondary,
                          ),
                          title: const Text('Load Sample Household Bills'),
                          subtitle: const Text(
                            'Restore demo ₹ INR utility and warranty records',
                          ),
                          onTap: () => _confirmReseed(context),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: Icon(
                            Icons.delete_sweep_rounded,
                            color: theme.colorScheme.error,
                          ),
                          title: Text(
                            'Clear All Local Data',
                            style: TextStyle(color: theme.colorScheme.error),
                          ),
                          subtitle: const Text(
                            'Delete all bills stored on this device',
                          ),
                          onTap: () => _confirmClearAll(context),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: Text(
                      'BillBox 1.0.0 • Offline-first local storage',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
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
