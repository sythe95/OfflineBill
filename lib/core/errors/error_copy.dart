import 'package:offline_bill/core/errors/app_failure.dart';
import 'package:offline_bill/core/logging/app_logger.dart';

/// Maps any thrown [error] into a plain-language, actionable user-facing message.
///
/// Follows ARCHITECTURE.md and Milestone 9 error-copy hardening:
/// - Typed [AppFailure]s surface their curated plain-language message.
/// - Unexpected platform/SQLite exceptions are redacted and logged cleanly,
///   never exposing raw SQL, file paths, or stack traces in the UI.
String userFriendlyErrorMessage(
  Object error, {
  String fallback = 'Something went wrong. Please try again.',
  String? operation,
}) {
  if (error is AppFailure) {
    return error.message;
  }

  AppLogger.error(
    operation ?? 'UiError',
    category: 'UNHANDLED_UI_ERROR',
    error: error,
  );

  return fallback;
}
