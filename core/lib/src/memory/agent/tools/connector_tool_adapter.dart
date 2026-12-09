import 'dart:convert';

import '../../../connectors/agent_connector.dart';
import '../../../llm/llm_provider.dart';
import '../memory_agent_models.dart';
import '../memory_evidence.dart';
import 'memory_agent_tool.dart';

const _connectorEvidenceTerms = 8;

class ConnectorToolAdapter {
  const ConnectorToolAdapter(this.registry);

  final AgentConnectorRegistry registry;

  bool handles(String toolName) => registry.contains(toolName);

  Future<MemoryToolOutcome> execute(
    LlmToolCall call,
    ConnectorRunContext context,
    MemoryToolRun run,
  ) async {
    final result = await registry.execute(call.name, call.arguments, context);
    final now = DateTime.now().toUtc();
    final found = [
      for (final source in result.evidence)
        MemoryEvidence(
          id: source.id,
          kind: evidenceKindForConnector(source.kind),
          title: source.title,
          content: clippedEvidenceContent(source.content),
          startedAt: source.startedAt ?? now,
          endedAt: source.endedAt ?? source.startedAt ?? now,
          score: 1,
          terms:
              memoryTokens(
                '${source.title} ${source.content}',
              ).take(_connectorEvidenceTerms).toList(),
          sourceUri: source.uri,
          untrusted: true,
        ),
    ];
    run
      ..collect(found)
      ..recordStep(
        call,
        call.arguments['query'] as String? ??
            call.arguments['path'] as String? ??
            call.name,
        found.length,
      );
    return MemoryToolOutcome(
      content: jsonEncode({
        'result': result.data,
        'evidence': found.map((item) => item.toJson()).toList(),
        'untrusted': true,
      }),
    );
  }
}
