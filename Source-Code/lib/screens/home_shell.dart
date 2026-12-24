import 'package:flutter/material.dart';

import '../data/models/bill_item.dart';
import '../state/bill_controller.dart';
import '../state/settings_controller.dart';
import 'add_edit_bill_screen.dart';
import 'bill_detail_screen.dart';
import 'bills_list_screen.dart';
import 'calendar_screen.dart';
import 'dashboard_screen.dart';
import 'insights_screen.dart';
import 'settings_screen.dart';
import 'vault_screen.dart';

/// Main 4-destination shell (Home, Bills, Vault, Insights) with shared navigation helpers.
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.billController,
    required this.settingsController,
  });

  final BillController billController;
  final SettingsController settingsController;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  static const List<String> _titles = <String>[
    'BillBox',
    'Bills',
    'Vault',
    'Insights',
  ];

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsScreen(
          billController: widget.billController,
          settingsController: widget.settingsController,
        ),
      ),
    );
  }

  void _openCalendar() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CalendarScreen(
          billController: widget.billController,
          settingsController: widget.settingsController,
          onOpenBill: _openBillDetail,
        ),
      ),
    );
  }

  Future<void> _openAddBill() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AddEditBillScreen(
          billController: widget.billController,
          settingsController: widget.settingsController,
        ),
      ),
    );
  }

  Future<void> _openBillDetail(BillItem bill) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BillDetailScreen(
          billId: bill.id,
          billController: widget.billController,
          settingsController: widget.settingsController,
        ),
      ),
    );
  }

  void _switchTab(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final merged = Listenable.merge(<Listenable>[
      widget.billController,
      widget.settingsController,
    ]);

    return ListenableBuilder(
      listenable: merged,
      builder: (context, _) {
        final pages = <Widget>[
          DashboardScreen(
            billController: widget.billController,
            settingsController: widget.settingsController,
            onAddBill: _openAddBill,
            onOpenBill: _openBillDetail,
            onViewAllBills: () => _switchTab(1),
            onOpenVault: () => _switchTab(2),
          ),
          BillsListScreen(
            billController: widget.billController,
            settingsController: widget.settingsController,
            onAddBill: _openAddBill,
            onOpenBill: _openBillDetail,
          ),
          VaultScreen(
            billController: widget.billController,
            settingsController: widget.settingsController,
            onAddBill: _openAddBill,
            onOpenBill: _openBillDetail,
          ),
          InsightsScreen(
            billController: widget.billController,
            settingsController: widget.settingsController,
            onOpenBill: _openBillDetail,
          ),
        ];

        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: <Widget>[
                if (_selectedIndex == 0) ...<Widget>[
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.account_balance_wallet_rounded,
                      color: theme.colorScheme.onPrimary,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Text(_titles[_selectedIndex]),
              ],
            ),
            actions: <Widget>[
              IconButton(
                onPressed: _openCalendar,
                tooltip: 'Payment Calendar',
                icon: const Icon(Icons.calendar_month_rounded),
              ),
              IconButton(
                onPressed: () {
                  final mode = theme.brightness == Brightness.dark
                      ? ThemeMode.light
                      : ThemeMode.dark;
                  widget.settingsController.setThemeMode(mode);
                },
                tooltip: theme.brightness == Brightness.dark
                    ? 'Switch to light theme'
                    : 'Switch to dark theme',
                icon: Icon(
                  theme.brightness == Brightness.dark
                      ? Icons.light_mode_rounded
                      : Icons.dark_mode_rounded,
                ),
              ),
              IconButton(
                onPressed: _openSettings,
                tooltip: 'Settings',
                icon: const Icon(Icons.settings_rounded),
              ),
            ],
          ),
          body: Column(
            children: <Widget>[
              if (widget.billController.errorMessage != null)
                MaterialBanner(
                  backgroundColor: theme.colorScheme.errorContainer,
                  leading: Icon(
                    Icons.error_outline_rounded,
                    color: theme.colorScheme.onErrorContainer,
                  ),
                  content: Text(
                    widget.billController.errorMessage!,
                    style: TextStyle(color: theme.colorScheme.onErrorContainer),
                  ),
                  actions: <Widget>[
                    TextButton(
                      onPressed: widget.billController.reloadFromStorage,
                      child: const Text('Retry'),
                    ),
                    TextButton(
                      onPressed: widget.billController.clearError,
                      child: const Text('Dismiss'),
                    ),
                  ],
                ),
              Expanded(
                child: IndexedStack(
                  index: _selectedIndex,
                  children: pages,
                ),
              ),
            ],
          ),
          floatingActionButton: _selectedIndex <= 1
              ? FloatingActionButton.extended(
                  onPressed: _openAddBill,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add Bill'),
                )
              : null,
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: _switchTab,
            destinations: const <NavigationDestination>[
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long_rounded),
                label: 'Bills',
              ),
              NavigationDestination(
                icon: Icon(Icons.verified_user_outlined),
                selectedIcon: Icon(Icons.verified_user_rounded),
                label: 'Vault',
              ),
              NavigationDestination(
                icon: Icon(Icons.insights_outlined),
                selectedIcon: Icon(Icons.insights_rounded),
                label: 'Insights',
              ),
            ],
          ),
        );
      },
    );
  }
}
