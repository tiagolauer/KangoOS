import '../memory_query_engine.dart';
import '../memory_service.dart';
import 'memory_agent_models.dart';
import 'memory_evidence.dart';
import 'memory_reflector.dart';

Map<String, List<String>> memoryCrossReferences(List<MemoryEvidence> evidence) {
  final references = <String, Set<String>>{};
  for (final item in evidence) {
    for (final term in item.terms.map((value) => value.toLowerCase())) {
      if (term.length < 4) continue;
      references.putIfAbsent(term, () => <String>{}).add(item.id);
    }
  }
  return {
    for (final entry in references.entries)
      if (entry.value.length > 1) entry.key: entry.value.toList()..sort(),
  };
}

class MemoryInvestigator {
  const MemoryInvestigator({
    required this.memory,
    this.referenceTime,
    this.reflector = const MemoryReflector(),
  });

  final MemoryService memory;
  final DateTime? referenceTime;
  final MemoryReflector reflector;

  Future<MemoryInvestigation> investigate(
    String query, {
    MemoryInvestigationDepth depth = MemoryInvestigationDepth.standard,
    MemorySearchFilters filters = const MemorySearchFilters(),
  }) async {
    final normalized = query.trim();
    if (normalized.isEmpty) throw ArgumentError.value(query, 'query');
    final evidence = <String, MemoryEvidence>{};
    final steps = <MemorySearchStep>[];
    final issues = <String>[];
    final limit = depth == MemoryInvestigationDepth.deep ? 12 : 6;

    await _search(
      normalized,
      MemorySearchMode.hybrid,
      limit,
      evidence,
      steps,
      issues,
      filters,
    );
    var reflection = reflector.reflect(
      evidence.values.toList(),
      depth,
      query: normalized,
    );
    if (!reflection.sufficient || depth == MemoryInvestigationDepth.deep) {
      final expanded = _expandedQuery(normalized, evidence.values);
      await _search(
        expanded,
        MemorySearchMode.lexical,
        limit,
        evidence,
        steps,
        issues,
        filters,
      );
      if (depth == MemoryInvestigationDepth.deep) {
        await _search(
          expanded,
          MemorySearchMode.semantic,
          limit,
          evidence,
          steps,
          issues,
          filters,
        );
      }
      reflection = reflector.reflect(
        evidence.values.toList(),
        depth,
        query: normalized,
      );
    }

    final ranked =
        evidence.values.toList()..sort((a, b) {
          final score = b.score.compareTo(a.score);
          return score != 0 ? score : b.endedAt.compareTo(a.endedAt);
        });
    return MemoryInvestigation(
      query: normalized,
      depth: depth,
      evidence:
          ranked
              .take(depth == MemoryInvestigationDepth.deep ? 24 : 12)
              .toList(),
      steps: steps,
      reflection: reflection,
      crossReferences: memoryCrossReferences(ranked),
      issues: issues,
    );
  }

  Future<void> _search(
    String query,
    MemorySearchMode mode,
    int limit,
    Map<String, MemoryEvidence> evidence,
    List<MemorySearchStep> steps,
    List<String> issues,
    MemorySearchFilters filters,
  ) async {
    final result = await memory.searchMemory(
      query,
      reference: referenceTime,
      limit: limit,
      mode: mode,
      filters: filters,
    );
    final found = <String, MemorySearchEvidence>{
      for (final item in result.evidence) item.id: item,
    };
    if (found.isEmpty && mode != MemorySearchMode.temporal) {
      final fallbackMode =
          mode == MemorySearchMode.semantic ? MemorySearchMode.lexical : mode;
      for (final term in memorySearchTerms(query).take(6)) {
        final fallback = await memory.searchMemory(
          term,
          reference: referenceTime,
          limit: limit,
          mode: fallbackMode,
          filters: filters,
        );
        for (final item in fallback.evidence) {
          found[item.id] = item;
        }
        if (fallback.semanticError != null) {
          issues.add('semantic search: ${fallback.semanticError}');
        }
        if (found.length >= limit) break;
      }
    }
    steps.add(
      MemorySearchStep(
        tool: 'search_memory_${mode.name}',
        query: query,
        resultCount: found.length,
      ),
    );
    if (result.semanticError != null) {
      issues.add('semantic search: ${result.semanticError}');
    }
    for (final item in found.values.take(limit)) {
      evidence[item.id] = evidenceFromSearch(item);
    }
  }

  String _expandedQuery(String query, Iterable<MemoryEvidence> evidence) {
    final queryTokens = memoryTokens(query).toSet();
    final counts = <String, int>{};
    for (final term in evidence.expand((item) => item.terms)) {
      final normalized = term.trim().toLowerCase();
      if (normalized.length < 4 || queryTokens.contains(normalized)) continue;
      counts[normalized] = (counts[normalized] ?? 0) + 1;
    }
    final ranked =
        counts.entries.toList()..sort((a, b) {
          final count = b.value.compareTo(a.value);
          return count != 0 ? count : a.key.compareTo(b.key);
        });
    final expansion = ranked.take(4).map((entry) => entry.key).join(' ');
    return expansion.isEmpty ? query : '$query $expansion';
  }
}
