import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';

import '../../database/database.dart';
import '../../database/tables/memory_episodes_table.dart';
import '../../llm/llm_provider.dart';
import '../../memory/imported_memory.dart';
import 'pieces_archive_reader.dart';

class PiecesImportOptions {
  const PiecesImportOptions({
    this.dryRun = false,
    this.includeCredentials = false,
  });

  final bool dryRun;
  final bool includeCredentials;
}

class PiecesImportReport {
  const PiecesImportReport({
    required this.dryRun,
    required this.archivedByCollection,
    required this.alreadyImported,
    required this.activities,
    required this.episodes,
    required this.conversations,
    required this.messages,
    required this.credentialDocumentsSkipped,
    required this.invalidDocuments,
  });

  final bool dryRun;
  final Map<String, int> archivedByCollection;
  final int alreadyImported;
  final int activities;
  final int episodes;
  final int conversations;
  final int messages;
  final int credentialDocumentsSkipped;
  final List<PiecesInvalidDocument> invalidDocuments;

  int get archived =>
      archivedByCollection.values.fold(0, (total, count) => total + count);
}

typedef PiecesImportProgress =
    void Function(String collection, int processed, int total);

class PiecesStoredMemory {
  const PiecesStoredMemory({
    required this.archived,
    required this.activities,
    required this.episodes,
  });

  final int archived;
  final int activities;
  final int episodes;
}

Future<PiecesStoredMemory> piecesStoredMemory(KangoosDatabase database) async {
  Future<int> count(String sql, List<String> arguments) async => (await database
          .customSelect(
            sql,
            variables: arguments.map(Variable.withString).toList(),
          )
          .getSingle())
      .read<int>('total');

  return PiecesStoredMemory(
    archived: await count(
      'SELECT COUNT(*) AS total FROM imported_documents WHERE source = ?',
      [piecesImportSource],
    ),
    activities: await count(
      'SELECT COUNT(*) AS total FROM activities '
      'WHERE origin = ? AND source_id LIKE ?',
      [ActivityOrigin.imported.name, '$piecesActivitySourcePrefix%'],
    ),
    episodes: await count(
      'SELECT COUNT(*) AS total FROM memory_episodes WHERE source_key LIKE ?',
      ['$piecesEpisodeSourcePrefix%'],
    ),
  );
}

