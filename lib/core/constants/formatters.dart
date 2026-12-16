import 'package:intl/intl.dart';

class Formatters {
  static final _price = NumberFormat('#,##0', 'en_US');
  static String rwf(int amount) => 'RWF ${_price.format(amount)}';
  static String date(DateTime d) => DateFormat('MMM d, yyyy • HH:mm').format(d);
}
