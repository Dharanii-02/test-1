import '../models/bill_category.dart';
import '../models/bill_item.dart';
import '../models/payment_record.dart';

/// Realistic sample Indian household bills and warranty records for first run.
List<BillItem> buildSeedBills({DateTime? reference}) {
  final now = reference ?? DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  DateTime daysFromToday(int offset) =>
      DateTime(today.year, today.month, today.day + offset);

  return <BillItem>[
    BillItem(
      id: 'seed_electricity_01',
      title: 'Home Electricity Bill',
      vendor: 'BESCOM',
      amount: 2480,
      billingDate: daysFromToday(-18),
      dueDate: daysFromToday(-2),
      category: BillCategory.electricity,
      recurrence: Recurrence.monthly,
      isPaid: false,
      receiptRef: 'BESCOM-DEC-2026.pdf',
      notes: 'Meter reading: 412 units consumed this cycle.',
      createdAt: daysFromToday(-18),
      updatedAt: daysFromToday(-2),
    ),
    BillItem(
      id: 'seed_broadband_02',
      title: 'Fiber Broadband Plan',
      vendor: 'JioFiber',
      amount: 999,
      billingDate: daysFromToday(-12),
      dueDate: daysFromToday(3),
      category: BillCategory.broadband,
      recurrence: Recurrence.monthly,
      isPaid: false,
      receiptRef: 'JioFiber-150Mbps.pdf',
      notes: '150 Mbps unlimited family plan.',
      createdAt: daysFromToday(-12),
      updatedAt: daysFromToday(-12),
    ),
    BillItem(
      id: 'seed_gas_03',
      title: 'Piped Cooking Gas',
      vendor: 'Mahanagar Gas',
      amount: 645,
      billingDate: daysFromToday(-10),
      dueDate: daysFromToday(6),
      category: BillCategory.gas,
      recurrence: Recurrence.monthly,
      isPaid: false,
      notes: 'Bi-monthly reading adjusted for kitchen line.',
      createdAt: daysFromToday(-10),
      updatedAt: daysFromToday(-10),
    ),
    BillItem(
      id: 'seed_water_04',
      title: 'Municipal Water Supply',
      vendor: 'BWSSB',
      amount: 420,
      billingDate: daysFromToday(-20),
      dueDate: daysFromToday(-5),
      category: BillCategory.water,
      recurrence: Recurrence.monthly,
      isPaid: true,
      paidAt: daysFromToday(-7),
      receiptRef: 'BWSSB-Receipt-Nov.jpg',
      notes: 'Paid via UPI autopay.',
      createdAt: daysFromToday(-20),
      updatedAt: daysFromToday(-7),
    ),
    BillItem(
      id: 'seed_dth_05',
      title: 'Living Room DTH Pack',
      vendor: 'Tata Play',
      amount: 549,
      billingDate: daysFromToday(-15),
      dueDate: daysFromToday(11),
      category: BillCategory.dth,
      recurrence: Recurrence.monthly,
      isPaid: true,
      paidAt: daysFromToday(-11),
      notes: 'HD Family Sports + News bundle.',
      createdAt: daysFromToday(-15),
      updatedAt: daysFromToday(-11),
    ),
    BillItem(
      id: 'seed_property_tax_06',
      title: 'Annual Property Tax',
      vendor: 'BBMP Revenue',
      amount: 14800,
      billingDate: daysFromToday(-30),
      dueDate: daysFromToday(24),
      category: BillCategory.propertyTax,
      recurrence: Recurrence.yearly,
      isPaid: false,
      receiptRef: 'BBMP-SAS-2026.pdf',
      notes: 'Includes 5% early-payment rebate if cleared before due date.',
      createdAt: daysFromToday(-30),
      updatedAt: daysFromToday(-30),
    ),
    BillItem(
      id: 'seed_other_ac_warranty_07',
      title: 'Inverter AC Annual Service',
      vendor: 'Daikin Care',
      amount: 3200,
      billingDate: daysFromToday(-40),
      dueDate: daysFromToday(-35),
      category: BillCategory.other,
      recurrence: Recurrence.yearly,
      isPaid: true,
      paidAt: daysFromToday(-35),
      warrantyEndDate: daysFromToday(22),
      receiptRef: 'Daikin-AMC-Receipt.pdf',
      notes: 'Extended compressor & coil warranty expiring soon.',
      createdAt: daysFromToday(-40),
      updatedAt: daysFromToday(-35),
    ),
    BillItem(
      id: 'seed_other_ro_warranty_08',
      title: 'Water Purifier Filter Kit',
      vendor: 'Kent Service',
      amount: 2150,
      billingDate: daysFromToday(-90),
      dueDate: daysFromToday(-85),
      category: BillCategory.other,
      recurrence: Recurrence.yearly,
      isPaid: true,
      paidAt: daysFromToday(-85),
      warrantyEndDate: daysFromToday(275),
      receiptRef: 'Kent-Filter-Invoice.jpg',
      notes: '1-year parts warranty covering UV lamp and RO membrane.',
      createdAt: daysFromToday(-90),
      updatedAt: daysFromToday(-85),
    ),
    BillItem(
      id: 'seed_other_fridge_09',
      title: 'Refrigerator Stabilizer',
      vendor: 'V-Guard',
      amount: 1899,
      billingDate: daysFromToday(-400),
      dueDate: daysFromToday(-395),
      category: BillCategory.other,
      recurrence: Recurrence.none,
      isPaid: true,
      paidAt: daysFromToday(-395),
      warrantyEndDate: daysFromToday(-35),
      receiptRef: 'VGuard-Invoice.jpg',
      notes: 'Standard 12-month manufacturer warranty.',
      createdAt: daysFromToday(-400),
      updatedAt: daysFromToday(-395),
    ),
  ];
}

/// Builds initial payment history entries corresponding to already-paid seed bills.
List<PaymentRecord> buildSeedPayments(List<BillItem> bills) {
  return bills
      .where((bill) => bill.isPaid)
      .map(
        (bill) => PaymentRecord(
          id: 'pay_${bill.id}',
          billId: bill.id,
          billTitle: bill.title,
          vendor: bill.vendor,
          category: bill.category,
          amount: bill.amount,
          paidAt: bill.paidAt ?? bill.dueDate,
          dueDate: bill.dueDate,
          note: bill.notes,
        ),
      )
      .toList()
    ..sort((a, b) => b.paidAt.compareTo(a.paidAt));
}
