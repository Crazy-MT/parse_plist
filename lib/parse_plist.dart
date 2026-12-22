import 'package:flutter/services.dart';

import 'parse_plist_platform_interface.dart';
import 'src/decode.dart';
import 'src/load.dart';

/// Decode Apple XML or binary (bplist00) property lists.
class ParsePlist {
  /// Native version on Android, iOS or macOS.
  Future<String?> getPlatformVersion() =>
      ParsePlistPlatform.instance.getPlatformVersion();

  /// App files directory on Android, Documents on iOS and macOS.
  Future<String?> getDocumentPath() =>
      ParsePlistPlatform.instance.getDocumentPath();

  /// Compatibility entry point for dictionary files. For other roots use [parseFile].
  Future<Map?> getPlist(String filePath) =>
      ParsePlistPlatform.instance.getPlist(filePath);

  /// Reads a local file on platforms with dart:io.
  Future<Object> parseFile(String path) => loadFile(path);

  /// Parses UTF-8 or BOM-prefixed UTF-16 XML, or binary bplist00.
  Object parseBytes(Uint8List bytes) => decodeBytes(bytes);

  /// Parses a plist XML document.
  Object parseXml(String source) => decodeXml(source);

  /// Loads a Flutter asset, respecting the returned view's offset and length.
  Future<Object> parseAsset(String key, {AssetBundle? bundle}) async {
    final data = await (bundle ?? rootBundle).load(key);
    return decodeAsync(Uint8List.sublistView(data));
  }
}
