import 'package:intl/intl.dart';

final DateFormat _dateTimeFormat = DateFormat('d MMM yyyy HH:mm', 'tr_TR');
final DateFormat _dateFormat = DateFormat('d MMM yyyy', 'tr_TR');

String formatDateTime(DateTime value) => _dateTimeFormat.format(value.toLocal());

String formatDate(DateTime value) => _dateFormat.format(value.toLocal());

String formatMoney(num value) {
  final amount = value.toDouble();
  final whole = (amount - amount.roundToDouble()).abs() < 0.001;
  return NumberFormat.currency(
    locale: 'tr_TR',
    symbol: '₺',
    decimalDigits: whole ? 0 : 2,
  ).format(amount);
}

String formatCount(int value) {
  return NumberFormat.decimalPattern('tr_TR').format(value);
}

/// `1500`, `1.500`, `1.500,50` ve `1500.50` girişlerini sayıya çevirir.
double? parseMoney(String raw) {
  var text = raw
      .trim()
      .replaceAll('₺', '')
      .replaceAll('\u00A0', '')
      .replaceAll(' ', '');
  if (text.isEmpty) return null;

  final commaCount = ','.allMatches(text).length;
  final dotCount = '.'.allMatches(text).length;

  if (commaCount > 0 && dotCount > 0) {
    if (text.lastIndexOf(',') > text.lastIndexOf('.')) {
      text = text.replaceAll('.', '').replaceAll(',', '.');
    } else {
      text = text.replaceAll(',', '');
    }
  } else if (commaCount > 1) {
    text = text.replaceAll(',', '');
  } else if (dotCount > 1) {
    text = text.replaceAll('.', '');
  } else if (commaCount == 1) {
    text = _splitSeparator(text, ',');
  } else if (dotCount == 1) {
    text = _splitSeparator(text, '.');
  }

  return double.tryParse(text);
}

String _splitSeparator(String text, String separator) {
  final fraction = text.split(separator).last;
  if (fraction.length == 3) {
    return text.replaceAll(separator, '');
  }
  return separator == ',' ? text.replaceAll(',', '.') : text;
}

String percentLabel(int part, int total) {
  if (total <= 0) return '%0';
  return '%${(part * 100 / total).round()}';
}
