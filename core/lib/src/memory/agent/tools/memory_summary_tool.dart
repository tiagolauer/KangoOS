import 'dart:convert';

import '../../../llm/llm_provider.dart';
import '../../memory_query_engine.dart';
import '../memory_evidence.dart';
import 'memory_agent_tool.dart';

const _listMemorySummaries = LlmToolDefinition(
  name: 'list_memory_summaries',
  description:
      'Lista resumos hierárquicos recentes ou dentro de um intervalo ISO-8601.',
  inputSchema: {
    'type': 'object',
    'properties': {
      'start': {'type': 'string'},
      'end': {'type': 'string'},
      'limit': {'type': 'integer', 'minimum': 1, 'maximum': 20},
    },
  },
);

const _summarySources = {
  MemoryEvidenceSource.summary,
  MemoryEvidenceSource.durableMemory,
};
const _openEndMargin = Duration(minutes: 1);

class MemorySummaryTool implements MemoryAgentTool {
  const MemorySummaryTool();

  @override
  LlmToolDefinition get definition => _listMemorySummaries;

  @override
  Future<MemoryToolOutcome> execute(LlmToolCall call, MemoryToolRun run) async {
    final start = call.arguments.date('start');
    final end = call.arguments.date('end');
    if ((start == null) != (end == null)) {
      throw const FormatException('start and end must be provided together');
    }
    if (start != null && !start.isBefore(end!)) {
      throw const FormatException('end must be after start');
    }
    final limit = call.arguments.resultLimit;
    final filters = run.filters;
    final sources =
        filters.sources.isEmpty
            ? _summarySources
            : filters.sources.intersection(_summarySources);
    if (sources.isEmpty) {
      return run.noEvidence(call, start == null ? 'recent' : '$start/$end');
    }
    final effectiveStart = _later(
      filters.start,
      start ?? DateTime.fromMillisecondsSinceEpoch(0),
    );
    final effectiveEnd = _earlier(
      filters.end,
      end ?? (run.referenceTime ?? DateTime.now()).add(_openEndMargin),
    );
    if (!effectiveStart.isBefore(effectiveEnd)) {
      return run.noEvidence(call, '$effectiveStart/$effectiveEnd');
    }
    final result = await run.memory.searchMemory(
      '',
      reference: run.referenceTime,
      limit: limit,
      mode: MemorySearchMode.temporal,
      filters: filters.copyWith(
        sources: sources,
        start: effectiveStart,
        end: effectiveEnd,
      ),
    );
    final found = result.evidence.map(evidenceFromSearch).toList();
    run
      ..collect(found)
      ..recordStep(
        call,
        start == null ? 'recent' : '${start.toIso8601String()}/${end!}',
        found.length,
      );
    return MemoryToolOutcome(
      content: jsonEncode({
        'evidence': found.map((item) => item.toJson()).toList(),
      }),
    );
  }

  static DateTime _later(DateTime? left, DateTime right) =>
      left != null && left.isAfter(right) ? left : right;

  static DateTime _earlier(DateTime? left, DateTime right) =>
      left != null && left.isBefore(right) ? left : right;
}
