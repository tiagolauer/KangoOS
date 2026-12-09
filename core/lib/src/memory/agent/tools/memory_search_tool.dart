import 'dart:convert';

import '../../../llm/llm_provider.dart';
import '../../memory_query_engine.dart';
import '../memory_agent_models.dart';
import '../memory_evidence.dart';
import 'memory_agent_tool.dart';

const _searchMemory = LlmToolDefinition(
  name: 'search_memory',
  description:
      'Busca híbrida, lexical ou semântica em todas as memórias locais.',
  inputSchema: {
    'type': 'object',
    'properties': {
      'query': {'type': 'string'},
      'mode': {
        'type': 'string',
        'enum': ['hybrid', 'lexical', 'semantic'],
      },
      'limit': {'type': 'integer', 'minimum': 1, 'maximum': 20},
    },
    'required': ['query'],
  },
);

const _searchMemoryByTime = LlmToolDefinition(
  name: 'search_memory_by_time',
  description:
      'Busca memórias por período ou relação temporal em linguagem natural.',
  inputSchema: {
    'type': 'object',
    'properties': {
      'query': {'type': 'string'},
      'limit': {'type': 'integer', 'minimum': 1, 'maximum': 20},
    },
    'required': ['query'],
  },
);

const _searchConversations = LlmToolDefinition(
  name: 'search_conversations',
  description: 'Busca mensagens de conversas anteriores.',
  inputSchema: {
    'type': 'object',
    'properties': {
      'query': {'type': 'string'},
      'limit': {'type': 'integer', 'minimum': 1, 'maximum': 20},
    },
    'required': ['query'],
  },
);

const _searchSnippets = LlmToolDefinition(
  name: 'search_snippets',
  description: 'Busca snippets salvos.',
  inputSchema: {
    'type': 'object',
    'properties': {
      'query': {'type': 'string'},
      'limit': {'type': 'integer', 'minimum': 1, 'maximum': 20},
    },
    'required': ['query'],
  },
);

const _maxFallbackTerms = 6;

class MemorySearchTool implements MemoryAgentTool {
  const MemorySearchTool.general()
    : definition = _searchMemory,
      _fixedMode = null,
      _sources = null;

  const MemorySearchTool.byTime()
    : definition = _searchMemoryByTime,
      _fixedMode = MemorySearchMode.temporal,
      _sources = null;

  const MemorySearchTool.conversations()
    : definition = _searchConversations,
      _fixedMode = MemorySearchMode.hybrid,
      _sources = const {MemoryEvidenceSource.conversation};

  const MemorySearchTool.snippets()
    : definition = _searchSnippets,
      _fixedMode = MemorySearchMode.hybrid,
      _sources = const {MemoryEvidenceSource.snippet};

  @override
  final LlmToolDefinition definition;
  final MemorySearchMode? _fixedMode;
  final Set<MemoryEvidenceSource>? _sources;

  @override
  Future<MemoryToolOutcome> execute(LlmToolCall call, MemoryToolRun run) {
    final query = call.arguments.requiredQuery;
    final mode = _fixedMode ?? call.arguments.searchMode;
    final sources = _sources;
    if (sources == null) return _search(call, query, mode, run.filters, run);
    final selected =
        run.filters.sources.isEmpty
            ? sources
            : run.filters.sources.intersection(sources);
    if (selected.isEmpty) return Future.value(run.noEvidence(call, query));
    return _search(
      call,
      query,
      mode,
      run.filters.copyWith(sources: selected),
      run,
    );
  }

  Future<MemoryToolOutcome> _search(
    LlmToolCall call,
    String query,
    MemorySearchMode mode,
    MemorySearchFilters filters,
    MemoryToolRun run,
  ) async {
    final limit = call.arguments.resultLimit;
    final result = await run.memory.searchMemory(
      query,
      reference: run.referenceTime,
      limit: limit,
      mode: mode,
      filters: filters,
    );
    final foundById = <String, MemoryEvidence>{
      for (final item in result.evidence) item.id: evidenceFromSearch(item),
    };
    if (foundById.isEmpty && mode != MemorySearchMode.temporal) {
      final fallbackMode =
          mode == MemorySearchMode.semantic ? MemorySearchMode.lexical : mode;
      for (final term in memorySearchTerms(query).take(_maxFallbackTerms)) {
        final fallback = await run.memory.searchMemory(
          term,
          reference: run.referenceTime,
          limit: limit,
          mode: fallbackMode,
          filters: filters,
        );
        for (final item in fallback.evidence) {
          foundById[item.id] = evidenceFromSearch(item);
        }
        if (foundById.length >= limit) break;
      }
    }
    final found = foundById.values.take(limit).toList();
    run
      ..collect(found)
      ..recordStep(call, query, found.length);
    if (result.semanticError != null) {
      run.issues.add('semantic search: ${result.semanticError}');
    }
    return MemoryToolOutcome(
      content: jsonEncode({
        'evidence': found.map((item) => item.toJson()).toList(),
        if (result.semanticError != null) 'warning': '${result.semanticError}',
      }),
    );
  }
}
