import 'package:drift/drift.dart';
import 'package:offline_bill/core/dates/app_date.dart';
import 'package:offline_bill/core/money/money.dart';
import 'package:offline_bill/core/quantity/quantity.dart';

/// Drift converter between integer paise in SQLite and [Money].
class MoneyPaiseConverter extends TypeConverter<Money, int> {
  const MoneyPaiseConverter();

  @override
  Money fromSql(int fromDb) => Money.fromPaise(fromDb);

  @override
  int toSql(Money value) => value.paise;
}

/// Drift converter between integer thousandths (milli-units) in SQLite and [Quantity].
class QuantityMilliConverter extends TypeConverter<Quantity, int> {
  const QuantityMilliConverter();

  @override
  Quantity fromSql(int fromDb) => Quantity.fromMilli(fromDb);

  @override
  int toSql(Quantity value) => value.milliUnits;
}

/// Drift converter between ISO-8601 string `YYYY-MM-DD` in SQLite and [AppDate].
class AppDateConverter extends TypeConverter<AppDate, String> {
  const AppDateConverter();

  @override
  AppDate fromSql(String fromDb) => AppDate.parse(fromDb);

  @override
  String toSql(AppDate value) => value.toIsoDateString();
}
