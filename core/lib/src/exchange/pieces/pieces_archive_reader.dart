import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

import 'fleece_decoder.dart';

class PiecesDocument {
  const PiecesDocument({
    required this.collection,
    required this.id,
    required this.body,
  });

  final String collection;
  final String id;
  final Map<String, Object?> body;
}

class PiecesCollection {
  const PiecesCollection({required this.name, required this.documentCount});

  final String name;
  final int documentCount;
}

class PiecesInvalidDocument {
  const PiecesInvalidDocument({
    required this.collection,
    required this.id,
    required this.reason,
  });

  final String collection;
  final String id;
  final String reason;
}

class PiecesArchiveReader {
  PiecesArchiveReader._(this._database, this._workingCopy, this._sharedKeys);

  static const databaseFileName = 'db.sqlite3';
  static const _walSuffix = '-wal';
  static const _collectionPrefix = 'kv_.';
  static const _indexSeparator = '::';
  static const _infoTable = 'kv_info';
  static const _sharedKeysDocument = 'SharedKeys';
  static const _uppercaseEscape = r'\';
  static const _candidateLocations = [
    [databaseFileName],
    ['couchbase.cblite2', databaseFileName],
    ['Pieces', 'couchbase.cblite2', databaseFileName],
  ];

  final Database _database;
  final Directory _workingCopy;
  final List<String> _sharedKeys;

  static File? locateDatabase(Directory archive) {
    for (final segments in _candidateLocations) {
      final candidate = File(p.joinAll([archive.path, ...segments]));
      if (candidate.existsSync()) return candidate;
    }
    return null;
  }

  static Future<PiecesArchiveReader> open(
    Directory archive, {
    Directory? scratch,
  }) async {
    final source = locateDatabase(archive);
    if (source == null) {
      throw FormatException('No Pieces database found under ${archive.path}.');
    }
    final workingCopy = await (scratch ?? Directory.systemTemp).createTemp(
      'kango-pieces-',
    );
    final copy = await source.copy(p.join(workingCopy.path, databaseFileName));
    final wal = File('${source.path}$_walSuffix');
    if (await wal.exists()) {
      await wal.copy('${copy.path}$_walSuffix');
    }
    final database = sqlite3.open(copy.path);
    try {
      return PiecesArchiveReader._(
        database,
        workingCopy,
        _readSharedKeys(database),
      );
    } on Object {
      database.dispose();
      await workingCopy.delete(recursive: true);
      rethrow;
    }
  }

  static List<String> _readSharedKeys(Database database) {
    final hasInfo =
        database.select(
          "SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = ?",
          [_infoTable],
        ).isNotEmpty;
    if (!hasInfo) {
      throw const FormatException('Not a Couchbase Lite database.');
    }
    final rows = database.select('SELECT body FROM $_infoTable WHERE key = ?', [
      _sharedKeysDocument,
    ]);
    if (rows.isEmpty) return const [];
    final body = rows.first['body'];
    if (body is! Uint8List || body.isEmpty) return const [];
    final decoded = FleeceDecoder.decode(body);
    if (decoded is! List || decoded.any((key) => key is! String)) {
      throw const FormatException('Pieces shared keys are malformed.');
    }
    return decoded.cast<String>();
  }

  List<PiecesCollection> collections() {
    final tables = _collectionTables();
    return [
      for (final table in tables)
        PiecesCollection(
          name: _collectionName(table),
          documentCount:
              _database
                      .select('SELECT COUNT(*) AS total FROM ${_quote(table)}')
                      .first['total']
                  as int,
        ),
    ];
  }

  List<String> _collectionTables() {
    final rows = _database.select(
      "SELECT name FROM sqlite_master WHERE type = 'table' ORDER BY name",
    );
    return [
      for (final row in rows)
        if (_isCollectionTable(row['name'] as String)) row['name'] as String,
    ];
  }

  Iterable<PiecesDocument> documents(
    String collection, {
    void Function(PiecesInvalidDocument invalid)? onInvalid,
  }) sync* {
    final table = _tableName(collection);
    final statement = _database.prepare(
      'SELECT key, body FROM ${_quote(table)} ORDER BY rowid',
    );
    try {
      final cursor = statement.selectCursor();
      while (cursor.moveNext()) {
        final row = cursor.current;
        final id = row['key'] as String;
        final body = row['body'];
        if (body is! Uint8List || body.isEmpty) continue;
        final decoded = _decode(collection, id, body, onInvalid);
        if (decoded != null) yield decoded;
      }
    } finally {
      statement.dispose();
    }
  }

  PiecesDocument? _decode(
    String collection,
    String id,
    Uint8List body,
    void Function(PiecesInvalidDocument invalid)? onInvalid,
  ) {
    try {
      final decoded = FleeceDecoder.decode(body, sharedKeys: _sharedKeys);
      if (decoded is Map<String, Object?>) {
        return PiecesDocument(collection: collection, id: id, body: decoded);
      }
      _reportInvalid(
        collection,
        id,
        'Document root is not a dictionary.',
        onInvalid,
      );
      return null;
    } on FormatException catch (error) {
      _reportInvalid(collection, id, error.message, onInvalid);
      return null;
    }
  }

  void _reportInvalid(
    String collection,
    String id,
    String reason,
    void Function(PiecesInvalidDocument invalid)? onInvalid,
  ) {
    final invalid = PiecesInvalidDocument(
      collection: collection,
      id: id,
      reason: reason,
    );
    if (onInvalid == null) {
      throw FormatException('$collection/$id: $reason');
    }
    onInvalid(invalid);
  }

  Future<void> close() async {
    _database.dispose();
    await _workingCopy.delete(recursive: true);
  }

  bool _isCollectionTable(String table) =>
      table.startsWith(_collectionPrefix) && !table.contains(_indexSeparator);

  String _collectionName(String table) => table
      .substring(_collectionPrefix.length)
      .replaceAll(_uppercaseEscape, '');

  String _tableName(String collection) {
    for (final table in _collectionTables()) {
      if (_collectionName(table) == collection) return table;
    }
    throw ArgumentError.value(collection, 'collection', 'Unknown collection');
  }

  String _quote(String identifier) => '"${identifier.replaceAll('"', '""')}"';
}
