/// Expected errors that cross layer boundaries.
///
/// Repositories catch infrastructure exceptions and translate them into a
/// [Failure], so the domain and presentation layers never depend on drift,
/// HTTP clients or platform exceptions.
sealed class Failure {
  const new(this.message);

  final String message;
}

/// A local database read or write failed.
final class DatabaseFailure extends Failure {
  const new(super.message);
}

/// Input did not pass a business rule.
final class ValidationFailure extends Failure {
  const new(super.message);
}

/// A file chosen to import cannot be used. It is thrown inside the data
/// layer, across the isolate that reads the file.
final class BackupFailure extends Failure implements Exception {
  const new(this.problem, [super.message = '']);

  final BackupProblem problem;
}

/// Why a backup cannot be imported.
enum BackupProblem {
  /// Not a file made by Kakeibo.
  notABackup,

  /// Made by a later version of the app, with a schema unknown to this one.
  newerVersion,

  /// Made by Kakeibo, but its data is broken.
  damaged,
}

/// Anything not covered by a more specific failure.
final class UnexpectedFailure extends Failure {
  const new(super.message);
}
