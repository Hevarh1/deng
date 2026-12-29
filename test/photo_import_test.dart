import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:deng/src/photo_import.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a picture is handed to the phone, which says whether it was saved', () async {
    const channel = MethodChannel('deng/photo');
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    for (final answer in [true, false]) {
      messenger.setMockMethodCallHandler(channel, (call) async {
        expect((call.method, call.arguments['path']), ('save', '/a.png'));
        return answer;
      });
      expect(await PhotoImport.save('/a.png'), answer);
    }
  });

  test('the app asks for the microphone and nothing else', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    final asked = RegExp('uses-permission[^>]*android:name="([^"]+)"');
    expect(
      [for (final match in asked.allMatches(manifest)) match[1]],
      ['android.permission.RECORD_AUDIO'],
    );
  });
}
