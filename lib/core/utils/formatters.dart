import 'package:intl/intl.dart';

class AppFormatters {
  static final NumberFormat _currency = NumberFormat.currency(
    locale: 'tr_TR',
    symbol: '₺',
    decimalDigits: 2,
  );
  static final DateFormat _shortDate = DateFormat('dd.MM.yyyy');

  static String currency(double value) => _currency.format(value);
  static String date(DateTime dt) => _shortDate.format(dt);
  static String area(double sqm) => '${sqm.toStringAsFixed(2)} m²';
}
