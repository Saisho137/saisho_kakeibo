import 'package:saisho_kakeibo/core/error/result.dart';

/// The system's dialogs to choose where a file goes or comes from: the
/// phone, or a cloud app such as Drive.
abstract interface class FileDialogs {
  /// Offers to save the file at [path]. `false` when it was cancelled.
  Future<Result<bool>> save(String path);

  /// Path of a copy of the chosen file, or `null` when it was cancelled.
  Future<Result<String?>> pick();
}
