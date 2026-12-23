import 'package:billbox/data/models/app_settings.dart';
import 'package:billbox/data/models/bill_category.dart';
import 'package:billbox/data/models/bill_item.dart';
import 'package:billbox/data/models/payment_record.dart';
import 'package:billbox/data/repositories/bill_repository.dart';
import 'package:billbox/state/bill_controller.dart';
import 'package:flutter_test/flutter_test.dart';

class _InMemoryBillRepository implements BillRepository {
  List<BillItem> storedBills = <BillItem>[];
  List<PaymentRecord> storedPayments = <PaymentRecord>[];
  AppSettings storedSettings = const AppSettings();

  @override
  Future<List<BillItem>> loadBills() async => List<BillItem>.from(storedBills);

  @override
  Future<void> saveBills(List<BillItem> bills) async {
    storedBills = List<BillItem>.from(bills);
  }

  @override
  Future<List<PaymentRecord>> loadPayments() async =>
      List<PaymentRecord>.from(storedPayments);

  @override
  Future<void> savePayments(List<PaymentRecord> payments) async {
    storedPayments = List<PaymentRecord>.from(payments);
  }

  @override
  Future<AppSettings> loadSettings() async => storedSettings;

  @override
  Future<void> saveSettings(AppSettings settings) async {
    storedSettings = settings;
  }
}

void main() {
  late _InMemoryBillRepository repository;
  late BillController controller;

  setUp(() {
    repository = _InMemoryBillRepository();
    controller = BillController(repository);
  });

  test('seeds realistic sample bills and payment history on first launch',
      () async {
    await controller.initialize(seedIfEmpty: true);

    expect(controller.bills, isNotEmpty);
    expect(controller.payments, isNotEmpty);
    expect(repository.storedBills.length, controller.bills.length);
    expect(repository.storedPayments.length, controller.payments.length);
    expect(controller.totalAmount, greaterThan(0));
  });

  test('supports full CRUD lifecycle and persists across reopen', () async {
    final now = DateTime(2026, 12, 23);
    final newBill = BillItem(
      id: 'test_1',
      title: 'Broadband Fiber',
      vendor: 'ACT Fibernet',
      amount: 1199,
      dueDate: now.add(const Duration(days: 5)),
      category: BillCategory.broadband,
      recurrence: Recurrence.monthly,
      isPaid: false,
      createdAt: now,
      updatedAt: now,
    );

    await controller.addBill(newBill);
    expect(controller.bills.length, 1);
    expect(controller.findById('test_1')?.vendor, 'ACT Fibernet');

    await controller.updateBill(newBill.copyWith(amount: 1299));
    expect(controller.findById('test_1')?.amount, 1299);

    // Simulate reopening the app with a brand-new controller.
    final reopened = BillController(repository);
    await reopened.initialize(seedIfEmpty: false);
    expect(reopened.bills.length, 1);
    expect(reopened.findById('test_1')?.amount, 1299);

    await reopened.deleteBill('test_1');
    expect(reopened.bills, isEmpty);
  });

  test('filters by all, unpaid, upcoming, overdue, paid, category, and query',
      () async {
    final ref = DateTime(2026, 12, 23);
    final bills = <BillItem>[
      BillItem(
        id: 'overdue_1',
        title: 'Electricity',
        vendor: 'BESCOM',
        amount: 2000,
        dueDate: DateTime(2026, 12, 18),
        category: BillCategory.electricity,
        recurrence: Recurrence.monthly,
        isPaid: false,
        createdAt: ref,
        updatedAt: ref,
      ),
      BillItem(
        id: 'upcoming_1',
        title: 'Fiber Net',
        vendor: 'JioFiber',
        amount: 999,
        dueDate: DateTime(2026, 12, 28),
        category: BillCategory.broadband,
        recurrence: Recurrence.monthly,
        isPaid: false,
        createdAt: ref,
        updatedAt: ref,
      ),
      BillItem(
        id: 'paid_1',
        title: 'Water Supply',
        vendor: 'BWSSB',
        amount: 420,
        dueDate: DateTime(2026, 12, 15),
        category: BillCategory.water,
        recurrence: Recurrence.monthly,
        isPaid: true,
        paidAt: DateTime(2026, 12, 14),
        createdAt: ref,
        updatedAt: ref,
      ),
      BillItem(
        id: 'next_month_1',
        title: 'Annual Tax',
        vendor: 'BBMP',
        amount: 14000,
        dueDate: DateTime(2027, 1, 10),
        category: BillCategory.propertyTax,
        recurrence: Recurrence.yearly,
        isPaid: false,
        createdAt: ref,
        updatedAt: ref,
      ),
    ];

    for (final bill in bills) {
      await controller.addBill(bill);
    }

    expect(controller.filterBills(filter: BillFilter.all, reference: ref).length, 4);
    expect(controller.filterBills(filter: BillFilter.unpaid, reference: ref).length, 3);
    expect(controller.filterBills(filter: BillFilter.overdue, reference: ref).length, 1);
    expect(controller.filterBills(filter: BillFilter.upcoming, reference: ref).length, 2);
    expect(controller.filterBills(filter: BillFilter.paid, reference: ref).length, 1);
    expect(
      controller.filterBills(category: BillCategory.broadband, query: 'jio', reference: ref).length,
      1,
    );

    expect(controller.totalPaidAmount, 420);
    expect(controller.totalPendingAmount, 16999);
    expect(controller.monthlyTotalAmount(reference: ref), 3419);
    expect(controller.monthlyPaidAmount(reference: ref), 420);
    expect(controller.monthlyPendingAmount(reference: ref), 2999);
  });

  test('prevents duplicate payment records and duplicate recurring cycles',
      () async {
    final now = DateTime(2026, 12, 23);
    final gasBill = BillItem(
      id: 'gas_1',
      title: 'Piped Gas',
      vendor: 'Mahanagar Gas',
      amount: 645,
      dueDate: now,
      category: BillCategory.gas,
      recurrence: Recurrence.monthly,
      isPaid: false,
      createdAt: now,
      updatedAt: now,
    );
    await controller.addBill(gasBill);

    final createdNext = await controller.togglePaid(
      'gas_1',
      scheduleNextCycle: true,
      paymentDate: now,
    );
    expect(createdNext, isNotNull);
    expect(controller.findById('gas_1')?.isPaid, isTrue);
    expect(controller.bills.length, 2);
    expect(controller.paymentsForBill('gas_1').length, 1);

    // Toggling unpaid then paid again must NOT duplicate either the cycle or payment record.
    await controller.togglePaid('gas_1');
    final duplicateAttempt = await controller.togglePaid(
      'gas_1',
      scheduleNextCycle: true,
      paymentDate: now,
    );
    expect(duplicateAttempt, isNull);
    expect(controller.bills.length, 2);
    expect(controller.paymentsForBill('gas_1').length, 1);
  });
}
