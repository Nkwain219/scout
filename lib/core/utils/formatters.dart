import 'package:intl/intl.dart';

class AppFormatters {
  AppFormatters._();

  // CFA Franc (XAF) formatter — no decimals, thousands separator
  static final _xafFormatter = NumberFormat('#,###', 'en_US');

  static final _numberFormatter = NumberFormat('#,###');

  /// Format sale price as XAF: XAF 45,000,000
  static String formatPrice(double price) {
    if (price >= 1000000) {
      final m = price / 1000000;
      final formatted = m == m.truncateToDouble()
          ? '${m.toInt()}M'
          : '${m.toStringAsFixed(1)}M';
      return 'FCFA $formatted';
    }
    return 'FCFA ${_xafFormatter.format(price)}';
  }

  /// Format price compactly: FCFA 45M or FCFA 150K
  static String formatPriceCompact(double price) {
    if (price >= 1000000) {
      final m = price / 1000000;
      final formatted = m == m.truncateToDouble()
          ? '${m.toInt()}M'
          : '${m.toStringAsFixed(1)}M';
      return 'FCFA $formatted';
    }
    if (price >= 1000) {
      return 'FCFA ${(price / 1000).toStringAsFixed(0)}K';
    }
    return 'FCFA ${_xafFormatter.format(price)}';
  }

  /// Format number with commas: 1,500
  static String formatNumber(num number) {
    return _numberFormatter.format(number);
  }

  /// Format square metres: 120 m²
  static String formatSqft(double sqft) {
    // Convert sqft → m² for Cameroonian users (1 sqft ≈ 0.0929 m²)
    final sqm = sqft * 0.0929;
    if (sqm >= 1) {
      return '${sqm.toStringAsFixed(0)} m²';
    }
    return '${_numberFormatter.format(sqft)} sqft';
  }

  /// Format date: Feb 18, 2026
  static String formatDate(DateTime date) {
    return DateFormat('MMM d, yyyy').format(date);
  }

  /// Format date short: Feb 18
  static String formatDateShort(DateTime date) {
    return DateFormat('MMM d').format(date);
  }

  /// Format time: 9:00 AM
  static String formatTime(DateTime time) {
    return DateFormat('h:mm a').format(time);
  }

  /// Format date and time: Feb 18, 2026 at 9:00 AM
  static String formatDateTime(DateTime dateTime) {
    return DateFormat('MMM d, yyyy \'at\' h:mm a').format(dateTime);
  }

  /// Format relative time: 2 hours ago, Yesterday, etc.
  static String formatRelativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final diff = now.difference(dateTime);

    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return formatDate(dateTime);
  }

  /// Format Cameroon phone number: +237 6xx xxx xxx
  static String formatPhone(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 9) {
      return '+237 ${digits.substring(0, 3)} ${digits.substring(3, 6)} ${digits.substring(6)}';
    }
    if (digits.length == 12 && digits.startsWith('237')) {
      final local = digits.substring(3);
      return '+237 ${local.substring(0, 3)} ${local.substring(3, 6)} ${local.substring(6)}';
    }
    return phone;
  }

  /// Format monthly rent: FCFA 150,000/mo
  static String formatRentPrice(double price) {
    return '${formatPrice(price)}/mo';
  }
}
