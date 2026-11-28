import 'package:flutter_test/flutter_test.dart';
import 'package:offline_bill/core/money/money.dart';
import 'package:offline_bill/shared/pdf/indian_amount.dart';

void main() {
  test('prints lakhs and crores with Indian digit grouping and exact paise',
      () {
    const amount = Money.fromPaise(1234567890);
    expect(formatIndianAmount(amount), '₹1,23,45,678.90');
    expect(
      indianAmountInWords(amount),
      'One Crore Twenty Three Lakh Forty Five Thousand Six Hundred Seventy Eight Rupees and Ninety Paise Only',
    );
  });

  test('formats zero and singular rupee and paisa', () {
    expect(indianAmountInWords(Money.zero), 'Zero Rupees Only');
    expect(indianAmountInWords(const Money.fromPaise(101)),
        'One Rupee and One Paisa Only');
  });
}
