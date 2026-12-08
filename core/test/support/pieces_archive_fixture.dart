import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

import 'fleece_writer.dart';

class PiecesArchiveFixture {
  PiecesArchiveFixture._(this.root, this.archive, this._database);

  factory PiecesArchiveFixture.create() {
    final root = Directory.systemTemp.createTempSync('kango-pieces-fixture-');
    final archive = Directory(p.join(root.path, 'Pieces'));
    final directory = Directory(p.join(archive.path, 'couchbase.cblite2'))
      ..createSync(recursive: true);
    final database =
        sqlite3.open(p.join(directory.path, 'db.sqlite3'))
          ..execute('CREATE TABLE kv_info ($_columns)')
          ..execute('INSERT INTO kv_info (key, body) VALUES (?, ?)', [
            'SharedKeys',
            FleeceWriter().encode(sharedKeys),
          ]);
    return PiecesArchiveFixture._(root, archive, database);
  }

  static const sharedKeys = [
    'id',
    'created',
    'updated',
    'value',
    'text',
    'type',
    'indices',
    'iterable',
  ];
  static const _columns =
      'key TEXT PRIMARY KEY, sequence INTEGER, flags INTEGER DEFAULT 0, '
      'version BLOB, body BLOB, extra BLOB, expiration INTEGER';

  final Directory root;
  final Directory archive;
  final Database _database;
  final _tables = <String>{};

  void add(String collection, String id, Map<String, Object?> document) =>
      addRaw(
        collection,
        id,
        FleeceWriter(sharedKeys: sharedKeys).encode({'id': id, ...document}),
      );

  void addRaw(String collection, String id, List<int> body) {
    final table = _table(collection);
    if (_tables.add(table)) {
      _database.execute('CREATE TABLE "$table" ($_columns)');
    }
    _database.execute('INSERT INTO "$table" (key, body) VALUES (?, ?)', [
      id,
      body,
    ]);
  }

  void dispose() {
    _database.dispose();
    root.deleteSync(recursive: true);
  }

  String _table(String collection) {
    final escaped = collection.replaceAllMapped(
      RegExp('[A-Z]'),
      (match) => '\\${match[0]}',
    );
    return 'kv_.$escaped';
  }
}

Map<String, Object?> relation(List<String> ids) => {
  'indices': {for (final (index, id) in ids.indexed) id: index},
  'iterable': <Object?>[],
};

Map<String, Object?> stamp(String iso) => {'value': iso};
