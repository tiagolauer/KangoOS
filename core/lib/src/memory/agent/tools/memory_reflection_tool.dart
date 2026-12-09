import 'dart:convert';
import 'dart:math' as math;

import '../../../llm/llm_provider.dart';
import '../memory_agent_models.dart';
import '../memory_reflector.dart';
import 'memory_agent_tool.dart';

const _reflectMemory = LlmToolDefinition(
  name: 'reflect_memory',
  description:
      'Registra relevância, contradições e lacunas antes da síntese final.',
  inputSchema: {
    'type': 'object',
    'properties': {
      'relevantEvidenceIds': {
        'type': 'array',
        'items': {'type': 'string'},
      },
      'contradictions': {
        'type': 'array',
        'items': {
          'type': 'object',
          'properties': {
            'description': {'type': 'string'},
            'evidenceIds': {
              'type': 'array',
              'items': {'type': 'string'},
            },
          },
          'required': ['description', 'evidenceIds'],
        },
      },
      'gaps': {
        'type': 'array',
        'items': {'type': 'string'},
      },
      'sufficient': {'type': 'boolean'},
    },
    'required': ['relevantEvidenceIds', 'contradictions', 'gaps', 'sufficient'],
  },
);

const reflectMemoryToolName = 'reflect_memory';
const _standardCoverageTarget = 4;
const _deepCoverageTarget = 8;

Map<String, Object?> reflectionToolArguments(MemoryReflection reflection) => {
  'relevantEvidenceIds': reflection.relevantEvidenceIds,
  'contradictions':
      reflection.contradictions.map((item) => item.toJson()).toList(),
  'gaps': reflection.missingEvidence,
  'sufficient': reflection.sufficient,
};

class MemoryReflectionTool implements MemoryAgentTool {
  const MemoryReflectionTool([this.reflector = const MemoryReflector()]);

  final MemoryReflector reflector;

  @override
  LlmToolDefinition get definition => _reflectMemory;

  @override
  Future<MemoryToolOutcome> execute(LlmToolCall call, MemoryToolRun run) =>
      Future.value(_reflect(call, run));

  MemoryToolOutcome _reflect(LlmToolCall call, MemoryToolRun run) {
    final evidence = run.evidence;
    final deterministic = reflector.reflect(
      evidence.values.toList(),
      run.depth,
      query: run.query,
    );
    final suppliedRelevant =
        call.arguments
            .strings('relevantEvidenceIds')
            .where(evidence.containsKey)
            .toSet()
            .toList();
    final relevant =
        suppliedRelevant.isEmpty
            ? deterministic.relevantEvidenceIds
            : suppliedRelevant;
    final suppliedContradictions = <MemoryContradiction>[];
    for (final raw in call.arguments['contradictions'] as List? ?? const []) {
      if (raw is! Map) continue;
      final item = raw.cast<String, Object?>();
      final ids =
          item
              .strings('evidenceIds')
              .where(evidence.containsKey)
              .toSet()
              .toList();
      final description = item['description'] as String? ?? '';
      if (description.trim().isEmpty || ids.isEmpty) continue;
      suppliedContradictions.add(
        MemoryContradiction(description: description.trim(), evidenceIds: ids),
      );
    }
    final contradictions =
        suppliedContradictions.isEmpty
            ? deterministic.contradictions
            : suppliedContradictions;
    final gaps = call.arguments.strings('gaps');
    final target =
        run.depth == MemoryInvestigationDepth.deep
            ? _deepCoverageTarget
            : _standardCoverageTarget;
    final coverage = math.min(1, relevant.length / target).toDouble();
    final sufficient =
        (call.arguments['sufficient'] == true && relevant.isNotEmpty) ||
        deterministic.sufficient;
    final calculatedConfidence =
        math
            .max(
              0,
              math.min(
                1,
                coverage * 0.7 +
                    (sufficient ? 0.3 : 0) -
                    math.min(
                      maxMemoryContradictionConfidencePenalty,
                      contradictions.length * 0.1,
                    ),
              ),
            )
            .toDouble();
    final confidence =
        sufficient
            ? math.max(calculatedConfidence, deterministic.confidence)
            : calculatedConfidence;
    final reflection = MemoryReflection(
      evidenceCoverage: coverage,
      confidence: confidence,
      missingEvidence: gaps,
      sufficient: sufficient,
      relevantEvidenceIds: relevant,
      contradictions: contradictions,
    );
    run.recordStep(call, run.query, relevant.length);
    return MemoryToolOutcome(
      content: jsonEncode({
        'accepted': true,
        'reflection': reflection.toJson(),
      }),
      reflection: reflection,
    );
  }
}
