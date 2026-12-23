/// Currency, date, and warranty countdown formatting helpers (no external intl dependency).
abstract final class AppFormatters {
  static const List<String> _shortMonths = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  /// Formats [amount] using Indian digit grouping when [currencySymbol] is `₹`,
  /// otherwise standard 3-digit grouping.
  static String currency(
    double amount, {
    String currencySymbol = '₹',
    int decimals = 0,
  }) {
    final isNegative = amount < 0;
    final absValue = amount.abs();
    final fixed = absValue.toStringAsFixed(decimals);
    final parts = fixed.split('.');
    final intPart = parts[0];
    final grouped = currencySymbol == '₹'
        ? _groupIndian(intPart)
        : _groupWestern(intPart);
    final suffix = decimals > 0 && parts.length > 1 ? '.${parts[1]}' : '';
    final sign = isNegative ? '-' : '';
    return '$sign$currencySymbol$grouped$suffix';
  }

  static String _groupIndian(String digits) {
    if (digits.length <= 3) return digits;
    final lastThree = digits.substring(digits.length - 3);
    var remaining = digits.substring(0, digits.length - 3);
    final chunks = <String>[];
    while (remaining.length > 2) {
      chunks.insert(0, remaining.substring(remaining.length - 2));
      remaining = remaining.substring(0, remaining.length - 2);
    }
    if (remaining.isNotEmpty) {
      chunks.insert(0, remaining);
    }
    return '${chunks.join(',')},$lastThree';
  }

  static String _groupWestern(String digits) {
    if (digits.length <= 3) return digits;
    final buffer = StringBuffer();
    var count = 0;
    for (var i = digits.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(digits[i]);
      count++;
    }
    return buffer.toString().split('').reversed.join();
  }

  /// Formats [date] as `23 Dec 2026`.
  static String shortDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = _shortMonths[date.month - 1];
    return '$day $month ${date.year}';
  }

  /// Formats [date] as `Dec 2026`.
  static String monthYear(DateTime date) {
    return '${_shortMonths[date.month - 1]} ${date.year}';
  }

  /// Truncates a [DateTime] to local midnight for day-level comparisons.
  static DateTime dateOnly(DateTime value) {
    return DateTime(value.year, value.month, value.day);
  }

  /// Returns a concise human-readable countdown relative to [reference].
  static String dueRelative(DateTime dueDate, {DateTime? reference}) {
    final today = dateOnly(reference ?? DateTime.now());
    final target = dateOnly(dueDate);
    final diff = target.difference(today).inDays;

    if (diff == 0) return 'Due today';
    if (diff == 1) return 'Due tomorrow';
    if (diff > 1 && diff <= 30) return 'Due in $diff days';
    if (diff > 30) return 'Due ${shortDate(target)}';
    if (diff == -1) return '1 day overdue';
    return '${diff.abs()} days overdue';
  }

  /// Returns a concise warranty status label with exact remaining days relative to [reference].
  static String warrantyCountdown(DateTime endDate, {DateTime? reference}) {
    final today = dateOnly(reference ?? DateTime.now());
    final target = dateOnly(endDate);
    final diff = target.difference(today).inDays;

    if (diff < 0) {
      final ago = diff.abs();
      return ago == 1 ? 'Expired 1 day ago' : 'Expired $ago days ago';
    }
    if (diff == 0) return 'Expires today';
    if (diff == 1) return '1 day remaining';
    return '$diff days remaining';
  }
}
