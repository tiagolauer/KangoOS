import '../../../llm/llm_provider.dart';
import '../../memory_query_engine.dart';
import '../../memory_service.dart';
import '../memory_agent_models.dart';

abstract interface class MemoryAgentTool {
  LlmToolDefinition get definition;

  Future<MemoryToolOutcome> execute(LlmToolCall call, MemoryToolRun run);
}

class MemoryToolOutcome {
  const MemoryToolOutcome({required this.content, this.reflection});

  static const noEvidence = MemoryToolOutcome(content: '{"evidence":[]}');

  final String content;
  final MemoryReflection? reflection;
}

class MemoryToolRun {
  MemoryToolRun({
    required this.memory,
    required this.query,
    required this.depth,
    required this.filters,
    required this.evidence,
    required this.steps,
    required this.issues,
    this.referenceTime,
  });

  final MemoryService memory;
  final DateTime? referenceTime;
  final String query;
  final MemoryInvestigationDepth depth;
  final MemorySearchFilters filters;
  final Map<String, MemoryEvidence> evidence;
  final List<MemorySearchStep> steps;
  final List<String> issues;

  void collect(Iterable<MemoryEvidence> found) {
    for (final item in found) {
      evidence[item.id] = item;
    }
  }

  void recordStep(LlmToolCall call, String query, int resultCount) => steps.add(
    MemorySearchStep(
      tool: call.name,
      query: query,
      resultCount: resultCount,
      arguments: call.arguments,
    ),
  );

  MemoryToolOutcome noEvidence(LlmToolCall call, String query) {
    recordStep(call, query, 0);
    return MemoryToolOutcome.noEvidence;
  }
}

const _defaultToolResultLimit = 10;

extension MemoryToolArguments on Map<String, Object?> {
  String get requiredQuery {
    final query = (this['query'] as String? ?? '').trim();
    if (query.isEmpty) throw const FormatException('query is required');
    return query;
  }

  int get resultLimit {
    final raw = this['limit'];
    final limit = raw is num ? raw.toInt() : _defaultToolResultLimit;
    if (limit < 1 || limit > maxMemoryAgentToolResults) {
      throw const FormatException('limit must be between 1 and 20');
    }
    return limit;
  }

  int integer(String key) {
    final value = this[key];
    if (value is! num) throw FormatException('$key must be an integer');
    return value.toInt();
  }

  DateTime? date(String key) {
    final value = this[key];
    if (value == null) return null;
    if (value is! String) throw const FormatException('date must be a string');
    final date = DateTime.tryParse(value);
    if (date == null) throw FormatException('invalid ISO-8601 date: $value');
    return date;
  }

  MemorySearchMode get searchMode => switch (this['mode']) {
    null || 'hybrid' => MemorySearchMode.hybrid,
    'lexical' => MemorySearchMode.lexical,
    'semantic' => MemorySearchMode.semantic,
    final value => throw FormatException('unsupported search mode: $value'),
  };

  List<String> strings(String key) {
    final value = this[key];
    return value is List
        ? value
            .whereType<String>()
            .map((item) => item.trim())
            .where((item) => item.isNotEmpty)
            .toList()
        : const [];
  }
}
