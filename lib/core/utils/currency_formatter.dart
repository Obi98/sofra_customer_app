import 'package:intl/intl.dart';
import '../constants/app_constants.dart';

class CurrencyFormatter {
  static final NumberFormat _formatter = NumberFormat("#,##0.00", "en_US");

  static String format(num amount, {bool includeSymbol = true}) {
    final formatted = _formatter.format(amount);
    if (!includeSymbol) return formatted;
    return '$formatted ${AppConstants.currency}';
  }
}
