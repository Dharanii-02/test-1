import 'package:flutter/material.dart';

import '../core/utils/formatters.dart';
import '../data/models/bill_category.dart';
import '../data/models/bill_item.dart';
import '../state/bill_controller.dart';
import '../state/settings_controller.dart';
import '../widgets/empty_state.dart';
import '../widgets/status_badge.dart';

/// Receipt and Warranty Vault screen tracking active, expiring, and expired warranties.
class VaultScreen extends StatefulWidget {
  const VaultScreen({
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
  State<VaultScreen> createState() => _VaultScreenState();
}

class _VaultScreenState extends State<VaultScreen> {
  final TextEditingController _searchController = TextEditingController();
  VaultFilter _selectedFilter = VaultFilter.all;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.billController.filterVaultItems(
      filter: _selectedFilter,
      query: _query,
    );
    final currency = widget.settingsController.currencySymbol;
    final theme = Theme.of(context);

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
                  hintText: 'Search receipts, appliances, or vendors...',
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
                  for (final filter in VaultFilter.values) ...<Widget>[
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
            const SizedBox(height: 6),
            Expanded(
              child: items.isEmpty
                  ? EmptyState(
                      icon: Icons.verified_user_outlined,
                      title: 'No vault records found',
                      message:
                          'Add a warranty expiry date or receipt reference to any bill to keep it organized here.',
                      actionLabel: 'Add Bill / Receipt',
                      onAction: widget.onAddBill,
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 32),
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final item = items[index];
                        final warrantyStatus = item.warrantyStatus();
                        final endDate = item.warrantyEndDate;
                        final receiptRef = item.receiptRef;

                        return Card(
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => widget.onOpenBill(item),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Container(
                                    width: 46,
                                    height: 46,
                                    decoration: BoxDecoration(
                                      color: item.category.color
                                          .withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Icon(
                                      warrantyStatus == WarrantyStatus.none
                                          ? Icons.description_rounded
                                          : Icons.verified_user_rounded,
                                      color: item.category.color,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          item.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.titleSmall
                                              ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${item.vendor} • ${AppFormatters.currency(item.amount, currencySymbol: currency)}',
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color: theme
                                                .colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Wrap(
                                          spacing: 8,
                                          runSpacing: 4,
                                          crossAxisAlignment:
                                              WrapCrossAlignment.center,
                                          children: <Widget>[
                                            StatusBadge.forWarranty(
                                              context,
                                              warrantyStatus,
                                            ),
                                            if (endDate != null)
                                              Text(
                                                'Expires ${AppFormatters.shortDate(endDate)} • ${AppFormatters.warrantyCountdown(endDate)}',
                                                style: theme
                                                    .textTheme.labelSmall
                                                    ?.copyWith(
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                          ],
                                        ),
                                        if (receiptRef != null &&
                                            receiptRef.trim().isNotEmpty) ...<
                                            Widget>[
                                          const SizedBox(height: 6),
                                          Row(
                                            children: <Widget>[
                                              Icon(
                                                Icons.attach_file_rounded,
                                                size: 14,
                                                color: theme.colorScheme
                                                    .onSurfaceVariant,
                                              ),
                                              const SizedBox(width: 4),
                                              Expanded(
                                                child: Text(
                                                  '${item.receiptAttachmentKind}: $receiptRef',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: theme
                                                      .textTheme.labelSmall
                                                      ?.copyWith(
                                                    color: theme.colorScheme
                                                        .onSurfaceVariant,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.chevron_right_rounded),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  String _filterLabel(VaultFilter filter) {
    switch (filter) {
      case VaultFilter.all:
        return 'All';
      case VaultFilter.active:
        return 'Active';
      case VaultFilter.expiringSoon:
        return 'Expiring Soon';
      case VaultFilter.expired:
        return 'Expired';
    }
  }
}
