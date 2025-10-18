String _addCommas(String s) {
  return s
      .replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
        (m) => '${m[1]} ,'.replaceAll(' ', ''),
      )
      .replaceAll(' ,', ',');
}

String formatTaka(double amount) {
  final fixed = amount.toStringAsFixed(2);
  final parts = fixed.split('.');
  final intPart = parts[0];
  final decPart = parts[1];
  final withCommas = _addCommas(intPart);
  return 'Tk $withCommas.$decPart';
}
