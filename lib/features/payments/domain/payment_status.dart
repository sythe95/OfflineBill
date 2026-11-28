/// Status of a recorded payment receipt.
///
/// In DATABASE_SCHEMA.md:
/// - CHECK in (`recorded`, `voided`).
/// - Mistaken receipts can be voided with reason and timestamp while retaining audit history.
/// - Voiding reopens the invoice balance.
enum PaymentStatus {
  recorded('recorded', 'Recorded'),
  voided('voided', 'Voided');

  const PaymentStatus(this.wireValue, this.displayName);

  final String wireValue;
  final String displayName;

  static PaymentStatus fromWire(String value) {
    for (final status in PaymentStatus.values) {
      if (status.wireValue == value) {
        return status;
      }
    }
    return PaymentStatus.recorded;
  }
}
