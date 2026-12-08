import 'dart:convert';
import 'dart:typed_data';

class FleeceDecoder {
  FleeceDecoder(Uint8List data, {List<String> sharedKeys = const []})
    : _data = data,
      _view = ByteData.sublistView(data),
      _sharedKeys = sharedKeys;

  static const _narrowWidth = 2;
  static const _wideWidth = 4;
  static const _maxDepth = 64;
  static const _pointerFlag = 0x80;
  static const _externFlag = 0x40;
  static const _narrowOffsetMask = 0x3FFF;
  static const _wideOffsetMask = 0x3FFFFFFF;
  static const _wideCollectionFlag = 0x08;
  static const _longCountMarker = 0x7FF;
  static const _longLengthMarker = 0x0F;
  static const _unsignedIntFlag = 0x08;
  static const _doubleFlag = 0x08;

  static const _smallIntTag = 0;
  static const _intTag = 1;
  static const _floatTag = 2;
  static const _specialTag = 3;
  static const _stringTag = 4;
  static const _binaryTag = 5;
  static const _arrayTag = 6;
  static const _dictTag = 7;

  static const _specialMask = 0x0C;
  static const _specialFalse = 0x04;
  static const _specialTrue = 0x08;

  final Uint8List _data;
  final ByteData _view;
  final List<String> _sharedKeys;

  static Object? decode(Uint8List data, {List<String> sharedKeys = const []}) =>
      FleeceDecoder(data, sharedKeys: sharedKeys).root();

  Object? root() {
    if (_data.length < _narrowWidth) {
      throw const FormatException('Fleece data is too short.');
    }
    var position = _data.length - _narrowWidth;
    if (_isPointer(position)) {
      position = _dereference(position, wide: false);
      if (_isPointer(position)) {
        position = _dereference(position, wide: true);
      }
    }
    return _value(position, wide: false, depth: 0);
  }

  bool _isPointer(int position) => _byte(position) & _pointerFlag != 0;

  int _byte(int position) {
    if (position < 0 || position >= _data.length) {
      throw FormatException('Fleece offset $position is out of range.');
    }
    return _data[position];
  }

  void _requireRange(int start, int length) {
    if (start < 0 || length < 0 || start + length > _data.length) {
      throw FormatException('Fleece range $start+$length is out of range.');
    }
  }

  int _dereference(int position, {required bool wide}) {
    if (_byte(position) & _externFlag != 0) {
      throw const FormatException('External Fleece pointers are unsupported.');
    }
    final width = wide ? _wideWidth : _narrowWidth;
    _requireRange(position, width);
    final offset =
        wide
            ? (_view.getUint32(position) & _wideOffsetMask) << 1
            : (_view.getUint16(position) & _narrowOffsetMask) << 1;
    if (offset == 0 || offset > position) {
      throw FormatException('Fleece pointer at $position is invalid.');
    }
    return position - offset;
  }

  Object? _value(int position, {required bool wide, required int depth}) {
    if (depth > _maxDepth) {
      throw const FormatException('Fleece value is nested too deeply.');
    }
    final first = _byte(position);
    if (first & _pointerFlag != 0) {
      return _value(
        _dereference(position, wide: wide),
        wide: false,
        depth: depth + 1,
      );
    }
    switch (first >> 4) {
      case _smallIntTag:
        return _smallInt(position);
      case _intTag:
        return _int(position);
      case _floatTag:
        return _float(position);
      case _specialTag:
        return _special(first);
      case _stringTag:
        return utf8.decode(_payload(position), allowMalformed: true);
      case _binaryTag:
        return Uint8List.fromList(_payload(position));
      case _arrayTag:
        return _array(position, depth);
      case _dictTag:
        return _dict(position, depth);
    }
    throw FormatException('Unknown Fleece tag at $position.');
  }

  int _smallInt(int position) {
    final raw = ((_byte(position) & 0x0F) << 8) | _byte(position + 1);
    return raw.toSigned(12);
  }

  int _int(int position) {
    final first = _byte(position);
    final length = (first & 0x07) + 1;
    _requireRange(position + 1, length);
    var value = 0;
    for (var index = length - 1; index >= 0; index--) {
      value = (value << 8) | _data[position + 1 + index];
    }
    final unsigned = first & _unsignedIntFlag != 0;
    return unsigned ? value : value.toSigned(length * 8);
  }

  double _float(int position) {
    final isDouble = _byte(position) & _doubleFlag != 0;
    final start = position + _narrowWidth;
    _requireRange(start, isDouble ? 8 : 4);
    return isDouble
        ? _view.getFloat64(start, Endian.little)
        : _view.getFloat32(start, Endian.little);
  }

  bool? _special(int first) => switch (first & _specialMask) {
    _specialFalse => false,
    _specialTrue => true,
    _ => null,
  };

  Uint8List _payload(int position) {
    var length = _byte(position) & 0x0F;
    var start = position + 1;
    if (length == _longLengthMarker) {
      final varint = _varint(start);
      length = varint.value;
      start = varint.end;
    }
    _requireRange(start, length);
    return Uint8List.sublistView(_data, start, start + length);
  }

  ({int value, int end}) _varint(int position) {
    var value = 0;
    var shift = 0;
    var cursor = position;
    while (true) {
      final byte = _byte(cursor);
      cursor++;
      value |= (byte & 0x7F) << shift;
      if (byte & 0x80 == 0) return (value: value, end: cursor);
      shift += 7;
      if (shift > 63) {
        throw FormatException('Fleece varint at $position is too long.');
      }
    }
  }

  ({int count, int first, int width, bool wide}) _collection(int position) {
    final head = _byte(position);
    final wide = head & _wideCollectionFlag != 0;
    var count = ((head & 0x07) << 8) | _byte(position + 1);
    var first = position + _narrowWidth;
    if (count == _longCountMarker) {
      final varint = _varint(first);
      final extra = varint.end - first;
      count = varint.value;
      first += extra + (extra & 1);
    }
    return (
      count: count,
      first: first,
      width: wide ? _wideWidth : _narrowWidth,
      wide: wide,
    );
  }

  List<Object?> _array(int position, int depth) {
    final layout = _collection(position);
    _requireRange(layout.first, layout.count * layout.width);
    return [
      for (var index = 0; index < layout.count; index++)
        _value(
          layout.first + index * layout.width,
          wide: layout.wide,
          depth: depth + 1,
        ),
    ];
  }

  Map<String, Object?> _dict(int position, int depth) {
    final layout = _collection(position);
    _requireRange(layout.first, layout.count * layout.width * 2);
    final entries = <String, Object?>{};
    for (var index = 0; index < layout.count; index++) {
      final keyPosition = layout.first + index * layout.width * 2;
      entries[_key(keyPosition, wide: layout.wide, depth: depth)] = _value(
        keyPosition + layout.width,
        wide: layout.wide,
        depth: depth + 1,
      );
    }
    return entries;
  }

  String _key(int position, {required bool wide, required int depth}) {
    final first = _byte(position);
    if (first >> 4 == _smallIntTag) {
      final index = _smallInt(position);
      if (index < 0 || index >= _sharedKeys.length) {
        throw FormatException('Fleece shared key $index is unknown.');
      }
      return _sharedKeys[index];
    }
    final key = _value(position, wide: wide, depth: depth + 1);
    if (key is! String) {
      throw FormatException('Fleece dictionary key at $position is invalid.');
    }
    return key;
  }
}
