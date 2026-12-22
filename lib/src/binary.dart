import 'dart:convert';
import 'dart:typed_data';

/// Reader for the object table, offset table and trailer of bplist00.
class BinaryReader {
  BinaryReader(this.bytes) : data = ByteData.sublistView(bytes);
  final Uint8List bytes;
  final ByteData data;
  final _cache = <int, Object>{};
  final _visiting = <int>{};
  late final int _table, _count, _offsetSize, _refSize;

  Never _invalid(String reason) =>
      throw FormatException('Binary plist: $reason');

  // Offsets, references and counts must fit within the input on every target.
  int _index(int pos, int size) {
    if (size < 1 || size > 8 || pos < 0 || pos + size > bytes.length) {
      _invalid('invalid index width or position');
    }
    var n = 0;
    for (var i = 0; i < size; i++) {
      n = n * 256 + bytes[pos + i];
      if (n > bytes.length) _invalid('index exceeds input');
    }
    return n;
  }

  Object read() {
    final t = bytes.length - 32;
    if (t < 10) _invalid('truncated trailer');
    _offsetSize = bytes[t + 6];
    _refSize = bytes[t + 7];
    _count = _index(t + 8, 8);
    final root = _index(t + 16, 8);
    _table = _index(t + 24, 8);
    if (_offsetSize < 1 ||
        _offsetSize > 8 ||
        _refSize < 1 ||
        _refSize > 8 ||
        _table < 9 ||
        _table + _count * _offsetSize > t) {
      _invalid('invalid offset table');
    }
    return _object(root, 0);
  }

  Object _object(int id, int depth) {
    if (depth > 256 || id >= _count) _invalid('invalid depth or reference');
    final cached = _cache[id];
    if (cached != null) return cached;
    if (!_visiting.add(id)) _invalid('cyclic reference');
    final start = _index(_table + id * _offsetSize, _offsetSize);
    if (start < 8 || start >= _table) _invalid('invalid object position');
    final value = _value(start, depth);
    _visiting.remove(id);
    return _cache[id] = value;
  }

  Object _value(int start, int depth) {
    final marker = bytes[start];
    final type = marker >> 4;
    final info = marker & 15;
    var p = start + 1;
    void require(int size) {
      if (size < 0 || p + size > _table) _invalid('truncated object');
    }

    if (marker == 8 || marker == 9) return marker == 9;
    if (type == 1) {
      final size = 1 << info;
      if (size > 16) _invalid('unsupported integer width');
      require(size);
      var n = BigInt.zero;
      for (final b in Uint8List.sublistView(bytes, p, p + size)) {
        n = (n << 8) + BigInt.from(b);
      }
      if (size >= 8) n = n.toSigned(size * 8);
      return n.isValidInt ? n.toInt() : n;
    }
    if (marker == 0x22) {
      require(4);
      return data.getFloat32(p);
    }
    if (marker == 0x23) {
      require(8);
      return data.getFloat64(p);
    }
    if (marker == 0x33) {
      require(8);
      final seconds = data.getFloat64(p);
      if (!seconds.isFinite || seconds.abs() > 8.63e12) {
        _invalid('invalid date');
      }
      return DateTime.utc(2001)
          .add(Duration(microseconds: (seconds * 1000000).round()));
    }
    var length = info;
    if (info == 15) {
      require(1);
      final tag = bytes[p++];
      if (tag < 0x10 || tag > 0x13) _invalid('invalid length marker');
      final size = 1 << (tag & 15);
      require(size);
      length = _index(p, size);
      p += size;
    }
    switch (type) {
      case 4:
        require(length);
        return bytes.sublist(p, p + length);
      case 5:
        require(length);
        return ascii.decode(Uint8List.sublistView(bytes, p, p + length));
      case 6:
        require(length * 2);
        return String.fromCharCodes(
            Iterable.generate(length, (i) => data.getUint16(p + 2 * i)));
      case 10:
      case 13:
        require(length * _refSize * (type == 13 ? 2 : 1));
        Object child(int i) =>
            _object(_index(p + i * _refSize, _refSize), depth + 1);
        if (type == 10) return List<Object>.generate(length, child);
        final dict = <String, Object>{};
        for (var i = 0; i < length; i++) {
          final key = child(i);
          if (key is! String || dict.containsKey(key)) {
            _invalid('invalid dictionary key');
          }
          dict[key] = child(i + length);
        }
        return dict;
      default:
        _invalid('unsupported marker 0x${marker.toRadixString(16)}');
    }
  }
}
