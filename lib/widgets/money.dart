import 'package:intl/intl.dart';

final _fmt = NumberFormat.currency(locale: 'en_US', symbol: '\$');

/// Formats a money value (num or numeric String) as USD currency.
String money(dynamic value) {
  final n = value is num ? value : double.tryParse('${value ?? 0}') ?? 0;
  return _fmt.format(n);
}
