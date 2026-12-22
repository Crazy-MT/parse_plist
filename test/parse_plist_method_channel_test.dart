import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parse_plist/parse_plist.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('platform methods use the expected channel and method names', () async {
    const channel = MethodChannel('parse_plist');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async => call.method);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final parser = ParsePlist();
    expect(await parser.getPlatformVersion(), 'getPlatformVersion');
    expect(await parser.getDocumentPath(), 'getDocumentPath');
  });
}
