import 'package:flutter/services.dart';
import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:saisho_kakeibo/core/error/failure.dart';
import 'package:saisho_kakeibo/core/error/result.dart';
import 'package:saisho_kakeibo/features/backup/domain/repositories/file_dialogs.dart';

/// Android's Storage Access Framework, which needs no permission: the
/// person grants access to the one file they choose.
class SystemFileDialogs implements FileDialogs {
  const new();

  @override
  Future<Result<bool>> save(String path) => _guard(
    () async =>
        await FlutterFileDialog.saveFile(
          params: SaveFileDialogParams(sourceFilePath: path),
        ) !=
        null,
  );

  /// Any file can be chosen: some providers do not know a zip's type and
  /// would show it disabled. The backup itself is checked afterwards.
  @override
  Future<Result<String?>> pick() => _guard(FlutterFileDialog.pickFile);

  static Future<Result<T>> _guard<T>(Future<T> Function() dialog) async {
    try {
      return Ok(await dialog());
    } on PlatformException catch (e) {
      return Err(UnexpectedFailure(e.toString()));
    }
  }
}
