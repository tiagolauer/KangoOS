import 'dart:convert';

import 'package:kangoos_core/kangoos_core.dart';
import 'package:kangoos_core/kangoos_core_storage.dart';
import 'package:kangoos_core/src/memory/agent/memory_reflector.dart';
import 'package:kangoos_core/src/memory/agent/tools/memory_agent_tool.dart';
import 'package:kangoos_core/src/memory/agent/tools/memory_entity_tool.dart';
import 'package:kangoos_core/src/memory/agent/tools/memory_episode_tool.dart';
import 'package:kangoos_core/src/memory/agent/tools/memory_reflection_tool.dart';
import 'package:kangoos_core/src/memory/agent/tools/memory_search_tool.dart';
import 'package:kangoos_core/src/memory/agent/tools/memory_summary_tool.dart';
import 'package:test/test.dart';

final _now = DateTime.utc(2026, 12, 9, 12);

class _Fixture {
  _Fixture(this.database, this.episodes, this.memory);

  final KangoosDatabase database;
  final SqliteEpisodeRepository episodes;
  final MemoryService memory;

  MemoryToolRun run({
    String query = 'release',
    MemorySearchFilters filters = const MemorySearchFilters(),
    MemoryInvestigationDepth depth = MemoryInvestigationDepth.standard,
    Map<String, MemoryEvidence>? evidence,
  }) => MemoryToolRun(
    memory: memory,
    referenceTime: _now,
    query: query,
    depth: depth,
    filters: filters,
    evidence: evidence ?? {},
    steps: [],
    issues: [],
  );

  Future<int> episode(
    String key,
    String title, {
    List<String> entities = const [],
  }) => episodes.create(
    NewMemoryEpisode(
      sourceKey: key,
      startedAt: _now,
      endedAt: _now.add(const Duration(minutes: 30)),
      title: title,
      summary: title,
      applications: const ['Code'],
      urls: const [],
      topics: const [],
      entities: entities,
      sourceActivityIds: const [],
    ),
  );
}

_Fixture _fixture() {
  final database = KangoosDatabase.memory();
  addTearDown(database.close);
  final episodes = SqliteEpisodeRepository(database);
  final activities = SqliteActivityRepository(database);
  final summaries = SqliteSummaryRepository(database);
  return _Fixture(
    database,
    episodes,
    MemoryService(
      database: database,
      activities: activities,
      summaries: summaries,
      episodes: episodes,
      queryEngine: MemoryQueryEngine(
        episodes: episodes,
        activities: activities,
        summaries: summaries,
        conversations: SqliteConversationRepository(database),
        snippets: SqliteSnippetRepository(database),
      ),
    ),
  );
}

LlmToolCall _call(String name, Map<String, Object?> arguments) =>
    LlmToolCall(id: 'call-$name', name: name, arguments: arguments);

Map<String, Object?> _json(MemoryToolOutcome outcome) =>
    jsonDecode(outcome.content) as Map<String, Object?>;

MemoryEvidence _evidence(String id, String title, {double score = 1}) =>
    MemoryEvidence(
      id: id,
      kind: MemoryEvidenceKind.episode,
      title: title,
      content: title,
      startedAt: _now,
      endedAt: _now,
      score: score,
    );

