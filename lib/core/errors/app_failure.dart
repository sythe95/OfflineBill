/// Base typed failure class for the application.
/// User-facing messages must remain clear and free of raw SQL or stack traces.
sealed class AppFailure implements Exception {
  const AppFailure({required this.message, this.code});

  final String message;
  final String? code;

  @override
  String toString() => '$runtimeType(code: $code, message: $message)';
}

/// Failure representing input or data validation issues.
class ValidationFailure extends AppFailure {
  const ValidationFailure({required super.message, super.code});
}

/// Failure representing resource conflicts (e.g., duplicate invoice number).
class ConflictFailure extends AppFailure {
  const ConflictFailure({required super.message, super.code});
}

/// Failure representing a requested item not found.
class NotFoundFailure extends AppFailure {
  const NotFoundFailure({required super.message, super.code});
}

/// Failure representing underlying local database or disk storage errors.
class StorageFailure extends AppFailure {
  const StorageFailure({required super.message, super.code});
}

/// Failure representing backup format or version mismatch.
class UnsupportedBackupVersionFailure extends AppFailure {
  const UnsupportedBackupVersionFailure({required super.message, super.code});
}

/// Failure representing invalid backup file structure or header.
class InvalidBackupFileFailure extends AppFailure {
  const InvalidBackupFileFailure({required super.message, super.code});
}

/// Failure representing corrupted or tampered backup content.
class CorruptBackupFailure extends AppFailure {
  const CorruptBackupFailure({required super.message, super.code});
}

/// Failure representing authentication or decryption failure during backup restore.
class BackupAuthenticationFailure extends AppFailure {
  const BackupAuthenticationFailure({required super.message, super.code});
}

/// Failure representing PDF generation or layout error.
class PdfRenderFailure extends AppFailure {
  const PdfRenderFailure({required super.message, super.code});
}

/// Generic unexpected failure for unhandled edge cases.
class UnexpectedFailure extends AppFailure {
  const UnexpectedFailure({
    super.message = 'An unexpected error occurred. Please try again.',
    super.code,
  });
}
