import 'package:flutter/material.dart';

import '../core/services/bill_scanner_service.dart';
import '../core/utils/formatters.dart';
import '../core/utils/id_generator.dart';
import '../data/models/bill_category.dart';
import '../data/models/bill_item.dart';
import '../state/bill_controller.dart';
import '../state/settings_controller.dart';

/// Validated form screen to add a new household bill or edit an existing one.
class AddEditBillScreen extends StatefulWidget {
  const AddEditBillScreen({
    super.key,
    required this.billController,
    required this.settingsController,
    this.existingBill,
  });

  final BillController billController;
  final SettingsController settingsController;
  final BillItem? existingBill;

  bool get isEditing => existingBill != null;

  @override
  State<AddEditBillScreen> createState() => _AddEditBillScreenState();
}

class _AddEditBillScreenState extends State<AddEditBillScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _vendorController;
  late final TextEditingController _amountController;
  late final TextEditingController _receiptRefController;
  late final TextEditingController _notesController;

  late BillCategory _category;
  late Recurrence _recurrence;
  late DateTime _dueDate;
  DateTime? _billingDate;
  DateTime? _warrantyEndDate;
  String? _receiptMimeType;
  late bool _isPaid;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingBill;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _vendorController = TextEditingController(text: existing?.vendor ?? '');
    _amountController = TextEditingController(
      text: existing != null
          ? (existing.amount == existing.amount.roundToDouble()
              ? existing.amount.toStringAsFixed(0)
              : existing.amount.toStringAsFixed(2))
          : '',
    );
    _receiptRefController =
        TextEditingController(text: existing?.receiptRef ?? '');
    _notesController = TextEditingController(text: existing?.notes ?? '');

    _category = existing?.category ?? BillCategory.electricity;
    _recurrence = existing?.recurrence ?? Recurrence.monthly;
    _dueDate = existing?.dueDate ?? DateTime.now().add(const Duration(days: 7));
    _billingDate = existing?.billingDate ?? DateTime.now();
    _warrantyEndDate = existing?.warrantyEndDate;
    _receiptMimeType = existing?.receiptMimeType;
    _isPaid = existing?.isPaid ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _vendorController.dispose();
    _amountController.dispose();
    _receiptRefController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({
    required DateTime initialDate,
    required ValueChanged<DateTime> onSelected,
  }) async {
    final safeInitial = initialDate.year < 2015
        ? DateTime(2015)
        : (initialDate.year > 2050 ? DateTime(2050) : initialDate);
    final picked = await showDatePicker(
      context: context,
      initialDate: safeInitial,
      firstDate: DateTime(2015),
      lastDate: DateTime(2050),
    );
    if (picked != null && mounted) {
      onSelected(picked);
    }
  }

  Future<void> _openScannerSheet() async {
    final rawController = TextEditingController();
    final fileNameController = TextEditingController(text: 'scanned-bill.jpg');
    final presets = BillScannerService.demoScanPresets();

    final draft = await showModalBottomSheet<ScannedBillDraft>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            0,
            16,
            MediaQuery.of(sheetContext).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  'Scan Bill / OCR Auto-Fill',
                  style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Choose a sample scan or paste extracted text from an image/PDF bill. You can review and edit all fields before saving.',
                  style: Theme.of(sheetContext).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: presets
                      .map(
                        (preset) => ActionChip(
                          avatar: const Icon(Icons.document_scanner_rounded,
                              size: 16),
                          label: Text(preset.vendor ?? preset.receiptRef),
                          onPressed: () =>
                              Navigator.of(sheetContext).pop(preset),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: fileNameController,
                  decoration: const InputDecoration(
                    labelText: 'Document file name (image or PDF)',
                    prefixIcon: Icon(Icons.attach_file_rounded),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: rawController,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'OCR extracted bill text',
                    hintText:
                        'Paste text containing provider, amount (₹), and due date...',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      final text = rawController.text.trim();
                      if (text.isEmpty) return;
                      final fileName = fileNameController.text.trim().isEmpty
                          ? 'scanned-bill.jpg'
                          : fileNameController.text.trim();
                      final mime = fileName.toLowerCase().endsWith('.pdf')
                          ? 'application/pdf'
                          : 'image/jpeg';
                      Navigator.of(sheetContext).pop(
                        BillScannerService.parseExtractedText(
                          text,
                          fileName: fileName,
                          mimeType: mime,
                        ),
                      );
                    },
                    icon: const Icon(Icons.auto_fix_high_rounded),
                    label: const Text('Extract & Auto-Fill Form'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    rawController.dispose();
    fileNameController.dispose();

    if (draft == null || !mounted) return;
    setState(() {
      if (draft.title != null) _titleController.text = draft.title!;
      if (draft.vendor != null) _vendorController.text = draft.vendor!;
      if (draft.amount != null) {
        _amountController.text = draft.amount == draft.amount!.roundToDouble()
            ? draft.amount!.toStringAsFixed(0)
            : draft.amount!.toStringAsFixed(2);
      }
      if (draft.dueDate != null) _dueDate = draft.dueDate!;
      _category = draft.category;
      _receiptRefController.text = draft.receiptRef;
      _receiptMimeType = draft.receiptMimeType;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Extracted bill fields (${(draft.confidence * 100).round()}% confidence). Please review before saving.',
        ),
      ),
    );
  }

  Future<void> _save() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    if (_billingDate != null &&
        AppFormatters.dateOnly(_dueDate)
            .isBefore(AppFormatters.dateOnly(_billingDate!))) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Due date cannot be earlier than the billing date.'),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    final now = DateTime.now();
    final amount = double.parse(_amountController.text.trim());
    final receiptText = _receiptRefController.text.trim();

    final existing = widget.existingBill;
    final item = BillItem(
      id: existing?.id ?? IdGenerator.next('bill'),
      title: _titleController.text.trim(),
      vendor: _vendorController.text.trim(),
      amount: amount,
      billingDate: _billingDate,
      dueDate: _dueDate,
      category: _category,
      recurrence: _recurrence,
      isPaid: _isPaid,
      paidAt: _isPaid ? (existing?.paidAt ?? now) : null,
      warrantyEndDate: _warrantyEndDate,
      receiptRef: receiptText.isEmpty ? null : receiptText,
      receiptMimeType: receiptText.isEmpty ? null : _receiptMimeType,
      notes: _notesController.text.trim(),
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );

    if (existing == null) {
      await widget.billController.addBill(item);
    } else {
      await widget.billController.updateBill(item);
    }

    if (!mounted) return;
    setState(() => _isSaving = false);
    Navigator.of(context).pop(item);
  }

  @override
  Widget build(BuildContext context) {
    final currency = widget.settingsController.currencySymbol;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Bill' : 'Add Bill'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
              children: <Widget>[
                Card(
                  child: ListTile(
                    leading: Icon(
                      Icons.document_scanner_rounded,
                      color: theme.colorScheme.secondary,
                    ),
                    title: const Text(
                      'Scan Bill / OCR Auto-Fill',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: const Text(
                      'Extract provider, amount & due date from image/PDF text',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: _openScannerSheet,
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _titleController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Bill Name',
                    hintText: 'e.g., Home Electricity Bill',
                    prefixIcon: Icon(Icons.title_rounded),
                  ),
                  validator: (value) {
                    final trimmed = (value ?? '').trim();
                    if (trimmed.length < 2) {
                      return 'Please enter at least 2 characters for the bill name.';
                    }
                    if (trimmed.length > 80) {
                      return 'Bill name must be 80 characters or fewer.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _vendorController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Provider / Vendor',
                    hintText: 'e.g., BESCOM, JioFiber, Tata Play',
                    prefixIcon: Icon(Icons.storefront_rounded),
                  ),
                  validator: (value) {
                    final trimmed = (value ?? '').trim();
                    if (trimmed.length < 2) {
                      return 'Please enter the provider or vendor name.';
                    }
                    if (trimmed.length > 80) {
                      return 'Provider name must be 80 characters or fewer.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _amountController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Amount ($currency)',
                    hintText: '0.00',
                    prefixIcon: const Icon(Icons.currency_rupee_rounded),
                  ),
                  validator: (value) {
                    final parsed = double.tryParse((value ?? '').trim());
                    if (parsed == null || !parsed.isFinite || parsed <= 0) {
                      return 'Enter a valid amount greater than 0.';
                    }
                    if (parsed > 10000000) {
                      return 'Amount must be ₹1,00,00,000 or less.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<BillCategory>(
                  key: ValueKey<BillCategory>(_category),
                  initialValue: _category,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    prefixIcon: Icon(Icons.category_rounded),
                  ),
                  items: BillCategory.values
                      .map(
                        (category) => DropdownMenuItem<BillCategory>(
                          value: category,
                          child: Row(
                            children: <Widget>[
                              Icon(
                                category.icon,
                                size: 18,
                                color: category.color,
                              ),
                              const SizedBox(width: 8),
                              Text(category.label),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) setState(() => _category = value);
                  },
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<Recurrence>(
                  key: ValueKey<Recurrence>(_recurrence),
                  initialValue: _recurrence,
                  decoration: const InputDecoration(
                    labelText: 'Billing Cycle',
                    prefixIcon: Icon(Icons.repeat_rounded),
                  ),
                  items: Recurrence.values
                      .map(
                        (recurrence) => DropdownMenuItem<Recurrence>(
                          value: recurrence,
                          child: Text(recurrence.label),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) setState(() => _recurrence = value);
                  },
                ),
                const SizedBox(height: 14),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _DateFieldTile(
                        label: 'Billing Date',
                        value: _billingDate != null
                            ? AppFormatters.shortDate(_billingDate!)
                            : 'Not set',
                        icon: Icons.calendar_today_rounded,
                        onTap: () => _pickDate(
                          initialDate: _billingDate ?? DateTime.now(),
                          onSelected: (date) =>
                              setState(() => _billingDate = date),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _DateFieldTile(
                        label: 'Due Date',
                        value: AppFormatters.shortDate(_dueDate),
                        icon: Icons.event_rounded,
                        onTap: () => _pickDate(
                          initialDate: _dueDate,
                          onSelected: (date) => setState(() => _dueDate = date),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Card(
                  child: SwitchListTile(
                    value: _isPaid,
                    onChanged: (value) => setState(() => _isPaid = value),
                    title: const Text('Mark as paid'),
                    subtitle: Text(
                      _isPaid
                          ? 'Stored as settled with payment timestamp.'
                          : 'Track as pending until marked paid.',
                    ),
                    secondary: Icon(
                      _isPaid
                          ? Icons.check_circle_rounded
                          : Icons.schedule_rounded,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                _DateFieldTile(
                  label: 'Warranty End Date (optional)',
                  value: _warrantyEndDate != null
                      ? '${AppFormatters.shortDate(_warrantyEndDate!)} • ${AppFormatters.warrantyCountdown(_warrantyEndDate!)}'
                      : 'Tap to add warranty expiry',
                  icon: Icons.verified_user_outlined,
                  trailing: _warrantyEndDate != null
                      ? IconButton(
                          tooltip: 'Clear warranty date',
                          onPressed: () =>
                              setState(() => _warrantyEndDate = null),
                          icon: const Icon(Icons.close_rounded, size: 18),
                        )
                      : null,
                  onTap: () => _pickDate(
                    initialDate: _warrantyEndDate ??
                        DateTime.now().add(const Duration(days: 365)),
                    onSelected: (date) =>
                        setState(() => _warrantyEndDate = date),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: <Widget>[
                    ActionChip(
                      label: const Text('+6 Months'),
                      onPressed: () => setState(
                        () => _warrantyEndDate =
                            DateTime.now().add(const Duration(days: 180)),
                      ),
                    ),
                    ActionChip(
                      label: const Text('+1 Year'),
                      onPressed: () => setState(
                        () => _warrantyEndDate =
                            DateTime.now().add(const Duration(days: 365)),
                      ),
                    ),
                    ActionChip(
                      label: const Text('+2 Years'),
                      onPressed: () => setState(
                        () => _warrantyEndDate =
                            DateTime.now().add(const Duration(days: 730)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _receiptRefController,
                  decoration: const InputDecoration(
                    labelText: 'Receipt Reference (optional)',
                    hintText: 'e.g., BESCOM-DEC-2026.pdf or local file note',
                    prefixIcon: Icon(Icons.attach_file_rounded),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: <Widget>[
                    ChoiceChip(
                      label: const Text('PDF Document'),
                      selected: _receiptMimeType == 'application/pdf',
                      onSelected: (selected) => setState(
                        () => _receiptMimeType =
                            selected ? 'application/pdf' : null,
                      ),
                    ),
                    ChoiceChip(
                      label: const Text('Image Receipt'),
                      selected: _receiptMimeType == 'image/jpeg',
                      onSelected: (selected) => setState(
                        () => _receiptMimeType = selected ? 'image/jpeg' : null,
                      ),
                    ),
                    ChoiceChip(
                      label: const Text('Local Note'),
                      selected: _receiptMimeType == 'text/plain',
                      onSelected: (selected) => setState(
                        () => _receiptMimeType = selected ? 'text/plain' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _notesController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                    hintText: 'Meter reading, plan details, or reminder note...',
                    prefixIcon: Icon(Icons.notes_rounded),
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _isSaving ? null : _save,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_rounded),
                  label: Text(
                    widget.isEditing ? 'Save Changes' : 'Add Bill to BillBox',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DateFieldTile extends StatelessWidget {
  const _DateFieldTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
    this.trailing,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: <Widget>[
              Icon(icon, size: 20, color: theme.colorScheme.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      label,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        ),
      ),
    );
  }
}
