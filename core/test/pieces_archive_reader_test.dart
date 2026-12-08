import 'dart:io';

import 'package:kangoos_core/src/exchange/pieces/pieces_archive_reader.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

import 'support/fleece_writer.dart';

const _sharedKeys = ['id', 'created', 'value', 'text'];
const _keyStoreColumns =
    'key TEXT PRIMARY KEY, sequence INTEGER, flags INTEGER DEFAULT 0, '
    'version BLOB, body BLOB, extra BLOB, expiration INTEGER';

void main() {
  late Directory root;
  late Directory archive;
  final openDatabases = <Database>[];

  Database createArchive({bool writeAheadLog = false}) {
    final directory = Directory(p.join(archive.path, 'couchbase.cblite2'))
      ..createSync(recursive: true);
    final database = sqlite3.open(
      p.join(directory.path, PiecesArchiveReader.databaseFileName),
    );
    openDatabases.add(database);
    if (writeAheadLog) {
      database
        ..execute('PRAGMA journal_mode = WAL')
        ..execute('PRAGMA wal_autocheckpoint = 0');
    }
    database
      ..execute('CREATE TABLE kv_info ($_keyStoreColumns)')
      ..execute('CREATE TABLE "kv_.workstream\\Summaries" ($_keyStoreColumns)')
      ..execute('CREATE TABLE "kv_.annotations" ($_keyStoreColumns)')
      ..execute('CREATE TABLE "kv_del_.annotations" ($_keyStoreColumns)')
      ..execute('CREATE TABLE "kv_.annotations::fts" (docid INTEGER)')
      ..execute('INSERT INTO kv_info (key, body) VALUES (?, ?)', [
        'SharedKeys',
        FleeceWriter().encode(_sharedKeys),
      ]);
    return database;
  }

  void insert(Database database, String table, String key, Object? document) {
    database.execute('INSERT INTO "$table" (key, body) VALUES (?, ?)', [
      key,
      document == null
          ? null
          : FleeceWriter(sharedKeys: _sharedKeys).encode(document),
    ]);
  }

  setUp(() {
    root = Directory.systemTemp.createTempSync('kango-pieces-test-');
    archive = Directory(p.join(root.path, 'Pieces'))..createSync();
  });

  tearDown(() {
    for (final database in openDatabases) {
      database.dispose();
    }
    openDatabases.clear();
    root.deleteSync(recursive: true);
  });

  test(
    'lists collections with unescaped names and skips index tables',
    () async {
      final database = createArchive();
      insert(database, r'kv_.workstream\Summaries', 's1', {'id': 's1'});
      insert(database, 'kv_.annotations', 'a1', {'id': 'a1', 'text': 'one'});
      insert(database, 'kv_.annotations', 'a2', {'id': 'a2', 'text': 'two'});

      final reader = await PiecesArchiveReader.open(archive, scratch: root);
      addTearDown(reader.close);

      expect(
        {for (final c in reader.collections()) c.name: c.documentCount},
        {'annotations': 2, 'workstreamSummaries': 1},
      );
    },
  );

  test('decodes documents with the archive shared keys', () async {
    final database = createArchive();
    insert(database, r'kv_.workstream\Summaries', 's1', {
      'id': 's1',
      'created': {'value': '2026-10-18T18:37:33.000000Z'},
    });

    final reader = await PiecesArchiveReader.open(archive, scratch: root);
    addTearDown(reader.close);
    final documents = reader.documents('workstreamSummaries').toList();

    expect(documents.single.collection, 'workstreamSummaries');
    expect(documents.single.id, 's1');
    expect(documents.single.body, {
      'id': 's1',
      'created': {'value': '2026-10-18T18:37:33.000000Z'},
    });
  });

  test('reads documents that only exist in the write-ahead log', () async {
    final database = createArchive(writeAheadLog: true);
    insert(database, 'kv_.annotations', 'a1', {'id': 'a1', 'text': 'pending'});

    final reader = await PiecesArchiveReader.open(archive, scratch: root);
    addTearDown(reader.close);

    expect(reader.documents('annotations').single.body['text'], 'pending');
  });

  test('never writes to the original archive', () async {
    final database = createArchive();
    insert(database, 'kv_.annotations', 'a1', {'id': 'a1', 'text': 'one'});
    database.dispose();
    openDatabases.clear();
    final before = _snapshot(archive);

    final reader = await PiecesArchiveReader.open(archive, scratch: root);
    reader.documents('annotations').toList();
    await reader.close();

    expect(_snapshot(archive), before);
  });

  test(
    'skips empty bodies and reports documents that fail to decode',
    () async {
      final database = createArchive();
      insert(database, 'kv_.annotations', 'empty', null);
      insert(database, 'kv_.annotations', 'list', ['not', 'a', 'document']);
      database.execute(
        'INSERT INTO "kv_.annotations" (key, body) VALUES (?, ?)',
        [
          'broken',
          [0x80, 0x09],
        ],
      );
      insert(database, 'kv_.annotations', 'good', {'id': 'good'});
      final invalid = <PiecesInvalidDocument>[];

      final reader = await PiecesArchiveReader.open(archive, scratch: root);
      addTearDown(reader.close);
      final documents =
          reader.documents('annotations', onInvalid: invalid.add).toList();

      expect(documents.map((document) => document.id), ['good']);
      expect(invalid.map((document) => document.id), ['list', 'broken']);
    },
  );

  test('fails loudly on an invalid document without a handler', () async {
    final database = createArchive();
    insert(database, 'kv_.annotations', 'list', ['not', 'a', 'document']);

    final reader = await PiecesArchiveReader.open(archive, scratch: root);
    addTearDown(reader.close);

    expect(
      () => reader.documents('annotations').toList(),
      throwsFormatException,
    );
  });

  test('rejects shared keys that are not text', () {
    createArchive().execute('UPDATE kv_info SET body = ? WHERE key = ?', [
      FleeceWriter().encode(['id', 7]),
      'SharedKeys',
    ]);

    expect(
      PiecesArchiveReader.open(archive, scratch: root),
      throwsFormatException,
    );
  });

  test('rejects a folder without a Pieces database', () {
    expect(PiecesArchiveReader.open(archive), throwsFormatException);
  });

  test('rejects an unknown collection', () async {
    createArchive();

    final reader = await PiecesArchiveReader.open(archive, scratch: root);
    addTearDown(reader.close);

    expect(() => reader.documents('missing').toList(), throwsArgumentError);
  });
}

Map<String, String> _snapshot(Directory directory) => {
  for (final entity in directory.listSync(recursive: true))
    if (entity is File)
      p.relative(entity.path, from: directory.path):
          '${entity.lengthSync()}:${entity.lastModifiedSync().toIso8601String()}',
};
