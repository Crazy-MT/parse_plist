import 'package:flutter/foundation.dart';

import 'decode.dart';
import 'file_stub.dart' if (dart.library.io) 'file_io.dart';

Future<Object> loadFile(String path) async {
  if (path.trim().isEmpty) {
    throw ArgumentError.value(path, 'path', 'Empty path');
  }
  return decodeAsync(await readBytes(path));
}

Future<Object> decodeAsync(Uint8List bytes) async {
  if (bytes.length < 65536) return decodeBytes(bytes);
  return compute(decodeBytes, bytes);
}