void main() {
  group('MemoryToolArguments', () {
    test('rejects a blank query', () {
      expect(
        () => <String, Object?>{'query': '  '}.requiredQuery,
        throwsFormatException,
      );
    });

    test('rejects a limit outside the tool range', () {
      expect(
        () => <String, Object?>{'limit': 0}.resultLimit,
        throwsFormatException,
      );
      expect(
        () =>
            <String, Object?>{
              'limit': maxMemoryAgentToolResults + 1,
            }.resultLimit,
        throwsFormatException,
      );
      expect(<String, Object?>{}.resultLimit, 10);
    });

    test('rejects an unknown search mode', () {
      expect(
        () => <String, Object?>{'mode': 'fuzzy'}.searchMode,
        throwsFormatException,
      );
      expect(
        <String, Object?>{'mode': 'lexical'}.searchMode,
        MemorySearchMode.lexical,
      );
    });
  });

  group('MemorySearchTool', () {
    test('collects evidence and records the step', () async {
      final fixture = _fixture();
      await fixture.episode('release', 'Release do KangoOS');
      final run = fixture.run();

      final outcome = await const MemorySearchTool.general().execute(
        _call('search_memory', {'query': 'release', 'mode': 'lexical'}),
        run,
      );

      expect(_json(outcome)['evidence'], hasLength(1));
      expect(run.evidence, hasLength(1));
      expect(run.steps.single.resultCount, 1);
    });

    test(
      'falls back to single terms when the full query finds nothing',
      () async {
        final fixture = _fixture();
        await fixture.episode('release', 'Release do KangoOS');
        final run = fixture.run();

        await const MemorySearchTool.general().execute(
          _call('search_memory', {
            'query': 'release inexistente',
            'mode': 'lexical',
          }),
          run,
        );

        expect(run.evidence, hasLength(1));
      },
    );

    test(
      'source tools return no evidence when the filters exclude their source',
      () async {
        final fixture = _fixture();
        await fixture.episode('release', 'Release do KangoOS');
        final run = fixture.run(
          filters: const MemorySearchFilters(
            sources: {MemoryEvidenceSource.episode},
          ),
        );

        final outcome = await const MemorySearchTool.conversations().execute(
          _call('search_conversations', {'query': 'release'}),
          run,
        );

        expect(outcome.content, MemoryToolOutcome.noEvidence.content);
        expect(run.steps.single.resultCount, 0);
        expect(run.evidence, isEmpty);
      },
    );
  });

  group('MemoryEpisodeTool', () {
    test('fails for an unknown episode', () async {
      final fixture = _fixture();

      expect(
        () => const MemoryEpisodeTool().execute(
          _call('get_memory_episode', {'id': 99}),
          fixture.run(),
        ),
        throwsStateError,
      );
    });

    test('hides an episode excluded by the active filters', () async {
      final fixture = _fixture();
      final id = await fixture.episode('release', 'Release do KangoOS');
      final run = fixture.run(
        filters: const MemorySearchFilters(applications: {'Mail'}),
      );

      final outcome = await const MemoryEpisodeTool().execute(
        _call('get_memory_episode', {'id': id}),
        run,
      );

      expect(outcome.content, MemoryToolOutcome.noEvidence.content);
      expect(run.evidence, isEmpty);
    });

    test('returns a visible episode', () async {
      final fixture = _fixture();
      final id = await fixture.episode('release', 'Release do KangoOS');
      final run = fixture.run();

      await const MemoryEpisodeTool().execute(
        _call('get_memory_episode', {'id': id}),
        run,
      );

      expect(run.evidence, hasLength(1));
    });
  });

  group('MemorySummaryTool', () {
    test('requires start and end together', () {
      final fixture = _fixture();

      expect(
        () => const MemorySummaryTool().execute(
          _call('list_memory_summaries', {'start': '2026-12-01T00:00:00Z'}),
          fixture.run(),
        ),
        throwsFormatException,
      );
    });

    test('requires end after start', () {
      final fixture = _fixture();

      expect(
        () => const MemorySummaryTool().execute(
          _call('list_memory_summaries', {
            'start': '2026-12-02T00:00:00Z',
            'end': '2026-12-01T00:00:00Z',
          }),
          fixture.run(),
        ),
        throwsFormatException,
      );
    });

    test('returns no evidence when the filters exclude summaries', () async {
      final fixture = _fixture();
      final run = fixture.run(
        filters: const MemorySearchFilters(
          sources: {MemoryEvidenceSource.episode},
        ),
      );

      final outcome = await const MemorySummaryTool().execute(
        _call('list_memory_summaries', {}),
        run,
      );

      expect(outcome.content, MemoryToolOutcome.noEvidence.content);
      expect(run.steps.single.query, 'recent');
    });
  });

  group('MemoryEntityTool', () {
    test('projects only lists project entities', () async {
      final fixture = _fixture();
      await fixture.episode(
        'kango',
        'Trabalho no kangoos',
        entities: const ['project:kangoos', 'person:kangoos-bot'],
      );

      final projects = _json(
        await const MemoryEntityTool.projects().execute(
          _call('search_projects', {'query': 'kangoos'}),
          fixture.run(),
        ),
      );
      final entities = _json(
        await const MemoryEntityTool.entities().execute(
          _call('search_entities', {'query': 'kangoos'}),
          fixture.run(),
        ),
      );

      expect(projects['projects'], ['project:kangoos']);
      expect(entities['entities'], ['project:kangoos', 'person:kangoos-bot']);
    });
  });

  group('MemoryReflectionTool', () {
    test(
      'drops unknown ids and falls back to the deterministic reflection',
      () async {
        final fixture = _fixture();
        final run = fixture.run(
          evidence: {'episode:1': _evidence('episode:1', 'release concluida')},
        );

        final outcome = await const MemoryReflectionTool().execute(
          _call('reflect_memory', {
            'relevantEvidenceIds': ['episode:404'],
            'contradictions': [
              {
                'description': 'sem evidência',
                'evidenceIds': ['episode:404'],
              },
            ],
          }),
          run,
        );

        expect(outcome.reflection!.relevantEvidenceIds, ['episode:1']);
        expect(outcome.reflection!.contradictions, isEmpty);
        expect(run.steps.single.tool, reflectMemoryToolName);
      },
    );

    test('accepts the model verdict only with relevant evidence', () async {
      final fixture = _fixture();

      final empty = await const MemoryReflectionTool().execute(
        _call('reflect_memory', {'sufficient': true}),
        fixture.run(),
      );

      expect(empty.reflection!.sufficient, isFalse);
    });

    test('round-trips its own arguments', () async {
      final fixture = _fixture();
      final run = fixture.run(
        evidence: {'episode:1': _evidence('episode:1', 'release concluida')},
      );
      final first = await const MemoryReflectionTool().execute(
        _call('reflect_memory', {
          'relevantEvidenceIds': ['episode:1'],
          'sufficient': true,
        }),
        run,
      );

      final second = await const MemoryReflectionTool().execute(
        _call('reflect_memory', reflectionToolArguments(first.reflection!)),
        run,
      );

      expect(second.reflection!.toJson(), first.reflection!.toJson());
    });
  });

  group('MemoryReflector', () {
    test('is not sufficient without evidence', () {
      final reflection = const MemoryReflector().reflect(
        const [],
        MemoryInvestigationDepth.standard,
        query: 'release',
      );

      expect(reflection.sufficient, isFalse);
      expect(reflection.relevantEvidenceIds, isEmpty);
    });

    test('flags a negated statement about the same subject', () {
      final reflection = const MemoryReflector().reflect(
        [
          _evidence('episode:1', 'deploy do kangoos concluido'),
          _evidence('episode:2', 'deploy do kangoos nunca concluido'),
        ],
        MemoryInvestigationDepth.standard,
        query: 'deploy kangoos',
      );

      expect(reflection.contradictions, isNotEmpty);
    });
  });
}
