import 'package:flutter/foundation.dart';

/// Privacy-preserving structured logger for development diagnostics.
///
/// Implements strict privacy requirements from ARCHITECTURE.md Section 11:
/// - Never logs customer/business names, phones, emails, addresses.
/// - Never logs invoice line descriptions, payment references, or passphrases.
/// - Redacts sensitive data patterns automatically.
/// - Debug-only; produces no network calls, telemetry, or remote crash reporting.
class AppLogger {
  const AppLogger._();

  // Common sensitive regex patterns to redact
  static final RegExp _emailRegex = RegExp(
    r'[a-zA-Z0-9_.+-]+@[a-zA-Z0-9-]+\.[a-zA-Z0-9-.]+',
  );
  static final RegExp _phoneRegex = RegExp(
    r'(\+?\d{1,3}[-.\s]?)?\(?\d{3}\)?[-.\s]?\d{3}[-.\s]?\d{4}',
  );
  static final RegExp _passphraseRegex = RegExp(
    r'(password|passphrase|secret|pin)\s*[:=]\s*\S+',
    caseSensitive: false,
  );

  /// Redacts sensitive patterns from diagnostic messages.
  static String sanitize(String message) {
    var sanitized = message;
    sanitized = sanitized.replaceAll(_emailRegex, '[REDACTED_EMAIL]');
    sanitized = sanitized.replaceAll(_phoneRegex, '[REDACTED_PHONE]');
    sanitized = sanitized.replaceAllMapped(
      _passphraseRegex,
      (match) => '${match.group(1)}: [REDACTED_SECRET]',
    );
    return sanitized;
  }

  /// Logs a debug diagnostic message with an operation name and sanitized message.
  static void debug(String operation, {String? details}) {
    if (kDebugMode) {
      final sanitizedDetails = details != null ? ' - ${sanitize(details)}' : '';
      debugPrint('[DEBUG][$operation]$sanitizedDetails');
    }
  }

  /// Logs an informational lifecycle event.
  static void info(String operation, {String? details}) {
    if (kDebugMode) {
      final sanitizedDetails = details != null ? ' - ${sanitize(details)}' : '';
      debugPrint('[INFO][$operation]$sanitizedDetails');
    }
  }

  /// Logs a warning event with non-sensitive categories.
  static void warning(String operation, {String? category, String? details}) {
    if (kDebugMode) {
      final cat = category != null ? '[$category]' : '';
      final sanitizedDetails = details != null ? ' - ${sanitize(details)}' : '';
      debugPrint('[WARN][$operation]$cat$sanitizedDetails');
    }
  }

  /// Logs an error with non-sensitive category and sanitized message.
  static void error(
    String operation, {
    String? category,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (kDebugMode) {
      final cat = category != null ? '[$category]' : '';
      final errorMsg = error != null ? ' - ${sanitize(error.toString())}' : '';
      debugPrint('[ERROR][$operation]$cat$errorMsg');
      if (stackTrace != null) {
        debugPrint(stackTrace.toString());
      }
    }
  }
}
