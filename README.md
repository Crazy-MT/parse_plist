# parse_plist

Read Apple XML and binary property lists in Flutter. Parse bundled assets, local files, XML text or bytes. The decoder uses Dart so dates and binary data do not need to cross a platform channel.

## Install

```sh
flutter pub add parse_plist
```

Requires Flutter 3.22+ and Dart 3.4+. Native directory and version helpers support Android, iOS 12+ and macOS 10.14+.

## Read a file

```dart
import 'package:parse_plist/parse_plist.dart';

Future<String?> displayName(String path) async {
  final info = await ParsePlist().getPlist(path);
  return info?['CFBundleDisplayName'] as String?;
}
```

Use `getPlist` for a dictionary root. For an array or scalar root, use `await ParsePlist().parseFile(path)` and check the returned type. File paths require dart:io. On the web use assets, XML text or bytes.

## Read an asset

Declare the asset in your Flutter app's pubspec.yaml.

```yaml
flutter:
  assets:
    - assets/sample.plist
```

```dart
final parser = ParsePlist();
final value = await parser.parseAsset('assets/sample.plist');
final flags = parser.parseXml('<plist><array><true/><false/></array></plist>');
// For bytes from a file picker or network response:
final decoded = parser.parseBytes(bytes); // Uint8List
```

The [example app](https://github.com/Crazy-MT/parse_plist/tree/main/example) includes the same data in both formats and a text editor for trying your own XML.

## Types and limits

| Property list | Dart |
| --- | --- |
| dict, array | Map<String, Object>, List<Object> |
| string, boolean | String, bool |
| integer, real | int (BigInt outside the platform int range), double |
| date | UTC DateTime |
| data | Uint8List |

Supports UTF-8 XML, BOM-marked UTF-16 XML and bplist00. OpenStep text, UID objects and keyed archive reconstruction are outside the supported formats. Nesting is limited to 256 levels. File and asset reads of 64 KiB or more use Flutter compute, which runs on the main thread on web.

## Migrating from 0.0.2

The public `getPlist`, `getPlatformVersion` and `getDocumentPath` methods remain available. The latter returns the application files directory on Android and Documents on Apple platforms. Rebuild your application after upgrading. Direct native channel calls to getPlist have been removed.

Handle `FormatException` for invalid data, unsupported types or a non-dictionary root passed to getPlist. Local file errors propagate as `FileSystemException`. An empty file path raises `ArgumentError`. Directory and version helpers require a registered native platform.

## Development

Run `flutter pub get`, `flutter analyze` and `flutter test` from the repository root. Run `flutter test --platform chrome test/portable_test.dart` for the browser tests. Inside example run `flutter test` and `flutter test integration_test -d macos`.

Licensed under [Apache-2.0](LICENSE).
