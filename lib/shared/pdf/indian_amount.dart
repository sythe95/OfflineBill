import 'package:offline_bill/core/money/money.dart';

String formatIndianAmount(Money money) {
  final (whole, paise) = _parts(money);
  final digits = whole.toString();
  var head = digits.length > 3 ? digits.substring(0, digits.length - 3) : '';
  final groups = [digits.substring(head.length)];
  while (head.isNotEmpty) {
    final split = head.length > 2 ? head.length - 2 : 0;
    groups.add(head.substring(split));
    head = head.substring(0, split);
  }
  return '${money.isNegative ? '-' : ''}₹${groups.reversed.join(',')}.${paise.toString().padLeft(2, '0')}';
}

String indianAmountInWords(Money money) {
  final (whole, paise) = _parts(money);
  const scales = [
    '',
    'Thousand',
    'Lakh',
    'Crore',
    'Arab',
    'Kharab',
    'Neel',
    'Padma'
  ];
  final groups = <String>[];
  var remaining = whole;
  for (var index = 0; remaining > 0; index++) {
    final radix = index == 0 ? 1000 : 100;
    final group = remaining % radix;
    if (group != 0) {
      groups.add('${_underThousand(group)} ${scales[index]}'.trim());
    }
    remaining ~/= radix;
  }
  final rupees = groups.isEmpty ? 'Zero' : groups.reversed.join(' ');
  final fraction = paise == 0
      ? ''
      : ' and ${_underThousand(paise)} ${paise == 1 ? 'Paisa' : 'Paise'}';
  return '${money.isNegative ? 'Minus ' : ''}$rupees ${whole == 1 ? 'Rupee' : 'Rupees'}$fraction Only';
}

(int, int) _parts(Money money) {
  final amount = BigInt.from(money.paise).abs();
  final hundred = BigInt.from(100);
  return ((amount ~/ hundred).toInt(), (amount % hundred).toInt());
}

String _underThousand(int value) {
  const small = [
    '',
    'One',
    'Two',
    'Three',
    'Four',
    'Five',
    'Six',
    'Seven',
    'Eight',
    'Nine',
    'Ten',
    'Eleven',
    'Twelve',
    'Thirteen',
    'Fourteen',
    'Fifteen',
    'Sixteen',
    'Seventeen',
    'Eighteen',
    'Nineteen',
  ];
  const tens = [
    '',
    '',
    'Twenty',
    'Thirty',
    'Forty',
    'Fifty',
    'Sixty',
    'Seventy',
    'Eighty',
    'Ninety',
  ];
  final rest = value % 100;
  return [
    if (value >= 100) '${small[value ~/ 100]} Hundred',
    if (rest >= 20) tens[rest ~/ 10],
    if (rest != 0 && rest < 20) small[rest],
    if (rest >= 20 && rest % 10 != 0) small[rest % 10],
  ].join(' ');
}