Future<PiecesImportReport> importPiecesArchive(
  KangoosDatabase database,
  Directory archive, {
  PiecesImportOptions options = const PiecesImportOptions(),
  PiecesImportProgress? onProgress,
}) async {
  final reader = await PiecesArchiveReader.open(archive);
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

class PiecesImporter {
  PiecesImporter({
    required this.database,
    required this.reader,
    this.options = const PiecesImportOptions(),
    this.onProgress,
  });

  static const _batchSize = 1000;
  static const _events = 'workstreamEvents';
  static const _summaries = 'workstreamSummaries';
  static const _conversations = 'conversations';
  static const _messages = 'conversationMessages';
  static const _annotations = 'annotations';
  static const _ranges = 'ranges';
  static const _tags = 'tags';
  static const _signals = 'signals';
  static const _sources = 'workstreamPatternEngineSources';
  static const _episodeSourceRelations = [_annotations, _signals];
  static const _linkChunkSize = 500;
  static const _projectedCollections = {
    _events,
    _summaries,
    _conversations,
    _messages,
  };
  static const _credentialCollections = {
    'oauthTokens',
    'pkceChallenges',
    'pkceCodes',
  };
  static const _credentialPath = ['model_inventory_selection', 'credential'];
  static const _activitiesTable = 'activities';
  static const _episodesTable = 'memory_episodes';
  static const _conversationsTable = 'conversations';
  static const _messagesTable = 'conversation_messages';
  static const _unknown = 'UNKNOWN';
  static const _fallbackApplication = 'Pieces';
  static const _fallbackTitle = 'Pieces summary';
  static const _formationModelId = 'pieces';
  static const _summaryAnnotation = 'SUMMARY';
  static const _descriptionAnnotation = 'DESCRIPTION';
  static const _decisionSignal = 'DECISION';
  static const _taskSignal = 'TASK';
  static const _titleLimit = 80;
  static const _roles = {'USER': LlmRole.user, 'ASSISTANT': LlmRole.assistant};

  final KangoosDatabase database;
  final PiecesArchiveReader reader;
  final PiecesImportOptions options;
  final PiecesImportProgress? onProgress;

  final _archived = <String, int>{};
  final _invalid = <PiecesInvalidDocument>[];
  var _alreadyImported = 0;
  var _activities = 0;
  var _episodes = 0;
  var _conversationCount = 0;
  var _messageCount = 0;
  var _credentialsSkipped = 0;
  late Map<String, int> _totals;

  Future<PiecesImportReport> run() async {
    _totals = {
      for (final collection in reader.collections())
        if (collection.documentCount > 0)
          collection.name: collection.documentCount,
    };
    for (final name in _totals.keys) {
      if (_projectedCollections.contains(name)) continue;
      if (_isWithheld(name)) {
        _credentialsSkipped += _totals[name]!;
        continue;
      }
      await _archiveOnly(name);
    }
    if (_totals.containsKey(_events)) await _importEvents();
    if (_totals.containsKey(_summaries)) {
      await _importSummaries();
      if (!options.dryRun) await _linkEpisodeSources();
    }
    if (_totals.containsKey(_conversations)) await _importConversations();
    if (_totals.containsKey(_messages)) await _importMessages();
    return PiecesImportReport(
      dryRun: options.dryRun,
      archivedByCollection: Map.unmodifiable(_archived),
      alreadyImported: _alreadyImported,
      activities: _activities,
      episodes: _episodes,
      conversations: _conversationCount,
      messages: _messageCount,
      credentialDocumentsSkipped: _credentialsSkipped,
      invalidDocuments: List.unmodifiable(_invalid),
    );
  }

  bool _isWithheld(String collection) =>
      !options.includeCredentials &&
      _credentialCollections.contains(collection);

  Future<void> _archiveOnly(String collection) => _inBatches(
    collection,
    (documents) async => [for (final document in documents) _row(document)],
  );

  Future<void> _importEvents() => _inBatches(_events, (documents) async {
    final rows = <ImportedDocumentsCompanion>[];
    for (final document in documents) {
      final activity = _activityFrom(document);
      if (activity == null) {
        rows.add(_row(document));
        continue;
      }
      _activities++;
      rows.add(
        _row(
          document,
          nativeTable: _activitiesTable,
          nativeId:
              options.dryRun
                  ? null
                  : await database.into(database.activities).insert(activity),
        ),
      );
    }
    return rows;
  });

  Future<void> _importSummaries() async {
    final lookups = _SummaryLookups(
      annotations: _index(
        _annotations,
        (body) => (type: _text(body['type']), text: _text(body['text'])),
      ),
      ranges: _index(
        _ranges,
        (body) => (from: _time(body, 'from'), to: _time(body, 'to')),
      ),
      tags: _index(_tags, (body) => _text(body['text'])),
      signals: _index(
        _signals,
        (body) => (
          category: _text(body['category']),
          name: _text(body['name']),
        ),
      ),
      sources: _index(
        _sources,
        (body) =>
            _text(_at(body, const ['raw', 'application'])) ??
            _text(body['readable']),
      ),
      activityIds: await _nativeIds(_events),
    );
    await _inBatches(_summaries, (documents) async {
      final rows = <ImportedDocumentsCompanion>[];
      for (final document in documents) {
        final episode = _episodeFrom(document, lookups);
        if (episode == null) {
          rows.add(_row(document));
          continue;
        }
        _episodes++;
        rows.add(
          _row(
            document,
            nativeTable: _episodesTable,
            nativeId:
                options.dryRun
                    ? null
                    : await database
                        .into(database.memoryEpisodes)
                        .insert(episode),
          ),
        );
      }
      return rows;
    });
  }

  Future<void> _linkEpisodeSources() async {
    final episodeIds = await _nativeIds(_summaries);
    if (episodeIds.isEmpty) return;
    await database.transaction(() async {
      for (final summary in reader.documents(_summaries, onInvalid: (_) {})) {
        final episodeId = episodeIds[summary.id];
        if (episodeId == null) continue;
        for (final relation in _episodeSourceRelations) {
          await _link(episodeId, relation, _related(summary.body, relation));
        }
      }
    });
  }

  Future<void> _link(
    int episodeId,
    String collection,
    List<String> externalIds,
  ) async {
    for (var start = 0; start < externalIds.length; start += _linkChunkSize) {
      final chunk = externalIds.sublist(
        start,
        min(start + _linkChunkSize, externalIds.length),
      );
      await database.customInsert(
        'INSERT OR IGNORE INTO imported_document_links '
        '(native_table, native_id, document_id) '
        'SELECT ?, ?, id FROM imported_documents '
        'WHERE source = ? AND collection = ? '
        'AND external_id IN (${List.filled(chunk.length, '?').join(', ')})',
        variables: [
          Variable.withString(_episodesTable),
          Variable.withInt(episodeId),
          Variable.withString(piecesImportSource),
          Variable.withString(collection),
          for (final id in chunk) Variable.withString(id),
        ],
        updates: {database.importedDocumentLinks},
      );
    }
  }

  Future<void> _importConversations() =>
      _inBatches(_conversations, (documents) async {
        final rows = <ImportedDocumentsCompanion>[];
        for (final document in documents) {
          final createdAt = _time(document.body, 'created');
          if (createdAt == null) {
            rows.add(_row(document));
            continue;
          }
          _conversationCount++;
          rows.add(
            _row(
              document,
              nativeTable: _conversationsTable,
              nativeId:
                  options.dryRun
                      ? null
                      : await database
                          .into(database.conversations)
                          .insert(
                            ConversationsCompanion.insert(
                              createdAt: Value(createdAt),
                              updatedAt: Value(
                                _time(document.body, 'updated') ?? createdAt,
                              ),
                            ),
                          ),
            ),
          );
        }
        return rows;
      });

  Future<void> _importMessages() async {
    final conversationIds =
        options.dryRun
            ? {
              for (final conversation in reader.documents(
                _conversations,
                onInvalid: (_) {},
              ))
                conversation.id: 0,
            }
            : await _nativeIds(_conversations);
    final ordered =
        reader.documents(_messages, onInvalid: _invalid.add).toList()..sort(
          (left, right) => (_time(left.body, 'created') ?? _epoch).compareTo(
            _time(right.body, 'created') ?? _epoch,
          ),
        );
    await _inBatches(_messages, source: ordered, (documents) async {
      final rows = <ImportedDocumentsCompanion>[];
      for (final document in documents) {
        final message = _messageFrom(document, conversationIds);
        if (message == null) {
          rows.add(_row(document));
          continue;
        }
        _messageCount++;
        rows.add(
          _row(
            document,
            nativeTable: _messagesTable,
            nativeId:
                options.dryRun
                    ? null
                    : await database
                        .into(database.conversationMessages)
                        .insert(message),
          ),
        );
      }
      return rows;
    });
  }

  static final _epoch = DateTime.fromMillisecondsSinceEpoch(0);

  Future<void> _inBatches(
    String collection,
    Future<List<ImportedDocumentsCompanion>> Function(
      List<PiecesDocument> documents,
    )
    handle, {
    Iterable<PiecesDocument>? source,
  }) async {
    final total = _totals[collection] ?? 0;
    final existing = await _existingIds(collection);
    var processed = 0;
    var pending = <PiecesDocument>[];

    Future<void> flush() async {
      if (pending.isEmpty) return;
      final batch = pending;
      pending = [];
      final stored =
          options.dryRun
              ? (await handle(batch)).length
              : await database.transaction(() async {
                final rows = await handle(batch);
                await database.batch(
                  (writer) => writer.insertAll(
                    database.importedDocuments,
                    rows,
                    mode: InsertMode.insertOrIgnore,
                  ),
                );
                return rows.length;
              });
      _archived.update(
        collection,
        (count) => count + stored,
        ifAbsent: () => stored,
      );
      onProgress?.call(collection, processed, total);
    }

    final documents =
        source ?? reader.documents(collection, onInvalid: _invalid.add);
    for (final document in documents) {
      processed++;
      if (existing.contains(document.id)) {
        _alreadyImported++;
        continue;
      }
      pending.add(document);
      if (pending.length >= _batchSize) await flush();
    }
    await flush();
  }

  Future<Set<String>> _existingIds(String collection) async {
    final table = database.importedDocuments;
    final query =
        database.selectOnly(table)
          ..addColumns([table.externalId])
          ..where(
            table.source.equals(piecesImportSource) &
                table.collection.equals(collection),
          );
    return (await query.map((row) => row.read(table.externalId)!).get())
        .toSet();
  }

  Future<Map<String, int>> _nativeIds(String collection) async {
    final table = database.importedDocuments;
    final query =
        database.selectOnly(table)
          ..addColumns([table.externalId, table.nativeId])
          ..where(
            table.source.equals(piecesImportSource) &
                table.collection.equals(collection) &
                table.nativeId.isNotNull(),
          );
    return {
      for (final row in await query.get())
        row.read(table.externalId)!: row.read(table.nativeId)!,
    };
  }

  Map<String, T> _index<T extends Object>(
    String collection,
    T? Function(Map<String, Object?> body) project,
  ) {
    if (!_totals.containsKey(collection)) return const {};
    final index = <String, T>{};
    for (final document in reader.documents(collection, onInvalid: (_) {})) {
      final value = project(document.body);
      if (value != null) index[document.id] = value;
    }
    return index;
  }

  ImportedDocumentsCompanion _row(
    PiecesDocument document, {
    String? nativeTable,
    int? nativeId,
  }) => ImportedDocumentsCompanion.insert(
    source: piecesImportSource,
    collection: document.collection,
    externalId: document.id,
    body: jsonEncode(_archivedBody(document), toEncodable: _encodable),
    nativeTable: Value(nativeId == null ? null : nativeTable),
    nativeId: Value(nativeId),
  );

  Map<String, Object?> _archivedBody(PiecesDocument document) {
    if (options.includeCredentials) return document.body;
    final holder = _at(document.body, [_credentialPath.first]);
    if (holder is! Map<String, Object?> ||
        !holder.containsKey(_credentialPath.last)) {
      return document.body;
    }
    return {
      ...document.body,
      _credentialPath.first: {
        for (final entry in holder.entries)
          if (entry.key != _credentialPath.last) entry.key: entry.value,
      },
    };
  }

  static Object? _encodable(Object? value) =>
      value is double ? null : throw JsonUnsupportedObjectError(value);

  ActivitiesCompanion? _activityFrom(PiecesDocument document) {
    final body = document.body;
    final capturedAt = _time(body, 'created');
    if (capturedAt == null) return null;
    final context = _map(body['context']);
    final ocr = _map(context['native_ocr']);
    final clipboard = _map(context['native_clipboard']);
    final browser = _map(context['native_browser']);
    final audio = _map(context['native_audio']);
    final title = _text(body['title']);
    return ActivitiesCompanion.insert(
      sourceId: Value('$piecesActivitySourcePrefix${document.id}'),
      origin: const Value(ActivityOrigin.imported),
      appName:
          _first([
            ocr['appTitle'],
            clipboard['appTitle'],
            browser['appTitle'],
          ]) ??
          _fallbackApplication,
      windowTitle:
          _first([
            body['windowTitle'],
            ocr['windowTitle'],
            clipboard['windowTitle'],
            browser['windowTitle'],
            title,
          ]) ??
          '',
      capturedText: Value(_joined([title, _text(body['description'])])),
      capturedUrl: Value(
        _first([body['browserUrl'], ocr['browserUrl'], browser['browserUrl']]),
      ),
      capturedClipboard: Value(
        _text(_at(clipboard, const ['content', 'text'])),
      ),
      capturedScreenText: Value(_text(ocr['ocrText'])),
      capturedAudioText: Value(_text(_at(audio, const ['content', 'text']))),
      capturedAt: Value(capturedAt),
    );
  }

  MemoryEpisodesCompanion? _episodeFrom(
    PiecesDocument document,
    _SummaryLookups lookups,
  ) {
    final body = document.body;
    final createdAt = _time(body, 'created');
    if (createdAt == null) return null;
    final summary = _summaryText(body, lookups);
    final ranges = [
      for (final id in _related(body, 'ranges'))
        if (lookups.ranges[id] case final range?) range,
    ];
    final starts = [
      for (final range in ranges)
        if (range.from case final from?) from,
    ]..sort();
    final ends = [
      for (final range in ranges)
        if (range.to case final to?) to,
    ]..sort();
    final startedAt = starts.isEmpty ? createdAt : starts.first;
    final endedAt = ends.isEmpty ? createdAt : ends.last;
    final signals = [
      for (final id in _related(body, 'signals'))
        if (lookups.signals[id] case final signal?) signal,
    ];
    return MemoryEpisodesCompanion.insert(
      sourceKey: '$piecesEpisodeSourcePrefix${document.id}',
      startedAt: startedAt,
      endedAt: endedAt.isBefore(startedAt) ? startedAt : endedAt,
      title: _text(body['name']) ?? _titleFrom(summary),
      summary: summary,
      applications: Value(_resolved(body, 'sources', lookups.sources)),
      topics: Value(_resolved(body, 'tags', lookups.tags)),
      decisions: Value(_signalNames(signals, _decisionSignal)),
      actionItems: Value(_signalNames(signals, _taskSignal)),
      sourceActivityIds: Value([
        for (final id in _related(body, 'events'))
          if (lookups.activityIds[id] case final activityId?) activityId,
      ]),
      formationStatus: const Value(MemoryFormationStatus.enriched),
      formationModelId: const Value(_formationModelId),
      createdAt: Value(createdAt),
    );
  }

  String _summaryText(Map<String, Object?> body, _SummaryLookups lookups) {
    final annotations = [
      for (final id in _related(body, 'annotations'))
        if (lookups.annotations[id] case final annotation?)
          if (annotation.text != null) annotation,
    ];
    for (final type in const [_summaryAnnotation, _descriptionAnnotation]) {
      final texts = [
        for (final annotation in annotations)
          if (annotation.type == type) annotation.text!,
      ];
      if (texts.isNotEmpty) return texts.join('\n\n');
    }
    return annotations.map((annotation) => annotation.text!).join('\n\n');
  }

  String _titleFrom(String summary) {
    final firstLine = summary.split('\n').first.trim();
    if (firstLine.isEmpty) return _fallbackTitle;
    return firstLine.length <= _titleLimit
        ? firstLine
        : firstLine.substring(0, _titleLimit);
  }

  List<String> _resolved(
    Map<String, Object?> body,
    String relation,
    Map<String, String> names,
  ) =>
      {
        for (final id in _related(body, relation))
          if (names[id] case final name?) name,
      }.toList();

  List<String> _signalNames(
    List<({String? category, String? name})> signals,
    String category,
  ) => [
    for (final signal in signals)
      if (signal.category == category)
        if (signal.name case final name?) name,
  ];

  ConversationMessagesCompanion? _messageFrom(
    PiecesDocument document,
    Map<String, int> conversationIds,
  ) {
    final body = document.body;
    final role = _roles[body['role']];
    final content = _text(_at(body, const ['fragment', 'string', 'raw']));
    final conversationId =
        conversationIds[_at(body, const ['conversation', 'id'])];
    final createdAt = _time(body, 'created');
    if (role == null ||
        content == null ||
        conversationId == null ||
        createdAt == null) {
      return null;
    }
    return ConversationMessagesCompanion.insert(
      conversationId: conversationId,
      role: role,
      content: content,
      createdAt: Value(createdAt),
    );
  }

  static Map<String, Object?> _map(Object? value) =>
      value is Map<String, Object?> ? value : const {};

  static Object? _at(Map<String, Object?> body, List<String> path) {
    Object? current = body;
    for (final key in path) {
      if (current is! Map<String, Object?>) return null;
      current = current[key];
    }
    return current;
  }

  static String? _text(Object? value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty || trimmed == _unknown ? null : trimmed;
  }

  static String? _first(List<Object?> candidates) {
    for (final candidate in candidates) {
      final text = _text(candidate);
      if (text != null) return text;
    }
    return null;
  }

  static String? _joined(List<String?> parts) {
    final present = parts.whereType<String>().toList();
    return present.isEmpty ? null : present.join('\n');
  }

  static DateTime? _time(Map<String, Object?> body, String field) {
    final value = _at(body, [field, 'value']);
    return value is String ? DateTime.tryParse(value)?.toLocal() : null;
  }

  static List<String> _related(Map<String, Object?> body, String relation) {
    final indices = _at(body, [relation, 'indices']);
    return indices is Map<String, Object?> ? indices.keys.toList() : const [];
  }
}

class _SummaryLookups {
  const _SummaryLookups({
    required this.annotations,
    required this.ranges,
    required this.tags,
    required this.signals,
    required this.sources,
    required this.activityIds,
  });

  final Map<String, ({String? type, String? text})> annotations;
  final Map<String, ({DateTime? from, DateTime? to})> ranges;
  final Map<String, String> tags;
  final Map<String, ({String? category, String? name})> signals;
  final Map<String, String> sources;
  final Map<String, int> activityIds;
}
