import 'package:drift/drift.dart';

/// Drift table representation for `invoice_sequences`.
///
/// Follows DATABASE_SCHEMA.md:
/// - One monotonically increasing sequence per business.
/// - Created alongside the business profile.
@DataClassName('InvoiceSequenceRow')
class InvoiceSequencesTable extends Table {
  @override
  String get tableName => 'invoice_sequences';

  @override
  Set<Column> get primaryKey => {businessId};

  @override
  List<String> get customConstraints => [
        'CHECK (next_value > 0)',
      ];

  TextColumn get businessId => text().customConstraint(
        'NOT NULL REFERENCES business_profile(id) ON DELETE RESTRICT',
      )();
  IntColumn get nextValue =>
      integer().withDefault(const Constant(1))();
  IntColumn get updatedAt => integer()();
}
