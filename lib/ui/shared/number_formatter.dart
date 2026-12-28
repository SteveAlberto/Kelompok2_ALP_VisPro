import 'package:intl/intl.dart';

class NumberFormatter {
  static final NumberFormat _decimal2 = NumberFormat('#,##0.00', 'id_ID');
  static final NumberFormat _decimal1 = NumberFormat('#,##0.0', 'id_ID');
  static final NumberFormat _integer = NumberFormat('#,##0', 'id_ID');

  static const List<String> _monthShortNames = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static String decimal(double value) => _decimal2.format(value);

  static String tonsCo2e(double value) => '${_decimal2.format(value)} ton CO₂e';

  static String reductionTons(double value) {
    final absValue = value.abs();
    return '-${_decimal2.format(absValue)} ton CO₂e/thn';
  }

  static String percent(double value, {bool showSign = false}) {
    final formatted = _decimal1.format(value.abs());
    if (showSign) {
      if (value < 0) {
        return '-$formatted%';
      }
      if (value > 0) {
        return '+$formatted%';
      }
    }
    return value < 0 ? '-$formatted%' : '$formatted%';
  }

  static String quantity(double value, String unit) {
    final isWhole = value == value.roundToDouble();
    final formatted = isWhole ? _integer.format(value) : _decimal2.format(value);
    return '$formatted $unit';
  }

  static String factor(double value, String unit) {
    return '${_decimal2.format(value)} kgCO₂e/$unit';
  }

  static String monthShortFromYearMonth(String yearMonth) {
    final parts = yearMonth.split('-');
    if (parts.length != 2) {
      return yearMonth;
    }
    final month = int.tryParse(parts[1]);
    if (month == null || month < 1 || month > 12) {
      return yearMonth;
    }
    return _monthShortNames[month - 1];
  }

  static String monthShortByIndex(int monthNumber) {
    if (monthNumber < 1 || monthNumber > 12) {
      return '';
    }
    return _monthShortNames[monthNumber - 1];
  }

  static String periodRange(String startYearMonth, String endYearMonth) {
    final startParts = startYearMonth.split('-');
    final endParts = endYearMonth.split('-');
    if (startParts.length != 2 || endParts.length != 2) {
      return '$startYearMonth - $endYearMonth';
    }
    final startMonth = monthShortFromYearMonth(startYearMonth);
    final endMonth = monthShortFromYearMonth(endYearMonth);
    final year = endParts[0];
    if (startMonth == endMonth) {
      return '$startMonth $year';
    }
    return '$startMonth–$endMonth $year';
  }

  static String yearRange(int year) => 'Jan–Des $year';
}
