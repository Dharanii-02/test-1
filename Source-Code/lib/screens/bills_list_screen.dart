import 'package:flutter/material.dart';

import '../core/utils/formatters.dart';
import '../data/models/bill_category.dart';
import '../data/models/bill_item.dart';
import '../state/bill_controller.dart';
import '../state/settings_controller.dart';
import '../widgets/bill_card.dart';
import '../widgets/empty_state.dart';

/// Searchable, filterable list of all household bills.
class BillsListScreen extends StatefulWidget {
  const BillsListScreen({
    super.key,
    required this.billController,
    required this.settingsController,
    required this.onAddBill,
    required this.onOpenBill,
  });

  final BillController billController;
  final SettingsController settingsController;
  final VoidCallback onAddBill;
  final ValueChanged<BillItem> onOpenBill;

  @override
  State<BillsListScreen> createState() => _BillsListScreenState();
}

class _BillsListScreenState extends State<BillsListScreen> {
  final TextEditingController _searchController = TextEditingController();
  BillFilter _selectedFilter = BillFilter.all;
  BillCategory? _selectedCategory;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _handleTogglePaid(BillItem bill) async {
    final createdNext = await widget.billController.togglePaid(
      bill.id,
      scheduleNextCycle: !bill.isPaid && bill.recurrence != Recurrence.none,
    );
    if (!mounted) return;
    final message = bill.isPaid
        ? 'Marked "${bill.title}" as unpaid.'
        : createdNext != null
            ? 'Paid! Next cycle due ${AppFormatters.shortDate(createdNext.dueDate)}.'
            : 'Marked "${bill.title}" as paid.';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = widget.billController.filterBills(
      filter: _selectedFilter,
      category: _selectedCategory,
      query: _query,
    );
    final currency = widget.settingsController.currencySymbol;
    final theme = Theme.of(context);
    final filteredTotal =
        filtered.fold<double>(0, (sum, bill) => sum + bill.amount);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 920),
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: 'Search bills, providers, or notes...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          tooltip: 'Clear search',
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                          icon: const Icon(Icons.close_rounded),
                        )
                      : null,
                ),
              ),
            ),
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: <Widget>[
                  for (final filter in BillFilter.values) ...<Widget>[
                    ChoiceChip(
                      label: Text(_filterLabel(filter)),
                      selected: _selectedFilter == filter,
                      onSelected: (_) =>
                          setState(() => _selectedFilter = filter),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            SizedBox(
              height: 46,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                children: <Widget>[
                  FilterChip(
                    label: const Text('All Categories'),
                    selected: _selectedCategory == null,
                    onSelected: (_) => setState(() => _selectedCategory = null),
                  ),
                  const SizedBox(width: 8),
                  for (final category in BillCategory.values) ...<Widget>[
                    FilterChip(
                      avatar: Icon(
                        category.icon,
                        size: 16,
                        color: category.color,
                      ),
                      label: Text(category.label),
                      selected: _selectedCategory == category,
                      onSelected: (selected) {
                        setState(() {
                          _selectedCategory = selected ? category : null;
                        });
                      },
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 4),
              child: Row(
                children: <Widget>[
                  Text(
                    '${filtered.length} bill${filtered.length == 1 ? '' : 's'}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Subtotal: ${AppFormatters.currency(filteredTotal, currencySymbol: currency)}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: filtered.isEmpty
                  ? EmptyState(
                      icon: Icons.filter_list_off_rounded,
                      title: 'No matching bills',
                      message:
                          'Try clearing your search or filters, or add a new household bill.',
                      actionLabel: 'Add Bill',
                      onAction: widget.onAddBill,
                    )
                  : RefreshIndicator(
                      onRefresh: widget.billController.reloadFromStorage,
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final bill = filtered[index];
                          return BillCard(
                            bill: bill,
                            currencySymbol: currency,
                            onTap: () => widget.onOpenBill(bill),
                            onTogglePaid: () => _handleTogglePaid(bill),
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  String _filterLabel(BillFilter filter) {
    switch (filter) {
      case BillFilter.all:
        return 'All';
      case BillFilter.unpaid:
        return 'Unpaid';
      case BillFilter.upcoming:
        return 'Upcoming';
      case BillFilter.overdue:
        return 'Overdue';
      case BillFilter.paid:
        return 'Paid';
    }
  }
}
