import 'dart:convert';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:kangoos_core/kangoos_core.dart';
import 'package:kangoos_core/kangoos_core_storage.dart';
import 'package:test/test.dart';

import 'support/pieces_archive_fixture.dart';

const _eventOneAt = '2026-10-01T10:05:00.000Z';
const _eventTwoAt = '2026-10-01T10:20:00.000Z';
const _eventThreeAt = '2026-10-01T10:40:00.000Z';
const _rangeFrom = '2026-10-01T10:00:00.000Z';
const _rangeTo = '2026-10-01T11:30:00.000Z';
const _summaryAt = '2026-10-01T12:00:00.000Z';
const _documentsWithoutCredentials = 20;
const _credentialDocuments = 1;

void main() {
  late PiecesArchiveFixture fixture;
  late KangoosDatabase database;

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  tearDownAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = false);

  setUp(() {
    fixture = PiecesArchiveFixture.create();
    database = KangoosDatabase.memory();
    _seed(fixture);
  });

  tearDown(() async {
    await database.close();
    fixture.dispose();
  });

  Future<PiecesImportReport> import({
    PiecesImportOptions options = const PiecesImportOptions(),
    PiecesImportProgress? onProgress,
  }) async {
    final reader = await PiecesArchiveReader.open(
      fixture.archive,
      scratch: fixture.root,
    );
    try {
      return await PiecesImporter(
        database: database,
        reader: reader,
        options: options,
        onProgress: onProgress,
      ).run();
    } finally {
      await reader.close();
    }
  }

  Future<List<ImportedDocument>> archived(String collection) =>
      (database.select(database.importedDocuments)
        ..where((row) => row.collection.equals(collection))).get();

  Future<Set<String>> erasedIds(String collection) async => {
    for (final row in await archived(collection))
      if (row.body == erasedImportedDocumentBody) row.externalId,
  };

  Future<Map<String, Object?>> archivedBody(String collection) async =>
      jsonDecode((await archived(collection)).single.body)
          as Map<String, Object?>;

  Future<Activity> activityFor(String eventId) async =>
      (await database.allActivities()).singleWhere(
        (activity) =>
            activity.sourceId == '$piecesActivitySourcePrefix$eventId',
      );

  Future<MemoryEpisode> episodeFor(String summaryId) =>
      (database.select(database.memoryEpisodes)..where(
        (row) => row.sourceKey.equals('$piecesEpisodeSourcePrefix$summaryId'),
      )).getSingle();

  bool sameMoment(DateTime actual, String iso) =>
      actual.isAtSameMomentAs(DateTime.parse(iso));

  test('projects events into activities', () async {
    final report = await import();

    final screen = await activityFor('e1');
    final clipboard = await activityFor('e2');
    final audio = await activityFor('e3');

    expect(report.activities, 3);
    expect(await database.allActivities(), hasLength(3));
    expect(
      (await database.allActivities()).map((activity) => activity.origin),
      everyElement(ActivityOrigin.imported),
    );
    expect(screen.appName, 'Code');
    expect(screen.windowTitle, 'reader.dart - KangoOS');
    expect(screen.capturedText, 'Editing the reader\nEditing a Dart file.');
    expect(screen.capturedUrl, 'https://example.com/docs');
    expect(screen.capturedScreenText, 'class Reader');
    expect(sameMoment(screen.capturedAt, _eventOneAt), isTrue);
    expect(clipboard.appName, 'Chrome');
    expect(clipboard.capturedClipboard, 'copied text');
    expect(audio.appName, 'Pieces');
    expect(audio.windowTitle, '');
    expect(audio.capturedAudioText, 'spoken words');
  });

  test('projects summaries into episodes linked to their activities', () async {
    final report = await import();

    final episode = await episodeFor('w1');
    final expectedActivities = [
      (await activityFor('e1')).id,
      (await activityFor('e2')).id,
    ];

    expect(report.episodes, 2);
    expect(episode.title, 'Importer work');
    expect(episode.summary, 'Worked on the importer.');
    expect(sameMoment(episode.startedAt, _rangeFrom), isTrue);
    expect(sameMoment(episode.endedAt, _rangeTo), isTrue);
    expect(episode.topics, ['dart', 'fleece']);
    expect(episode.applications, ['Code']);
    expect(episode.decisions, ['Read the archive directly']);
    expect(episode.actionItems, ['Write the importer']);
    expect(episode.sourceActivityIds, expectedActivities);
    expect(episode.formationStatus, MemoryFormationStatus.enriched);
    expect(episode.formationModelId, 'pieces');
  });

  test('falls back to the description and the creation time', () async {
    await import();

    final episode = await episodeFor('w2');

    expect(episode.title, 'Short description.');
    expect(episode.summary, 'Short description.');
    expect(sameMoment(episode.startedAt, _summaryAt), isTrue);
    expect(episode.endedAt.isAtSameMomentAs(episode.startedAt), isTrue);
  });

  test('projects user and assistant messages in order', () async {
    final report = await import();

    final conversations = await database.select(database.conversations).get();
    final messages = await database.messagesForConversation(
      conversations.single.id,
    );

    expect(report.conversations, 1);
    expect(report.messages, 2);
    expect(messages.map((message) => message.content), ['Question', 'Answer']);
    expect(messages.map((message) => message.role), [
      LlmRole.user,
      LlmRole.assistant,
    ]);
  });

  test('archives every document and withholds credentials', () async {
    final report = await import();

    final conversation = await archivedBody('conversations');

    expect(report.archived, _documentsWithoutCredentials);
    expect(report.credentialDocumentsSkipped, _credentialDocuments);
    expect(await archived('oauthTokens'), isEmpty);
    expect(conversation['model_inventory_selection'], {'provider': 'local'});
    expect(await archived('conversationMessages'), hasLength(4));
    expect(await archived('workstreamEvents'), hasLength(4));
  });

  test('imports credentials when asked to', () async {
    final report = await import(
      options: const PiecesImportOptions(includeCredentials: true),
    );

    final conversation = await archivedBody('conversations');
    final selection =
        conversation['model_inventory_selection'] as Map<String, Object?>;

    expect(
      report.archived,
      _documentsWithoutCredentials + _credentialDocuments,
    );
    expect(report.credentialDocumentsSkipped, 0);
    expect(await archived('oauthTokens'), hasLength(1));
    expect(selection['credential'], {'masked_api_key': 'sk-***'});
  });

  test('links archived documents to the rows they produced', () async {
    await import();

    final events = await archived('workstreamEvents');
    final projected = events.singleWhere((row) => row.externalId == 'e1');
    final unprojected = events.singleWhere((row) => row.externalId == 'e4');

    expect(projected.nativeTable, 'activities');
    expect(projected.nativeId, (await activityFor('e1')).id);
    expect(unprojected.nativeTable, isNull);
    expect(unprojected.nativeId, isNull);
  });

  test('importing twice adds nothing', () async {
    await import();

    final second = await import();

    expect(second.archived, 0);
    expect(second.alreadyImported, _documentsWithoutCredentials);
    expect(second.activities, 0);
    expect(await database.allActivities(), hasLength(3));
    expect(await database.select(database.memoryEpisodes).get(), hasLength(2));
    expect(await database.select(database.conversations).get(), hasLength(1));
  });

  test('a dry run reports the same totals and writes nothing', () async {
    final report = await import(
      options: const PiecesImportOptions(dryRun: true),
    );

    expect(report.dryRun, isTrue);
    expect(report.archived, _documentsWithoutCredentials);
    expect(report.activities, 3);
    expect(report.episodes, 2);
    expect(report.conversations, 1);
    expect(report.messages, 2);
    expect(await database.allActivities(), isEmpty);
    expect(await database.select(database.importedDocuments).get(), isEmpty);
    expect(await database.select(database.memoryEpisodes).get(), isEmpty);
  });

  test('counts the imported memory that is currently stored', () async {
    await import();

    final stored = await piecesStoredMemory(database);

    expect(stored.archived, _documentsWithoutCredentials);
    expect(stored.activities, 3);
    expect(stored.episodes, 2);
  });

  test('reports documents that cannot be decoded', () async {
    final report = await import();

    expect(report.invalidDocuments.single.collection, 'tags');
    expect(report.invalidDocuments.single.id, 'broken');
  });

  test('reports progress per collection', () async {
    final totals = <String, int>{};

    await import(
      onProgress: (collection, processed, total) => totals[collection] = total,
    );

    expect(totals['workstreamEvents'], 4);
    expect(totals['tags'], 3);
  });

  test('deleting an imported activity erases its archived document', () async {
    await import();

    await database.deleteActivity((await activityFor('e1')).id);

    final events = await archived('workstreamEvents');
    final erased = events.singleWhere((row) => row.externalId == 'e1');
    final kept = events.singleWhere((row) => row.externalId == 'e2');
    expect(erased.body, erasedImportedDocumentBody);
    expect(erased.nativeId, isNull);
    expect(kept.body, isNot(erasedImportedDocumentBody));
    expect(kept.nativeId, isNotNull);
  });

  test('a deleted item does not come back on the next import', () async {
    await import();
    await database.deleteActivity((await activityFor('e1')).id);

    final second = await import();

    expect(second.activities, 0);
    expect(await database.allActivities(), hasLength(2));
    expect(await erasedIds('workstreamEvents'), {'e1'});
  });

  test('deleting an episode erases the documents holding its text', () async {
    await import();

    await SqliteEpisodeRepository(database).delete((await episodeFor('w1')).id);

    expect(await erasedIds('workstreamSummaries'), {'w1'});
    expect(await erasedIds('annotations'), {'a1', 'a2'});
    expect(await erasedIds('signals'), {'g1', 'g2', 'g3'});
    expect(await erasedIds('tags'), isEmpty);
    expect(await erasedIds('workstreamEvents'), isEmpty);
    expect(await database.select(database.importedDocumentLinks).get(), [
      isA<ImportedDocumentLink>().having(
        (link) => link.nativeId,
        'nativeId',
        (await episodeFor('w2')).id,
      ),
    ]);
  });

  test('links made by an earlier import are not duplicated', () async {
    await import();
    final links = await database.select(database.importedDocumentLinks).get();

    await import();

    expect(links, hasLength(6));
    expect(
      await database.select(database.importedDocumentLinks).get(),
      hasLength(6),
    );
  });

  test('removing one kind of content erases the archived document', () async {
    await import();

    await SqliteMemoryDeletion(database).delete(
      const MemoryDeletionFilter(modalities: {MemoryModality.clipboard}),
    );

    expect((await activityFor('e2')).capturedClipboard, isNull);
    expect(await erasedIds('workstreamEvents'), {'e2'});
  });

  test('deleting a conversation erases its archived documents', () async {
    await import();
    final conversation =
        await database.select(database.conversations).getSingle();

    await database.deleteConversation(conversation.id);

    expect(await erasedIds('conversations'), {'c1'});
    expect(await erasedIds('conversationMessages'), {'m1', 'm2'});
  });

  test('clearing memory erases the archive and spares conversations', () async {
    await import();

    await SqliteMemoryDeletion(database).delete(const MemoryDeletionFilter());

    expect(await erasedIds('workstreamEvents'), {'e1', 'e2', 'e3', 'e4'});
    expect(await erasedIds('workstreamSummaries'), {'w1', 'w2'});
    expect(await erasedIds('tags'), {'t1', 't2'});
    expect(await erasedIds('conversations'), isEmpty);
    expect(await erasedIds('conversationMessages'), {'m3', 'm4'});
    expect(await database.select(database.conversations).get(), hasLength(1));
  });

  test('retention leaves the archive untouched', () async {
    await import();

    await SqliteMemoryDeletion(database).delete(
      MemoryDeletionFilter(end: DateTime(2100), preserveImported: true),
    );

    expect(await database.allActivities(), hasLength(3));
    expect(await erasedIds('workstreamEvents'), isEmpty);
    expect(await erasedIds('tags'), isEmpty);
  });
}

