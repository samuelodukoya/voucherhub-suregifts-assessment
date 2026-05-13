import 'package:intl/intl.dart';

final _numberFormat = NumberFormat('#,##0.##');
final _dateFormat = DateFormat('d MMM yyyy, h:mm a');

String money(double value, String currency) {
  final cleanCurrency = currency.trim().isEmpty ? 'NGN' : currency.trim();
  return '$cleanCurrency ${_numberFormat.format(value)}';
}

String compactMoney(double value, String currency) => money(value, currency);

String amountOptionsLabel({
  required List<double> denominations,
  required double minValue,
  required double maxValue,
  required String currency,
}) {
  if (denominations.isNotEmpty) {
    return denominations
        .take(3)
        .map((value) => money(value, currency))
        .join(', ');
  }
  if (minValue > 0 && maxValue > 0 && maxValue >= minValue) {
    return '${money(minValue, currency)} - ${money(maxValue, currency)}';
  }
  if (minValue > 0) return 'From ${money(minValue, currency)}';
  if (maxValue > 0) return 'Up to ${money(maxValue, currency)}';
  return 'Amount validated at checkout';
}

String dateLabel(DateTime? date) {
  if (date == null || date.millisecondsSinceEpoch == 0) return 'Not available';
  return _dateFormat.format(date);
}

String fallback(String value, {String placeholder = 'Not available'}) {
  return value.trim().isEmpty ? placeholder : value.trim();
}
