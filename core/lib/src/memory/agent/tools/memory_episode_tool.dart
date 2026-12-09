import 'dart:convert';

import '../../../llm/llm_provider.dart';
import '../../memory_query_engine.dart';
import '../memory_evidence.dart';
import 'memory_agent_tool.dart';

const _getMemoryEpisode = LlmToolDefinition(
  name: 'get_memory_episode',
  description: 'Lê um episódio completo pelo ID numérico.',
  inputSchema: {
    'type': 'object',
    'properties': {
      'id': {'type': 'integer'},
    },
    'required': ['id'],
  },
);

const _visibilityCheckLimit = 50;

class MemoryEpisodeTool implements MemoryAgentTool {
  const MemoryEpisodeTool();

  @override
  LlmToolDefinition get definition => _getMemoryEpisode;

  @override
  Future<MemoryToolOutcome> execute(LlmToolCall call, MemoryToolRun run) async {
    final id = call.arguments.integer('id');
    final filters = run.filters;
    if (filters.sources.isNotEmpty &&
        !filters.sources.contains(MemoryEvidenceSource.episode)) {
      return run.noEvidence(call, '$id');
    }
    final episode = await run.memory.getEpisode(id);
    if (episode == null) throw StateError('episode #$id not found');
    final visible = await run.memory.searchMemory(
      episode.title,
      reference: run.referenceTime,
      limit: _visibilityCheckLimit,
      mode: MemorySearchMode.lexical,
      filters: filters.copyWith(sources: const {MemoryEvidenceSource.episode}),
    );
    if (!visible.evidence.any((item) => item.sourceId == id)) {
      return run.noEvidence(call, '$id');
    }
    final item = evidenceFromEpisode(episode);
    run
      ..collect([item])
      ..recordStep(call, '$id', 1);
    return MemoryToolOutcome(content: jsonEncode(item.toJson()));
  }
}
