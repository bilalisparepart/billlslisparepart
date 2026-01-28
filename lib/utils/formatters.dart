import 'package:intl/intl.dart';

class AppFormatters {
  static final NumberFormat currency = NumberFormat.currency(
    symbol: '\$',
    decimalDigits: 2,
  );

  static final DateFormat date = DateFormat('MMM d, yyyy');
  static final DateFormat dateTime = DateFormat('MMM d, yyyy h:mm a');

  static String toCurrency(double amount) {
    return currency.format(amount);
  }

  static String toDate(DateTime date) {
    return AppFormatters.date.format(date);
  }
  
  static String toDateTime(DateTime date) {
    return AppFormatters.dateTime.format(date);
  }
}
