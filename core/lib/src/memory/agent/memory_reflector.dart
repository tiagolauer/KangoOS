import 'dart:math' as math;

import 'memory_agent_models.dart';
import 'memory_evidence.dart';

class MemoryReflector {
  const MemoryReflector();

  MemoryReflection reflect(
    List<MemoryEvidence> evidence,
    MemoryInvestigationDepth depth, {
    String query = '',
  }) {
    final queryTokens = memoryTokens(query).toSet();
    final maxScore = evidence.fold<double>(
      0,
      (value, item) => math.max(value, item.score),
    );
    final relevant =
        evidence.where((item) {
          final itemTokens = {
            ...memoryTokens(item.title),
            ...memoryTokens(item.content),
          };
          final overlaps =
              queryTokens.isNotEmpty &&
              itemTokens.intersection(queryTokens).isNotEmpty;
          return overlaps || maxScore == 0 || item.score >= maxScore * 0.5;
        }).toList();
    final target = depth == MemoryInvestigationDepth.deep ? 8 : 4;
    final coverage = math.min(1, relevant.length / target);
    final relevance = evidence.isEmpty ? 0 : relevant.length / evidence.length;
    final kinds = relevant.map((item) => item.kind).toSet();
    final diversity = math.min(1, kinds.length / 3);
    final contradictions = _contradictions(relevant);
    final confidence = math.max(
      0,
      math.min(
        1,
        coverage * 0.45 +
            relevance * 0.35 +
            diversity * 0.2 -
            math.min(
              maxMemoryContradictionConfidencePenalty,
              contradictions.length * 0.1,
            ),
      ),
    );
    final missing = <String>[
      for (final kind in MemoryEvidenceKind.values)
        if (!kinds.contains(kind)) kind.name,
      if (coverage < 1) 'corroborating evidence',
      if (contradictions.isNotEmpty) 'contradiction resolution',
    ];
    return MemoryReflection(
      evidenceCoverage: coverage.toDouble(),
      confidence: confidence.toDouble(),
      missingEvidence: missing,
      sufficient: relevant.isNotEmpty && confidence >= 0.5,
      relevantEvidenceIds: relevant.map((item) => item.id).toList(),
      contradictions: contradictions,
    );
  }

  List<MemoryContradiction> _contradictions(List<MemoryEvidence> evidence) {
    // ponytail: lexical fallback only; expand when real corpora expose missed contradictions.
    const negativeMarkers = {
      'nunca',
      'jamais',
      'sem',
      'not',
      'never',
      'without',
    };
    final contradictions = <MemoryContradiction>[];
    for (var left = 0; left < evidence.length; left++) {
      final leftTokens = memoryTokens(evidence[left].content).toSet();
      final leftNegative = _hasNegation(evidence[left].content);
      for (var right = left + 1; right < evidence.length; right++) {
        final rightTokens = memoryTokens(evidence[right].content).toSet();
        final rightNegative = _hasNegation(evidence[right].content);
        if (leftNegative == rightNegative) continue;
        final shared = leftTokens.intersection(rightTokens)
          ..removeAll(negativeMarkers);
        if (shared.length < 2) continue;
        contradictions.add(
          MemoryContradiction(
            description:
                'Possível contradição sobre ${shared.take(4).join(', ')}.',
            evidenceIds: [evidence[left].id, evidence[right].id],
          ),
        );
      }
    }
    return contradictions;
  }

  bool _hasNegation(String value) {
    final normalized = ' ${value.toLowerCase()} ';
    return const [
      ' não ',
      ' nunca ',
      ' jamais ',
      ' sem ',
      ' not ',
      ' never ',
      ' without ',
    ].any(normalized.contains);
  }
}
