import 'package:billbox/app.dart';
import 'package:billbox/data/models/app_settings.dart';
import 'package:billbox/data/models/bill_item.dart';
import 'package:billbox/data/models/payment_record.dart';
import 'package:billbox/data/repositories/bill_repository.dart';
import 'package:billbox/state/bill_controller.dart';
import 'package:billbox/state/settings_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeRepository implements BillRepository {
  List<BillItem> bills = <BillItem>[];
  List<PaymentRecord> payments = <PaymentRecord>[];
  AppSettings settings = const AppSettings();

  @override
  Future<List<BillItem>> loadBills() async => bills;

  @override
  Future<void> saveBills(List<BillItem> updated) async {
    bills = List<BillItem>.from(updated);
  }

  @override
  Future<List<PaymentRecord>> loadPayments() async => payments;

  @override
  Future<void> savePayments(List<PaymentRecord> updated) async {
    payments = List<PaymentRecord>.from(updated);
  }

  @override
  Future<AppSettings> loadSettings() async => settings;

  @override
  Future<void> saveSettings(AppSettings updated) async {
    settings = updated;
  }
}

void main() {
  Future<BillController> pumpBillBox(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repo = _FakeRepository();
    final settingsController = SettingsController(repo);
    final billController = BillController(repo);

    await settingsController.initialize();
    await billController.initialize(seedIfEmpty: true);

    await tester.pumpWidget(
      BillBoxApp(
        billController: billController,
        settingsController: settingsController,
      ),
    );
    await tester.pumpAndSettle();
    return billController;
  }

  testWidgets('navigates across all 4 tabs and switches theme in Settings',
      (WidgetTester tester) async {
    await pumpBillBox(tester);

    expect(find.text('BillBox'), findsOneWidget);
    expect(find.text('This Month Total'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Upcoming Bills'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Upcoming Bills'), findsOneWidget);

    await tester.tap(find.text('Bills'));
    await tester.pumpAndSettle();
    expect(find.text('Unpaid'), findsOneWidget);
    expect(find.text('All Categories'), findsOneWidget);

    await tester.tap(find.text('Vault'));
    await tester.pumpAndSettle();
    expect(find.text('Expiring Soon'), findsWidgets);

    await tester.tap(find.text('Insights'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Spending by Category'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Spending by Category'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Payment History'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Payment History'), findsOneWidget);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('validates and adds a new household bill from FAB',
      (WidgetTester tester) async {
    final controller = await pumpBillBox(tester);
    final initialCount = controller.bills.length;

    await tester.tap(find.text('Add Bill'));
    await tester.pumpAndSettle();

    final formScrollable = find.byType(Scrollable).first;

    // Empty submit shows validation errors.
    await tester.scrollUntilVisible(
      find.text('Add Bill to BillBox'),
      300,
      scrollable: formScrollable,
    );
    await tester.tap(find.text('Add Bill to BillBox'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Please enter at least 2 characters for the bill name.'),
      -300,
      scrollable: formScrollable,
    );
    expect(
      find.text('Please enter at least 2 characters for the bill name.'),
      findsOneWidget,
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Bill Name'),
      'Kitchen Gas Cylinder',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Provider / Vendor'),
      'Indane Gas',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Amount (₹)'),
      '915',
    );

    await tester.scrollUntilVisible(
      find.text('Add Bill to BillBox'),
      300,
      scrollable: formScrollable,
    );
    await tester.tap(find.text('Add Bill to BillBox'));
    await tester.pumpAndSettle();

    expect(controller.bills.length, initialCount + 1);
    expect(
      controller.bills.any((bill) => bill.title == 'Kitchen Gas Cylinder'),
      isTrue,
    );
  });
}
