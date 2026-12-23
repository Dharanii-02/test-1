import 'package:flutter/material.dart';

/// Semantic status colors shared across light and dark themes.
@immutable
class BillStatusColors extends ThemeExtension<BillStatusColors> {
  const BillStatusColors({
    required this.paid,
    required this.paidContainer,
    required this.upcoming,
    required this.upcomingContainer,
    required this.overdue,
    required this.overdueContainer,
    required this.expiring,
    required this.expiringContainer,
  });

  final Color paid;
  final Color paidContainer;
  final Color upcoming;
  final Color upcomingContainer;
  final Color overdue;
  final Color overdueContainer;
  final Color expiring;
  final Color expiringContainer;

  static const BillStatusColors light = BillStatusColors(
    paid: Color(0xFF15803D),
    paidContainer: Color(0xFFDCFCE7),
    upcoming: Color(0xFFB45309),
    upcomingContainer: Color(0xFFFEF3C7),
    overdue: Color(0xFFB91C1C),
    overdueContainer: Color(0xFFFEE2E2),
    expiring: Color(0xFFC2410C),
    expiringContainer: Color(0xFFFFEDD5),
  );

  static const BillStatusColors dark = BillStatusColors(
    paid: Color(0xFF4ADE80),
    paidContainer: Color(0xFF14532D),
    upcoming: Color(0xFFFBBF24),
    upcomingContainer: Color(0xFF78350F),
    overdue: Color(0xFFF87171),
    overdueContainer: Color(0xFF7F1D1D),
    expiring: Color(0xFFFB923C),
    expiringContainer: Color(0xFF7C2D12),
  );

  @override
  BillStatusColors copyWith({
    Color? paid,
    Color? paidContainer,
    Color? upcoming,
    Color? upcomingContainer,
    Color? overdue,
    Color? overdueContainer,
    Color? expiring,
    Color? expiringContainer,
  }) {
    return BillStatusColors(
      paid: paid ?? this.paid,
      paidContainer: paidContainer ?? this.paidContainer,
      upcoming: upcoming ?? this.upcoming,
      upcomingContainer: upcomingContainer ?? this.upcomingContainer,
      overdue: overdue ?? this.overdue,
      overdueContainer: overdueContainer ?? this.overdueContainer,
      expiring: expiring ?? this.expiring,
      expiringContainer: expiringContainer ?? this.expiringContainer,
    );
  }

  @override
  BillStatusColors lerp(ThemeExtension<BillStatusColors>? other, double t) {
    if (other is! BillStatusColors) return this;
    return BillStatusColors(
      paid: Color.lerp(paid, other.paid, t) ?? paid,
      paidContainer:
          Color.lerp(paidContainer, other.paidContainer, t) ?? paidContainer,
      upcoming: Color.lerp(upcoming, other.upcoming, t) ?? upcoming,
      upcomingContainer:
          Color.lerp(upcomingContainer, other.upcomingContainer, t) ??
              upcomingContainer,
      overdue: Color.lerp(overdue, other.overdue, t) ?? overdue,
      overdueContainer:
          Color.lerp(overdueContainer, other.overdueContainer, t) ??
              overdueContainer,
      expiring: Color.lerp(expiring, other.expiring, t) ?? expiring,
      expiringContainer:
          Color.lerp(expiringContainer, other.expiringContainer, t) ??
              expiringContainer,
    );
  }
}

/// BillBox Material 3 theme palette: deep teal primary, white surfaces, indigo accent.
abstract final class AppTheme {
  static const Color primaryTeal = Color(0xFF0F766E);
  static const Color accentIndigo = Color(0xFF4F46E5);
  static const Color lightBackground = Color(0xFFF6F8F8);
  static const Color darkBackground = Color(0xFF0D1414);
  static const Color darkSurface = Color(0xFF151F1F);

  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: primaryTeal,
      brightness: Brightness.light,
      primary: primaryTeal,
      secondary: accentIndigo,
      surface: Colors.white,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBackground: lightBackground,
      cardColor: Colors.white,
      statusColors: BillStatusColors.light,
    );
  }

  static ThemeData dark() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: primaryTeal,
      brightness: Brightness.dark,
      secondary: const Color(0xFF818CF8),
      surface: darkSurface,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBackground: darkBackground,
      cardColor: darkSurface,
      statusColors: BillStatusColors.dark,
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required Color scaffoldBackground,
    required Color cardColor,
    required BillStatusColors statusColors,
  }) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBackground,
    );

    return base.copyWith(
      extensions: <ThemeExtension<dynamic>>[statusColors],
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: scaffoldBackground,
        foregroundColor: colorScheme.onSurface,
        titleTextStyle: base.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: colorScheme.onSurface,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.55),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.error),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cardColor,
        elevation: 3,
        indicatorColor: colorScheme.primary.withValues(alpha: 0.14),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected
                ? colorScheme.primary
                : colorScheme.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected
                ? colorScheme.primary
                : colorScheme.onSurfaceVariant,
          );
        }),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

extension BillStatusColorsX on BuildContext {
  BillStatusColors get statusColors =>
      Theme.of(this).extension<BillStatusColors>() ?? BillStatusColors.light;
}
