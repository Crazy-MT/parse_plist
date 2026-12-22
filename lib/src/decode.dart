import 'dart:convert';
import 'dart:typed_data';

import 'package:xml/xml.dart';

import 'binary.dart';

Object decodeBytes(Uint8List bytes) {
  if (bytes.length >= 8 && String.fromCharCodes(bytes, 0, 8) == 'bplist00') {
    return BinaryReader(bytes).read();
  }
  if (bytes.length >= 2) {
    final data = ByteData.sublistView(bytes);
    final bom = data.getUint16(0);
    if (bom == 0xfffe || bom == 0xfeff) {
      if (bytes.length.isOdd) throw const FormatException('Truncated UTF-16');
      final endian = bom == 0xfffe ? Endian.little : Endian.big;
      return decodeXml(String.fromCharCodes(Iterable.generate(
          bytes.length ~/ 2 - 1, (i) => data.getUint16(2 * i + 2, endian))));
    }
  }
  return decodeXml(utf8.decode(bytes));
}

Object decodeXml(String source) {
  try {
    final root = XmlDocument.parse(source).rootElement;
    if (root.name.qualified != 'plist' || _children(root).length != 1) {
      throw const FormatException('Expected one value inside <plist>');
    }
    return _value(root.childElements.single, 0);
  } on XmlException catch (e) {
    throw FormatException('Malformed plist XML: $e');
  }
}

List<XmlElement> _children(XmlElement node) {
  for (final child in node.children) {
    if ((child is XmlText || child is XmlCDATA) &&
        (child.value ?? "").trim().isNotEmpty) {
      throw FormatException('Unexpected text inside <${node.name.qualified}>');
    }
  }
  return node.childElements.toList();
}

Object _value(XmlElement node, int depth) {
  if (depth > 256) throw const FormatException('Plist nesting exceeds 256');
  final tag = node.name.qualified;
  if (tag == 'dict' || tag == 'array') {
    final children = _children(node);
    if (tag == 'array') {
      return [for (final item in children) _value(item, depth + 1)];
    }
    if (children.length.isOdd) {
      throw const FormatException('Missing dictionary value');
    }
    final result = <String, Object>{};
    for (var i = 0; i < children.length; i += 2) {
      final key = children[i];
      if (key.name.qualified != 'key' ||
          key.childElements.isNotEmpty ||
          result.containsKey(key.innerText)) {
        throw const FormatException('Invalid or duplicate dictionary key');
      }
      result[key.innerText] = _value(children[i + 1], depth + 1);
    }
    return result;
  }
  if (node.childElements.isNotEmpty) {
    throw FormatException('Unexpected child of <$tag>');
  }
  final text = node.innerText;
  switch (tag) {
    case 'string':
      return text;
    case 'true':
    case 'false':
      if (text.trim().isNotEmpty) {
        throw const FormatException('Unexpected boolean text');
      }
      return tag == 'true';
    case 'integer':
      final n = BigInt.parse(text.trim());
      return n.isValidInt ? n.toInt() : n;
    case 'real':
      return double.parse(text.trim());
    case 'data':
      return base64.decode(text.replaceAll(RegExp(r'\s+'), ''));
    case 'date':
      final date = text.trim();
      if (!RegExp(r'(Z|[+-]\d\d:\d\d)$').hasMatch(date)) {
        throw const FormatException('Missing time zone');
      }
      return DateTime.parse(date).toUtc();
    default:
      throw FormatException('Unsupported plist element <$tag>');
  }
}
