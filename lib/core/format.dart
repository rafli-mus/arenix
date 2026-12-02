import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// Format Rupiah, contoh `Rp1.500.000`.
String rupiah(int amount) {
  final digits = amount.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final fromEnd = digits.length - i;
    buffer.write(digits[i]);
    if (fromEnd > 1 && fromEnd % 3 == 1) buffer.write('.');
  }
  return '${amount < 0 ? '-' : ''}Rp$buffer';
}

/// Format ringkas, contoh `Rp1,5 jt`.
String rupiahCompact(int amount) {
  String trim(double v) {
    final s = v.toStringAsFixed(1);
    return (s.endsWith('.0') ? s.substring(0, s.length - 2) : s).replaceAll(
      '.',
      ',',
    );
  }

  if (amount >= 1000000000) return 'Rp${trim(amount / 1e9)} M';
  if (amount >= 1000000) return 'Rp${trim(amount / 1e6)} jt';
  if (amount >= 1000) return 'Rp${trim(amount / 1e3)} rb';
  return 'Rp$amount';
}

int? parseRupiah(String input) {
  final digits = input.replaceAll(RegExp(r'[^0-9]'), '');
  return digits.isEmpty ? null : int.tryParse(digits);
}

String dateLong(DateTime d) => DateFormat('EEEE, d MMMM y', 'id').format(d);
String dateMedium(DateTime d) => DateFormat('d MMM y', 'id').format(d);
String dateWeekday(DateTime d) => DateFormat('EEEE, d MMM', 'id').format(d);

/// "Hari ini", "Besok", "3 hari lagi", "2 hari lalu".
String relativeDay(DateTime d, {DateTime? now}) {
  final n = now ?? DateTime.now();
  final a = DateTime(n.year, n.month, n.day);
  final b = DateTime(d.year, d.month, d.day);
  final diff = b.difference(a).inDays;
  if (diff == 0) return 'Hari ini';
  if (diff == 1) return 'Besok';
  if (diff == -1) return 'Kemarin';
  return diff > 0 ? '$diff hari lagi' : '${-diff} hari lalu';
}

/// Input nominal yang langsung diberi titik ribuan saat mengetik.
class ThousandsInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return const TextEditingValue();
    if (digits.length > 12) return oldValue;
    final text = rupiah(int.parse(digits)).substring(2);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
