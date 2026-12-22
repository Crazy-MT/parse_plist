import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:parse_plist/parse_plist.dart';

void main() {
  final parser = ParsePlist();
  const xml = 'example/assets/sample.plist';
  const binary = 'example/assets/sample.binary.plist';
  test('plistlib XML and bplist00 decode identically', () async {
    final value = await parser.getPlist(xml);
    expect(await parser.getPlist(binary), equals(value));
    expect(
        value,
        equals({
          'title': '你好 Flutter 👋',
          'active': true,
          'count': -42,
          'price': 1.25,
          'created': DateTime.utc(2024, 2, 29, 12, 30),
          'payload': [0, 255, 127],
          'items': [
            'A & B',
            {'id': 255},
            false
          ]
        }));
    expect(value!['payload'], isA<Uint8List>());
  });
  test('root arrays, entities, empty strings and large integers', () {
    expect(
        parser.parseXml(
            '<plist><array><string> a &amp; b </string><string/><dict/><integer>18446744073709551616</integer></array></plist>'),
        equals([' a & b ', '', {}, BigInt.one << 64]));
  });
  test('UTF-16 BOM and binary slice offsets', () async {
    const text = '<plist><string>世界</string></plist>';
    final bytes = Uint8List.fromList([
      255,
      254,
      for (final c in text.codeUnits) ...[c & 255, c >> 8]
    ]);
    expect(parser.parseBytes(bytes), '世界');
    final raw = await File(binary).readAsBytes();
    final padded = Uint8List.fromList([0, 0, ...raw, 0]);
    expect(parser.parseBytes(Uint8List.sublistView(padded, 2, 2 + raw.length)),
        equals(await parser.parseFile(xml)));
  });
  test('malformed XML and incomplete dictionaries are rejected', () {
    for (final invalid in [
      '',
      '<plist>',
      '<array/>',
      '<plist/>',
      '<plist><dict>broken</dict></plist>',
      '<plist><dict><key>x</key></dict></plist>',
      '<plist><true/><false/></plist>',
      '<plist><bogus/></plist>',
      '<plist><data>!!!</data></plist>'
    ]) {
      expect(() => parser.parseXml(invalid), throwsFormatException,
          reason: invalid);
    }
  });
  test('truncated binary, invalid root reference and cycle are rejected',
      () async {
    final data = await File(binary).readAsBytes();
    expect(() => parser.parseBytes(data.sublist(0, 15)), throwsFormatException);
    data[data.length - 17] = 255;
    expect(() => parser.parseBytes(data), throwsFormatException);
    final cycle = Uint8List.fromList(
        [...ascii.encode('bplist00'), 0xa1, 0, 8, ...List.filled(32, 0)]);
    cycle[17] = cycle[18] = cycle[26] = 1;
    cycle[42] = 10;
    expect(() => parser.parseBytes(cycle), throwsFormatException);
  });
  test('missing files and non-dictionary legacy reads fail explicitly',
      () async {
    final dir = await Directory.systemTemp.createTemp('parse_plist');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/a.plist');
    await expectLater(
        parser.getPlist(file.path), throwsA(isA<FileSystemException>()));
    await expectLater(parser.parseFile(' '), throwsArgumentError);
    await file.writeAsString('<plist><array/></plist>');
    expect(await parser.parseFile(file.path), isEmpty);
    await expectLater(parser.getPlist(file.path), throwsFormatException);
    await file.writeAsString('<plist><string>${'x' * 70000}</string></plist>');
    expect(await parser.parseFile(file.path), hasLength(70000));
  });
}
