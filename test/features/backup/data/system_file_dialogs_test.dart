import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saisho_kakeibo/core/error/result.dart';
import 'package:saisho_kakeibo/features/backup/data/system_file_dialogs.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('flutter_file_dialog');
  const dialogs = SystemFileDialogs();

  void answer(Future<Object?> Function(MethodCall call) handler) {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          ..setMockMethodCallHandler(channel, handler);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
  }

  test('saves the file unless it is cancelled', () async {
    Object? saved = 'content://chosen';
    answer((call) async {
      expect(call.method, 'saveFile');
      expect((call.arguments as Map)['sourceFilePath'], '/tmp/b.zip');
      return saved;
    });

    expect((await dialogs.save('/tmp/b.zip') as Ok<bool>).value, isTrue);
    saved = null;
    expect((await dialogs.save('/tmp/b.zip') as Ok<bool>).value, isFalse);
  });

  test('picks a file', () async {
    answer((call) async => '/cache/chosen.zip');

    expect((await dialogs.pick() as Ok<String?>).value, '/cache/chosen.zip');
  });

  test('a phone without a file dialog is a failure', () async {
    answer((call) async => throw PlatformException(code: 'activity_not_found'));

    expect(await dialogs.pick(), isA<Err<String?>>());
  });
}
