import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:parse_plist/parse_plist.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('read native paths, assets and temporary files', (tester) async {
    final parser = ParsePlist();
    expect(await parser.getPlatformVersion(), isNotEmpty);
    expect(await parser.getDocumentPath(), isNotEmpty);
    final xml = await parser.parseAsset('assets/sample.plist');
    expect(await parser.parseAsset('assets/sample.binary.plist'), equals(xml));
    final dir = await Directory.systemTemp.createTemp('plist_example');
    try {
      final path = '${dir.path}/sample.plist';
      await expectLater(
          parser.getPlist(path), throwsA(isA<FileSystemException>()));
      final data = await rootBundle.load('assets/sample.binary.plist');
      await File(path).writeAsBytes(Uint8List.sublistView(data));
      expect(await parser.getPlist(path), equals(xml));
    } finally {
      await dir.delete(recursive: true);
    }
  });
}
