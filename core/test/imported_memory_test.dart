import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:kangoos_core/kangoos_core.dart';
import 'package:kangoos_core/kangoos_core_storage.dart';
import 'package:test/test.dart';

void main() {
  late KangoosDatabase database;
  final old = DateTime(2026, 1, 10, 9);
  final cutoff = DateTime(2026, 6, 1);

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  tearDownAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = false);

  setUp(() => database = KangoosDatabase.memory());
  tearDown(() => database.close());

  Future<int> logActivity(String window, {String? sourceId, DateTime? at}) =>
      database.logActivity(
        ActivitiesCompanion.insert(
          appName: 'Code',
          windowTitle: window,
          sourceId: Value(sourceId),
          capturedAt: Value(at ?? old),
        ),
      );

  Future<int> insertEpisode(String sourceKey) => database
      .into(database.memoryEpisodes)
      .insert(
        MemoryEpisodesCompanion.insert(
          sourceKey: sourceKey,
          startedAt: old,
          endedAt: old.add(const Duration(hours: 1)),
          title: sourceKey,
          summary: 'summary',
        ),
      );

  Future<void> seedOldMemory() async {
    await logActivity('native');
    await logActivity('imported', sourceId: '${piecesActivitySourcePrefix}e1');
    await insertEpisode('native-episode');
    await insertEpisode('${piecesEpisodeSourcePrefix}w1');
  }

  test('retention keeps imported activities and episodes', () async {
    await seedOldMemory();

    final result = await SqliteMemoryDeletion(database).delete(
      MemoryDeletionFilter(end: cutoff, preserveImported: true),
    );

    final activities = await database.allActivities();
    final episodes = await database.select(database.memoryEpisodes).get();
    expect(result.activities, 1);
    expect(result.episodes, 1);
    expect(activities.single.windowTitle, 'imported');
    expect(episodes.single.sourceKey, '${piecesEpisodeSourcePrefix}w1');
  });

  test('an explicit deletion still removes imported memory', () async {
    await seedOldMemory();

    await SqliteMemoryDeletion(database).delete(MemoryDeletionFilter(end: cutoff));

    expect(await database.allActivities(), isEmpty);
    expect(await database.select(database.memoryEpisodes).get(), isEmpty);
  });

  test('formation skips imported activities', () async {
    final first = await logActivity('native one');
    await logActivity(
      'imported',
      sourceId: '${piecesActivitySourcePrefix}e1',
      at: old.add(const Duration(minutes: 5)),
    );
    final second = await logActivity(
      'native two',
      at: old.add(const Duration(minutes: 10)),
    );
    final episodes = SqliteEpisodeRepository(database);

    final report = await MemoryFormationService(
      activities: SqliteActivityRepository(database),
      episodes: episodes,
    ).formBetween(
      old.subtract(const Duration(hours: 1)),
      old.add(const Duration(hours: 1)),
      indexEmbeddings: false,
    );

    expect(report.created, 1);
    expect((await episodes.recent()).single.sourceActivityIds, [first, second]);
  });

  test('formation creates nothing from imported activities alone', () async {
    await logActivity('imported', sourceId: '${piecesActivitySourcePrefix}e1');

    final report = await MemoryFormationService(
      activities: SqliteActivityRepository(database),
      episodes: SqliteEpisodeRepository(database),
    ).formBetween(
      old.subtract(const Duration(hours: 1)),
      old.add(const Duration(hours: 1)),
      indexEmbeddings: false,
    );

    expect(report.created, 0);
  });

  test('schema 22 gains the import archive without losing data', () async {
    final directory = Directory.systemTemp.createTempSync('kangoos_import_');
    addTearDown(() => directory.deleteSync(recursive: true));
    final file = File('${directory.path}/kangoos.db');
    final previous = KangoosDatabase.native(file);
    await previous.createSnippet(
      SnippetsCompanion.insert(title: 'Preserved', content: 'Existing data'),
    );
    await previous.customStatement('DROP TABLE imported_documents;');
    await previous.customStatement('PRAGMA user_version = 22;');
    await previous.close();

    final upgraded = KangoosDatabase.native(file);
    addTearDown(upgraded.close);
    await upgraded
        .into(upgraded.importedDocuments)
        .insert(
          ImportedDocumentsCompanion.insert(
            source: piecesImportSource,
            collection: 'tags',
            externalId: 't1',
            body: '{}',
          ),
        );

    expect((await upgraded.allSnippets()).single.title, 'Preserved');
    expect(
      await upgraded.select(upgraded.importedDocuments).get(),
      hasLength(1),
    );
    expect(KangoosDatabase.currentSchemaVersion, 24);
  });

  test('schema 23 learns to erase archived documents', () async {
    final directory = Directory.systemTemp.createTempSync('kangoos_import_');
    addTearDown(() => directory.deleteSync(recursive: true));
    final file = File('${directory.path}/kangoos.db');
    final previous = KangoosDatabase.native(file);
    final activityId = await previous.logActivity(
      ActivitiesCompanion.insert(
        appName: 'Code',
        windowTitle: 'imported',
        sourceId: const Value('${piecesActivitySourcePrefix}e1'),
      ),
    );
    await previous
        .into(previous.importedDocuments)
        .insert(
          ImportedDocumentsCompanion.insert(
            source: piecesImportSource,
            collection: 'workstreamEvents',
            externalId: 'e1',
            body: '{"title":"kept until deleted"}',
            nativeTable: const Value('activities'),
            nativeId: Value(activityId),
          ),
        );
    for (final statement in const [
      'DROP TRIGGER imported_documents_activities_ad;',
      'DROP TRIGGER imported_documents_activities_au;',
      'DROP TRIGGER imported_documents_memory_episodes_ad;',
      'DROP TRIGGER imported_documents_conversations_ad;',
      'DROP TRIGGER imported_documents_conversation_messages_ad;',
      'DROP INDEX imported_documents_native;',
      'DROP TABLE imported_document_links;',
      'PRAGMA user_version = 23;',
    ]) {
      await previous.customStatement(statement);
    }
    await previous.close();

    final upgraded = KangoosDatabase.native(file);
    addTearDown(upgraded.close);
    await upgraded.deleteActivity(activityId);

    final document =
        await upgraded.select(upgraded.importedDocuments).getSingle();
    expect(document.body, erasedImportedDocumentBody);
    expect(document.nativeId, isNull);
  });
}
