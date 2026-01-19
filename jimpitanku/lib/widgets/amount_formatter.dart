import 'package:intl/intl.dart';
import '../utils/constants.dart';

class AmountFormatter {
  static String formatCurrency(double amount) {
    final format = NumberFormat.currency(
      locale: AppConstants.locale,
      symbol: AppConstants.currencySymbol,
      decimalDigits: 0,
    );
    return format.format(amount);
  }

  static String formatCompact(double amount) {
    if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}jt';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)}rb';
    }
    return '${amount.toInt()}rb';
  }

  static String formatCompactWithSymbol(double amount) {
    if (amount >= 1000000) {
      return '${AppConstants.currencySymbol} ${(amount / 1000000).toStringAsFixed(1)}jt';
    } else if (amount >= 1000) {
      return '${AppConstants.currencySymbol} ${(amount / 1000).toStringAsFixed(1)}rb';
    }
    return '${AppConstants.currencySymbol} ${amount.toInt()}rb';
  }
}
