import 'dart:typed_data';

import 'package:kangoos_core/src/exchange/pieces/fleece_decoder.dart';
import 'package:test/test.dart';

import 'support/fleece_writer.dart';

void main() {
  Object? roundTrip(Object? value, {List<String> sharedKeys = const []}) =>
      FleeceDecoder.decode(
        FleeceWriter(sharedKeys: sharedKeys).encode(value),
        sharedKeys: sharedKeys,
      );

  group('FleeceDecoder', () {
    test('decodes scalars', () {
      expect(roundTrip(null), isNull);
      expect(roundTrip(true), isTrue);
      expect(roundTrip(false), isFalse);
      expect(roundTrip(0), 0);
      expect(roundTrip(-1), -1);
      expect(roundTrip(2047), 2047);
      expect(roundTrip(-2048), -2048);
      expect(roundTrip(2048), 2048);
      expect(roundTrip(-70000), -70000);
      expect(roundTrip(1733670000000), 1733670000000);
      expect(roundTrip(0.25), 0.25);
      expect(roundTrip(''), '');
      expect(roundTrip('a'), 'a');
      expect(roundTrip('memória'), 'memória');
    });

    test('decodes strings that need a varint length', () {
      final long = 'x' * 300;

      expect(roundTrip(long), long);
    });

    test('decodes binary payloads', () {
      final payload = Uint8List.fromList([0, 1, 2, 250, 255]);

      expect(roundTrip(payload), payload);
    });

    test('decodes nested collections in order', () {
      final document = {
        'id': '9f2c1d7e-0000-4000-8000-000000000001',
        'created': {'value': '2026-10-18T18:37:33.000000Z'},
        'events': {
          'indices': {'a1': 0, 'b2': 1},
          'iterable': <Object?>[],
        },
        'tags': ['dart', 'fleece', 3, null, true],
        'score': 0.5,
      };

      expect(roundTrip(document), document);
    });

    test('resolves shared keys stored as small integers', () {
      const sharedKeys = ['id', 'created', 'value'];
      final document = {
        'id': 'abc',
        'created': {'value': 'now'},
        'local': 1,
      };

      expect(roundTrip(document, sharedKeys: sharedKeys), document);
    });

    test('rejects an unknown shared key', () {
      final encoded = FleeceWriter(sharedKeys: const ['id']).encode({'id': 1});

      expect(() => FleeceDecoder.decode(encoded), throwsFormatException);
    });

    test('decodes a wide array with an inline value', () {
      final data = Uint8List.fromList([
        0x68,
        0x01,
        0x00,
        0x05,
        0x00,
        0x00,
        0x80,
        0x03,
      ]);

      expect(FleeceDecoder.decode(data), [5]);
    });

    test('follows a wide pointer inside a wide array', () {
      final data = Uint8List.fromList([
        0x46,
        0x68,
        0x65,
        0x6C,
        0x6C,
        0x6F,
        0x21,
        0x00,
        0x68,
        0x01,
        0x80,
        0x00,
        0x00,
        0x05,
        0x80,
        0x03,
      ]);

      expect(FleeceDecoder.decode(data), ['hello!']);
    });

    test('reads a collection count stored as a varint', () {
      final data = Uint8List.fromList([
        0x67,
        0xFF,
        0x02,
        0x00,
        0x00,
        0x07,
        0x00,
        0x08,
        0x80,
        0x04,
      ]);

      expect(FleeceDecoder.decode(data), [7, 8]);
    });

    test('rejects truncated and malformed data', () {
      expect(
        () => FleeceDecoder.decode(Uint8List.fromList([0x80])),
        throwsFormatException,
      );
      expect(
        () => FleeceDecoder.decode(Uint8List.fromList([0x80, 0x09])),
        throwsFormatException,
      );
      expect(
        () => FleeceDecoder.decode(Uint8List.fromList([0x60, 0x05])),
        throwsFormatException,
      );
    });

    test('rejects external pointers', () {
      expect(
        () =>
            FleeceDecoder.decode(Uint8List.fromList([0x00, 0x01, 0xC0, 0x01])),
        throwsFormatException,
      );
    });
  });
}
