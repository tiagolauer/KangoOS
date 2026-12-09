const maxMemoryEvidenceContentLength = 2000;
const maxMemoryAgentToolResults = 20;
const maxMemoryContradictionConfidencePenalty = 0.2;

enum MemoryInvestigationDepth { standard, deep }

enum MemoryEvidenceKind {
  episode,
  summary,
  durableMemory,
  snippet,
  conversation,
  file,
  browser,
  calendar,
  web,
  persona,
}

class MemoryEvidence {
  const MemoryEvidence({
    required this.id,
    required this.kind,
    required this.title,
    required this.content,
    required this.startedAt,
    required this.endedAt,
    this.score = 0,
    this.terms = const [],
    this.sourceUri,
    this.untrusted = false,
  });

  final String id;
  final MemoryEvidenceKind kind;
  final String title;
  final String content;
  final DateTime startedAt;
  final DateTime endedAt;
  final double score;
  final List<String> terms;
  final Uri? sourceUri;
  final bool untrusted;

  factory MemoryEvidence.fromJson(Map<String, Object?> json) => MemoryEvidence(
    id: json['id']! as String,
    kind: MemoryEvidenceKind.values.byName(json['kind']! as String),
    title: json['title']! as String,
    content: json['content']! as String,
    startedAt: DateTime.parse(json['startedAt']! as String),
    endedAt: DateTime.parse(json['endedAt']! as String),
    score: (json['score'] as num?)?.toDouble() ?? 0,
    terms:
        (json['terms'] as List<Object?>? ?? const [])
            .whereType<String>()
            .toList(),
    sourceUri:
        json['sourceUri'] == null
            ? null
            : Uri.parse(json['sourceUri']! as String),
    untrusted: json['untrusted'] as bool? ?? false,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'kind': kind.name,
    'title': title,
    'content': content,
    'startedAt': startedAt.toIso8601String(),
    'endedAt': endedAt.toIso8601String(),
    'score': score,
    'terms': terms,
    if (sourceUri != null) 'sourceUri': sourceUri.toString(),
    if (untrusted) 'untrusted': true,
  };
}

class MemorySearchStep {
  const MemorySearchStep({
    required this.tool,
    required this.query,
    required this.resultCount,
    this.arguments = const {},
    this.error,
  });

  final String tool;
  final String query;
  final int resultCount;
  final Map<String, Object?> arguments;
  final String? error;

  Map<String, Object?> toJson() => {
    'tool': tool,
    'query': query,
    'resultCount': resultCount,
    'arguments': arguments,
    if (error != null) 'error': error,
  };
}

class MemoryContradiction {
  const MemoryContradiction({
    required this.description,
    required this.evidenceIds,
  });

  final String description;
  final List<String> evidenceIds;

  Map<String, Object?> toJson() => {
    'description': description,
    'evidenceIds': evidenceIds,
  };
}

class MemoryReflection {
  const MemoryReflection({
    required this.evidenceCoverage,
    required this.confidence,
    required this.missingEvidence,
    required this.sufficient,
    this.relevantEvidenceIds = const [],
    this.contradictions = const [],
  });

  final double evidenceCoverage;
  final double confidence;
  final List<String> missingEvidence;
  final bool sufficient;
  final List<String> relevantEvidenceIds;
  final List<MemoryContradiction> contradictions;

  Map<String, Object?> toJson() => {
    'evidenceCoverage': evidenceCoverage,
    'confidence': confidence,
    'missingEvidence': missingEvidence,
    'sufficient': sufficient,
    'relevantEvidenceIds': relevantEvidenceIds,
    'contradictions': contradictions.map((item) => item.toJson()).toList(),
  };
}

enum MemoryAgentStopReason {
  completed,
  insufficientEvidence,
  cancelled,
  timedOut,
  maxSteps,
  repeatedToolCall,
  contextBudgetExceeded,
}

class MemoryAgentRun {
  const MemoryAgentRun({
    required this.answer,
    required this.investigation,
    required this.stopReason,
    required this.stepCount,
  });

  final String answer;
  final MemoryInvestigation investigation;
  final MemoryAgentStopReason stopReason;
  final int stepCount;

  Map<String, Object?> toJson() => {
    'answer': answer,
    'stopReason': stopReason.name,
    'stepCount': stepCount,
    'investigation': investigation.toJson(),
  };
}

class MemoryInvestigation {
  const MemoryInvestigation({
    required this.query,
    required this.depth,
    required this.evidence,
    required this.steps,
    required this.reflection,
    required this.crossReferences,
    required this.issues,
  });

  final String query;
  final MemoryInvestigationDepth depth;
  final List<MemoryEvidence> evidence;
  final List<MemorySearchStep> steps;
  final MemoryReflection reflection;
  final Map<String, List<String>> crossReferences;
  final List<String> issues;

  String toPrompt() {
    final buffer = StringBuffer(
      'Memory investigation evidence. Cite evidence ids when making factual '
      'claims. Confidence: ${reflection.confidence.toStringAsFixed(2)}.',
    );
    for (final item in evidence) {
      buffer
        ..writeln()
        ..writeln('--- ${item.id} (${item.kind.name}) ---')
        ..writeln('${item.startedAt.toLocal()} - ${item.endedAt.toLocal()}')
        ..writeln(item.title)
        ..writeln(item.content);
    }
    if (reflection.missingEvidence.isNotEmpty) {
      buffer
        ..writeln()
        ..writeln(
          'Missing evidence: ${reflection.missingEvidence.join(', ')}.',
        );
    }
    return buffer.toString();
  }

  Map<String, Object?> toJson() => {
    'query': query,
    'depth': depth.name,
    'evidence': evidence.map((item) => item.toJson()).toList(),
    'steps': steps.map((step) => step.toJson()).toList(),
    'reflection': reflection.toJson(),
    'crossReferences': crossReferences,
    'issues': issues,
  };
}

class DeepStudyReport {
  const DeepStudyReport({required this.investigation, required this.markdown});

  final MemoryInvestigation investigation;
  final String markdown;
}