void _seed(PiecesArchiveFixture fixture) {
  Map<String, Object?> message(String at, String role, String raw) => {
    'created': stamp(at),
    'role': role,
    'conversation': {'id': 'c1'},
    'fragment': {
      'string': {'raw': raw},
    },
  };

  fixture
    ..add('tags', 't1', {'text': 'dart'})
    ..add('tags', 't2', {'text': 'fleece'})
    ..addRaw('tags', 'broken', [0x80, 0x09])
    ..add('annotations', 'a1', {
      'type': 'DESCRIPTION',
      'text': 'Short description.',
    })
    ..add('annotations', 'a2', {
      'type': 'SUMMARY',
      'text': 'Worked on the importer.',
    })
    ..add('ranges', 'r1', {'from': stamp(_rangeFrom), 'to': stamp(_rangeTo)})
    ..add('signals', 'g1', {
      'category': 'DECISION',
      'name': 'Read the archive directly',
    })
    ..add('signals', 'g2', {'category': 'TASK', 'name': 'Write the importer'})
    ..add('signals', 'g3', {'category': 'PROBLEM', 'name': 'Opaque format'})
    ..add('workstreamPatternEngineSources', 's1', {
      'raw': {'application': 'Code'},
      'readable': 'CODE',
    })
    ..add('workstreamEvents', 'e1', {
      'created': stamp(_eventOneAt),
      'title': 'Editing the reader',
      'description': 'Editing a Dart file.',
      'windowTitle': 'UNKNOWN',
      'context': {
        'native_ocr': {
          'appTitle': 'Code',
          'windowTitle': 'reader.dart - KangoOS',
          'ocrText': 'class Reader',
          'browserUrl': 'https://example.com/docs',
        },
      },
    })
    ..add('workstreamEvents', 'e2', {
      'created': stamp(_eventTwoAt),
      'context': {
        'native_clipboard': {
          'appTitle': 'Chrome',
          'windowTitle': 'Docs',
          'content': {'text': 'copied text'},
        },
      },
    })
    ..add('workstreamEvents', 'e3', {
      'created': stamp(_eventThreeAt),
      'context': {
        'native_audio': {
          'content': {'text': 'spoken words'},
        },
      },
    })
    ..add('workstreamEvents', 'e4', {'title': 'No timestamp'})
    ..add('workstreamSummaries', 'w1', {
      'created': stamp(_summaryAt),
      'name': 'Importer work',
      'annotations': relation(['a1', 'a2']),
      'ranges': relation(['r1']),
      'tags': relation(['t1', 't2']),
      'signals': relation(['g1', 'g2', 'g3']),
      'sources': relation(['s1']),
      'events': relation(['e1', 'e2', 'missing']),
    })
    ..add('workstreamSummaries', 'w2', {
      'created': stamp(_summaryAt),
      'name': '',
      'annotations': relation(['a1']),
    })
    ..add('conversations', 'c1', {
      'created': stamp('2026-10-02T09:00:00.000Z'),
      'updated': stamp('2026-10-02T09:05:00.000Z'),
      'name': 'Chat',
      'model_inventory_selection': {
        'provider': 'local',
        'credential': {'masked_api_key': 'sk-***'},
      },
    })
    ..add(
      'conversationMessages',
      'm2',
      message('2026-10-02T09:01:00.000Z', 'ASSISTANT', 'Answer'),
    )
    ..add(
      'conversationMessages',
      'm1',
      message('2026-10-02T09:00:30.000Z', 'USER', 'Question'),
    )
    ..add(
      'conversationMessages',
      'm3',
      message('2026-10-02T09:00:45.000Z', 'SYSTEM_TOOL_CALL', 'tool output'),
    )
    ..add(
      'conversationMessages',
      'm4',
      message('2026-10-02T09:02:00.000Z', 'USER', ''),
    )
    ..add('oauthTokens', 'o1', {'access_token': 'secret'});
}
