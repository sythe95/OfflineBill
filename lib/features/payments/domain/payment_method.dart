/// Supported payment receipt methods for manual entry.
///
/// In DATABASE_SCHEMA.md:
/// - CHECK in (`cash`, `bank_transfer`, `upi`, `other`).
/// - Extensible enum representing how money was collected outside the app.
enum PaymentMethod {
  cash('cash', 'Cash'),
  bankTransfer('bank_transfer', 'Bank transfer'),
  upi('upi', 'UPI'),
  other('other', 'Other');

  const PaymentMethod(this.wireValue, this.displayName);

  final String wireValue;
  final String displayName;

  static PaymentMethod fromWire(String value) {
    for (final method in PaymentMethod.values) {
      if (method.wireValue == value) {
        return method;
      }
    }
    return PaymentMethod.other;
  }
}
