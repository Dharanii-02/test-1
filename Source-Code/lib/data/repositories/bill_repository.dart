import '../models/app_settings.dart';
import '../models/bill_item.dart';
import '../models/payment_record.dart';

/// Persistence contract so storage backends can be swapped without UI changes.
abstract class BillRepository {
  Future<List<BillItem>> loadBills();
  Future<void> saveBills(List<BillItem> bills);
  Future<List<PaymentRecord>> loadPayments();
  Future<void> savePayments(List<PaymentRecord> payments);
  Future<AppSettings> loadSettings();
  Future<void> saveSettings(AppSettings settings);
}
