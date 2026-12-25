import 'package:meta/meta.dart';

/// A backup already checked and ready to replace the current data.
@immutable
final class Backup {
  const new({
    required this.path,
    required this.createdAt,
    required this.movements,
    required this.accounts,
  });

  /// Its database, extracted and migrated to the current schema.
  final String path;

  /// In the device's time zone.
  final DateTime createdAt;

  /// What it holds, so that it can be recognized before importing it.
  final int movements;
  final int accounts;

  @override
  bool operator ==(Object other) =>
      other is Backup &&
      other.path == path &&
      other.createdAt == createdAt &&
      other.movements == movements &&
      other.accounts == accounts;

  @override
  int get hashCode => Object.hash(path, createdAt, movements, accounts);
}
