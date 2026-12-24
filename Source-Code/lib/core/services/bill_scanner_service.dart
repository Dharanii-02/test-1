import '../../data/models/bill_category.dart';

/// Extracted fields from a scanned bill image or PDF ready for user review.
class ScannedBillDraft {
  const ScannedBillDraft({
    required this.title,
    required this.vendor,
    required this.amount,
    required this.dueDate,
    required this.category,
    required this.receiptRef,
    required this.receiptMimeType,
    required this.rawText,
    required this.confidence,
  });

  final String? title;
  final String? vendor;
  final double? amount;
  final DateTime? dueDate;
  final BillCategory category;
  final String receiptRef;
  final String receiptMimeType;
  final String rawText;
  /// Rough extraction completeness score from 0.0 to 1.0.
  final double confidence;
}

/// Pure-Dart OCR text parser for household utility bills and invoices.
///
/// Swap the text source to `google_mlkit_text_recognition` (images) or a PDF
/// text extractor on device builds while reusing [parseExtractedText].
abstract final class BillScannerService {
  static final RegExp _amountRegex = RegExp(
    r'(?:total|amount\s*due|payable|net\s*amount|bill\s*amount|rs\.?|inr|₹)\s*[:\-]?\s*([0-9][0-9,]*(?:\.[0-9]{1,2})?)',
    caseSensitive: false,
  );

  static final RegExp _fallbackCurrencyRegex = RegExp(
    r'(?:₹|rs\.?|inr)\s*([0-9][0-9,]*(?:\.[0-9]{1,2})?)',
    caseSensitive: false,
  );

  static final RegExp _dueDateRegex = RegExp(
    r'(?:due\s*date|pay\s*by|last\s*date|valid\s*till)[:\s\-]*([0-9]{1,2}[\/\-\.][0-9]{1,2}[\/\-\.][0-9]{2,4}|[0-9]{1,2}\s+[A-Za-z]{3,9}\s+[0-9]{4})',
    caseSensitive: false,
  );

  static const Map<String, int> _monthMap = <String, int>{
    'jan': 1,
    'feb': 2,
    'mar': 3,
    'apr': 4,
    'may': 5,
    'jun': 6,
    'jul': 7,
    'aug': 8,
    'sep': 9,
    'oct': 10,
    'nov': 11,
    'dec': 12,
  };

  /// Built-in sample OCR payloads so scanning & review flow can be demonstrated offline.
  static List<ScannedBillDraft> demoScanPresets({DateTime? reference}) {
    final now = reference ?? DateTime.now();
    final d1 = DateTime(now.year, now.month, now.day + 5);
    final d2 = DateTime(now.year, now.month, now.day + 9);
    return <ScannedBillDraft>[
      parseExtractedText(
        'BESCOM Electricity Tax Invoice\nConsumer ID: 45881209\nUnits: 465 kWh\nTotal Amount Due: ₹2,890.00\nDue Date: ${_fmtInput(d1)}',
        fileName: 'BESCOM-Scan-2026.jpg',
        mimeType: 'image/jpeg',
      ),
      parseExtractedText(
        'Airtel Xstream Broadband Fiber\nPlan: Entertainment 200 Mbps\nAmount Payable: Rs. 1,179\nPay By: ${_fmtInput(d2)}',
        fileName: 'Airtel-Fiber-Invoice.pdf',
        mimeType: 'application/pdf',
      ),
    ];
  }

  static ScannedBillDraft parseExtractedText(
    String rawText, {
    required String fileName,
    String mimeType = 'image/jpeg',
  }) {
    final cleaned = rawText.trim();
    final amount = _extractAmount(cleaned);
    final dueDate = _extractDueDate(cleaned);
    final category = _inferCategory(cleaned);
    final vendor = _extractVendor(cleaned, category);
    final title = vendor != null ? '$vendor ${category.label} Bill' : null;

    var hits = 0;
    if (vendor != null) hits++;
    if (amount != null) hits++;
    if (dueDate != null) hits++;
    if (category != BillCategory.other) hits++;

    return ScannedBillDraft(
      title: title,
      vendor: vendor,
      amount: amount,
      dueDate: dueDate,
      category: category,
      receiptRef: fileName.trim(),
      receiptMimeType: mimeType,
      rawText: cleaned,
      confidence: hits / 4.0,
    );
  }

