import 'dart:convert';
import 'dart:typed_data';

class FleeceWriter {
  FleeceWriter({this.sharedKeys = const []});

  static const _slotWidth = 2;
  static const _smallIntMin = -2048;
  static const _smallIntMax = 2047;
  static const _inlineLengthLimit = 15;
  static const _maxCollectionCount = 0x7FE;

  final List<String> sharedKeys;
  final List<int> _bytes = [];

  Uint8List encode(Object? root) {
    _bytes.clear();
    final target = _write(root);
    _pad();
    _bytes.addAll(_pointer(_bytes.length, target));
    return Uint8List.fromList(_bytes);
  }

  List<int>? _inline(Object? value) {
    if (value == null) return const [0x30, 0x00];
    if (value == false) return const [0x34, 0x00];
    if (value == true) return const [0x38, 0x00];
    if (value is int && value >= _smallIntMin && value <= _smallIntMax) {
      final raw = value & 0x0FFF;
      return [raw >> 8, raw & 0xFF];
    }
    if (value is String) {
      final encoded = utf8.encode(value);
      if (encoded.isEmpty) return const [0x40, 0x00];
      if (encoded.length == 1) return [0x41, encoded.first];
    }
    if (value is List && value.isEmpty) return const [0x60, 0x00];
    if (value is Map && value.isEmpty) return const [0x70, 0x00];
    return null;
  }

  int _write(Object? value) {
    final inline = _inline(value);
    if (inline != null) {
      _pad();
      final position = _bytes.length;
      _bytes.addAll(inline);
      return position;
    }
    if (value is int) return _writeInt(value);
    if (value is double) return _writeDouble(value);
    if (value is String) return _writeBytes(0x40, utf8.encode(value));
    if (value is Uint8List) return _writeBytes(0x50, value);
    if (value is List) return _writeArray(value);
    if (value is Map<String, Object?>) return _writeDict(value);
    throw ArgumentError.value(value, 'value', 'Unsupported Fleece value');
  }

  int _writeInt(int value) {
    _pad();
    final position = _bytes.length;
    var length = 1;
    while (length < 8 && value.toSigned(length * 8) != value) {
      length++;
    }
    _bytes.add(0x10 | (length - 1));
    for (var index = 0; index < length; index++) {
      _bytes.add((value >> (8 * index)) & 0xFF);
    }
    return position;
  }

  int _writeDouble(double value) {
    _pad();
    final position = _bytes.length;
    final data = ByteData(8)..setFloat64(0, value, Endian.little);
    _bytes
      ..addAll(const [0x28, 0x00])
      ..addAll(data.buffer.asUint8List());
    return position;
  }

  int _writeBytes(int tag, List<int> payload) {
    _pad();
    final position = _bytes.length;
    if (payload.length < _inlineLengthLimit) {
      _bytes.add(tag | payload.length);
    } else {
      _bytes
        ..add(tag | 0x0F)
        ..addAll(_varint(payload.length));
    }
    _bytes.addAll(payload);
    return position;
  }

  int _writeArray(List<Object?> items) {
    _requireCount(items.length);
    final slots = [for (final item in items) _prepare(item)];
    _pad();
    final position = _bytes.length;
    _bytes
      ..add(0x60 | (items.length >> 8))
      ..add(items.length & 0xFF);
    slots.forEach(_writeSlot);
    return position;
  }

  int _writeDict(Map<String, Object?> entries) {
    _requireCount(entries.length);
    final slots = <_Slot>[];
    for (final entry in entries.entries) {
      final shared = sharedKeys.indexOf(entry.key);
      slots
        ..add(shared >= 0 ? _prepare(shared) : _prepare(entry.key))
        ..add(_prepare(entry.value));
    }
    _pad();
    final position = _bytes.length;
    _bytes
      ..add(0x70 | (entries.length >> 8))
      ..add(entries.length & 0xFF);
    slots.forEach(_writeSlot);
    return position;
  }

  _Slot _prepare(Object? value) {
    final inline = _inline(value);
    return inline != null ? _Slot.inline(inline) : _Slot.pointer(_write(value));
  }

  void _writeSlot(_Slot slot) {
    final inline = slot.inline;
    _bytes.addAll(inline ?? _pointer(_bytes.length, slot.target!));
  }

  List<int> _pointer(int position, int target) {
    final offset = (position - target) ~/ _slotWidth;
    if (offset <= 0 || offset > 0x3FFF) {
      throw StateError(
        'Fleece test document is too large for narrow pointers.',
      );
    }
    return [0x80 | (offset >> 8), offset & 0xFF];
  }

  List<int> _varint(int value) {
    final bytes = <int>[];
    var remaining = value;
    while (remaining >= 0x80) {
      bytes.add((remaining & 0x7F) | 0x80);
      remaining >>= 7;
    }
    bytes.add(remaining);
    return bytes;
  }

  void _requireCount(int count) {
    if (count > _maxCollectionCount) {
      throw ArgumentError.value(count, 'count', 'Collection is too large');
    }
  }

  void _pad() {
    if (_bytes.length.isOdd) _bytes.add(0x00);
  }
}

class _Slot {
  const _Slot.inline(List<int> this.inline) : target = null;
  const _Slot.pointer(int this.target) : inline = null;

  final List<int>? inline;
  final int? target;
}
