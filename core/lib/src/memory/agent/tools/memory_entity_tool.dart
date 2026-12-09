import 'dart:convert';

import '../../../llm/llm_provider.dart';
import '../../memory_query_engine.dart';
import '../memory_agent_models.dart';
import '../memory_evidence.dart';
import 'memory_agent_tool.dart';

const _searchEntities = LlmToolDefinition(
  name: 'search_entities',
  description: 'Busca pessoas, tecnologias, arquivos e outras entidades.',
  inputSchema: {
    'type': 'object',
    'properties': {
      'query': {'type': 'string'},
      'limit': {'type': 'integer', 'minimum': 1, 'maximum': 20},
    },
    'required': ['query'],
  },
);

const _searchProjects = LlmToolDefinition(
  name: 'search_projects',
  description: 'Busca projetos extraídos dos episódios.',
  inputSchema: {
    'type': 'object',
    'properties': {
      'query': {'type': 'string'},
      'limit': {'type': 'integer', 'minimum': 1, 'maximum': 20},
    },
    'required': ['query'],
  },
);

const _projectEntityPrefix = 'project:';

class MemoryEntityTool implements MemoryAgentTool {
  const MemoryEntityTool.entities()
    : definition = _searchEntities,
      _projectsOnly = false;

  const MemoryEntityTool.projects()
    : definition = _searchProjects,
      _projectsOnly = true;

  @override
  final LlmToolDefinition definition;
  final bool _projectsOnly;

  @override
  Future<MemoryToolOutcome> execute(LlmToolCall call, MemoryToolRun run) async {
    final query = call.arguments.requiredQuery;
    final filters = run.filters;
    if (filters.sources.isNotEmpty &&
        !filters.sources.contains(MemoryEvidenceSource.episode)) {
      return run.noEvidence(call, query);
    }
    final result = await run.memory.searchEpisodes(
      query,
      limit: call.arguments.resultLimit,
      filters: filters,
    );
    final entities = <String>{};
    final found = <MemoryEvidence>[];
    for (final match in result.matches) {
      found.add(evidenceFromEpisode(match.episode, score: match.score));
      for (final entity in match.episode.entities) {
        final normalized = entity.toLowerCase();
        if ((!_projectsOnly || normalized.startsWith(_projectEntityPrefix)) &&
            normalized.contains(query.toLowerCase())) {
          entities.add(entity);
        }
      }
    }
    run
      ..collect(found)
      ..recordStep(call, query, entities.length);
    return MemoryToolOutcome(
      content: jsonEncode({
        _projectsOnly ? 'projects' : 'entities': entities.toList(),
        'evidence': found.map((item) => item.toJson()).toList(),
      }),
    );
  }
}