  static double? _extractAmount(String text) {
    final match = _amountRegex.firstMatch(text) ??
        _fallbackCurrencyRegex.firstMatch(text);
    if (match == null) return null;
    final numeric = match.group(1)?.replaceAll(',', '');
    if (numeric == null) return null;
    final parsed = double.tryParse(numeric);
    return (parsed != null && parsed > 0) ? parsed : null;
  }

  static DateTime? _extractDueDate(String text) {
    final match = _dueDateRegex.firstMatch(text);
    if (match == null) return null;
    final token = (match.group(1) ?? '').trim();

    final slashParts = token.split(RegExp(r'[\/\-\.]'));
    if (slashParts.length == 3) {
      final day = int.tryParse(slashParts[0]);
      final month = int.tryParse(slashParts[1]);
      var year = int.tryParse(slashParts[2]);
      if (day != null && month != null && year != null) {
        if (year < 100) year += 2000;
        if (month >= 1 && month <= 12 && day >= 1 && day <= 31) {
          return DateTime(year, month, day);
        }
      }
    }

    final wordParts = token.split(RegExp(r'\s+'));
    if (wordParts.length == 3) {
      final day = int.tryParse(wordParts[0]);
      final monthKey = wordParts[1].toLowerCase().substring(0, 3);
      final month = _monthMap[monthKey];
      final year = int.tryParse(wordParts[2]);
      if (day != null && month != null && year != null) {
        return DateTime(year, month, day);
      }
    }
    return null;
  }

  static BillCategory _inferCategory(String text) {
    final lower = text.toLowerCase();
    if (lower.contains('electric') ||
        lower.contains('bescom') ||
        lower.contains('tata power') ||
        lower.contains('kwh') ||
        lower.contains('electricity')) {
      return BillCategory.electricity;
    }
    if (lower.contains('water') || lower.contains('bwssb')) {
      return BillCategory.water;
    }
    if (lower.contains('gas') ||
        lower.contains('indane') ||
        lower.contains('mahanagar') ||
        lower.contains('lpg')) {
      return BillCategory.gas;
    }
    if (lower.contains('broadband') ||
        lower.contains('fiber') ||
        lower.contains('airtel') ||
        lower.contains('jiofiber') ||
        lower.contains('act fibernet')) {
      return BillCategory.broadband;
    }
    if (lower.contains('dth') ||
        lower.contains('tata play') ||
        lower.contains('dish tv')) {
      return BillCategory.dth;
    }
    if (lower.contains('property tax') ||
        lower.contains('bbmp') ||
        lower.contains('municipal')) {
      return BillCategory.propertyTax;
    }
    return BillCategory.other;
  }

  static String? _extractVendor(String text, BillCategory category) {
    const knownVendors = <String>[
      'BESCOM',
      'Tata Power',
      'Adani Electricity',
      'BWSSB',
      'Mahanagar Gas',
      'Indane',
      'JioFiber',
      'Airtel Xstream',
      'ACT Fibernet',
      'Tata Play',
      'Dish TV',
      'BBMP Revenue',
      'BBMP',
    ];
    final lower = text.toLowerCase();
    for (final vendor in knownVendors) {
      if (lower.contains(vendor.toLowerCase())) return vendor;
    }
    final firstLine = text
        .split('\n')
        .map((line) => line.trim())
        .firstWhere((line) => line.isNotEmpty, orElse: () => '');
    if (firstLine.isNotEmpty) {
      final words = firstLine.split(RegExp(r'\s+'));
      return words.take(2).join(' ');
    }
    return category == BillCategory.other ? null : category.label;
  }

  static String _fmtInput(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    return '$d/$m/${date.year}';
  }
}
