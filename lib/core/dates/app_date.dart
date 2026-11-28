import 'package:meta/meta.dart';

/// Immutable calendar date value object (YYYY-MM-DD).
///
/// Follows ARCHITECTURE.md and DATABASE_SCHEMA.md:
/// - Stored as ISO-8601 text `YYYY-MM-DD`.
/// - Calendar date represents a discrete business day, free of time and timezone shifts.
@immutable
class AppDate implements Comparable<AppDate> {
  const AppDate(this.year, this.month, this.day)
      : assert(month >= 1 && month <= 12, 'Month must be between 1 and 12'),
        assert(day >= 1 && day <= 31, 'Day must be between 1 and 31');

  /// Creates an [AppDate] from a [DateTime], using its year, month, and day components.
  factory AppDate.fromDateTime(DateTime dateTime) {
    return AppDate(dateTime.year, dateTime.month, dateTime.day);
  }

  /// Current device-local calendar date.
  factory AppDate.todayLocal() => AppDate.fromDateTime(DateTime.now());

  /// Current UTC calendar date.
  factory AppDate.todayUtc() => AppDate.fromDateTime(DateTime.now().toUtc());

  final int year;
  final int month;
  final int day;

  /// Parses an ISO-8601 date string e.g. `'2026-11-20'`.
  static AppDate parse(String source) {
    final parsed = tryParse(source);
    if (parsed == null) {
      throw FormatException('Invalid ISO date string: "$source"', source);
    }
    return parsed;
  }

  /// Tries to parse an ISO-8601 date string e.g. `'2026-11-20'`.
  static AppDate? tryParse(String source) {
    final trimmed = source.trim();
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(trimmed);
    if (match == null) return null;

    final y = int.parse(match.group(1)!);
    final m = int.parse(match.group(2)!);
    final d = int.parse(match.group(3)!);

    if (m < 1 || m > 12) return null;
    if (d < 1 || d > 31) return null;

    return AppDate(y, m, d);
  }

  /// Returns current UTC timestamp in epoch milliseconds.
  static int nowUtcEpochMs() => DateTime.now().toUtc().millisecondsSinceEpoch;

  /// Parses an ISO-8601 date string e.g. `'2026-11-20'`. Alias for [parse].
  static AppDate parseIso(String source) => parse(source);

  /// Converts this date to a local [DateTime] at midnight.
  DateTime toDateTime() => DateTime(year, month, day);

  /// Formats this date as ISO-8601 `YYYY-MM-DD`.
  String toIsoDateString() {
    final m = month.toString().padLeft(2, '0');
    final d = day.toString().padLeft(2, '0');
    return '$year-$m-$d';
  }

  /// Formats this date as ISO-8601 `YYYY-MM-DD`. Alias for [toIsoDateString].
  String toIsoDate() => toIsoDateString();

  bool isBefore(AppDate other) => compareTo(other) < 0;
  bool isAfter(AppDate other) => compareTo(other) > 0;
  bool isAtSameMomentAs(AppDate other) => compareTo(other) == 0;

  @override
  int compareTo(AppDate other) {
    if (year != other.year) return year.compareTo(other.year);
    if (month != other.month) return month.compareTo(other.month);
    return day.compareTo(other.day);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppDate &&
          year == other.year &&
          month == other.month &&
          day == other.day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => toIsoDateString();
}
