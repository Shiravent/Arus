import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

final _rupiahFmt = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 0,
);
String rupiah(int value) => _rupiahFmt.format(value);

/// Memformat angka jadi 1.250.000 selama user mengetik.
class ThousandsFormatter extends TextInputFormatter {
  final _fmt = NumberFormat.decimalPattern('id_ID');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');

    if (digits.isEmpty) {
      return const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
    }
    if (digits.length > 15) return oldValue; // cegah overflow int

    final text = _fmt.format(int.parse(digits));
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
