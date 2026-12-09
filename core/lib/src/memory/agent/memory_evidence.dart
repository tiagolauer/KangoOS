import '../../connectors/agent_connector.dart';
import '../../database/database.dart';
import '../memory_query_engine.dart';
import 'memory_agent_models.dart';

List<String> memorySearchTerms(String query) {
  const stopWords = {
    'com',
    'das',
    'dos',
    'para',
    'que',
    'uma',
    'the',
    'and',
    'for',
    'what',
    'when',
    'where',
  };
  return memoryTokens(query)
      .where((term) => term.length >= 3 && !stopWords.contains(term))
      .toSet()
      .toList();
}

MemoryEvidence evidenceFromSearch(MemorySearchEvidence item) => MemoryEvidence(
  id: item.id,
  kind: evidenceKindForSource(item.source),
  title: item.title,
  content: clippedEvidenceContent(item.content),
  startedAt: item.startedAt,
  endedAt: item.endedAt,
  score: item.score,
  terms: [
    ...item.applications,
    ...item.projects,
    ...memoryTokens(item.content).take(8),
  ],
);

MemoryEvidence evidenceFromEpisode(MemoryEpisode episode, {double score = 1}) =>
    MemoryEvidence(
      id: 'episode:${episode.id}',
      kind: MemoryEvidenceKind.episode,
      title: episode.title,
      content: clippedEvidenceContent(
        [
          episode.summary,
          ...episode.decisions,
          ...episode.actionItems,
          ...episode.technologies,
          ...episode.entities,
        ].join('\n'),
      ),
      startedAt: episode.startedAt,
      endedAt: episode.endedAt,
      score: score,
      terms: [...episode.applications, ...episode.topics, ...episode.entities],
    );

MemoryEvidenceKind evidenceKindForSource(MemoryEvidenceSource source) =>
    switch (source) {
      MemoryEvidenceSource.episode => MemoryEvidenceKind.episode,
      MemoryEvidenceSource.summary => MemoryEvidenceKind.summary,
      MemoryEvidenceSource.durableMemory => MemoryEvidenceKind.durableMemory,
      MemoryEvidenceSource.conversation => MemoryEvidenceKind.conversation,
      MemoryEvidenceSource.snippet => MemoryEvidenceKind.snippet,
    };

MemoryEvidenceKind evidenceKindForConnector(ConnectorEvidenceKind source) =>
    switch (source) {
      ConnectorEvidenceKind.file => MemoryEvidenceKind.file,
      ConnectorEvidenceKind.browser => MemoryEvidenceKind.browser,
      ConnectorEvidenceKind.calendar => MemoryEvidenceKind.calendar,
      ConnectorEvidenceKind.web => MemoryEvidenceKind.web,
      ConnectorEvidenceKind.persona => MemoryEvidenceKind.persona,
    };

List<String> memoryTokens(String value) =>
    value
        .toLowerCase()
        .split(RegExp(r'[^a-z0-9_+#.-]+'))
        .where((token) => token.length >= 3)
        .toList();

String clippedEvidenceContent(String value) =>
    value.length <= maxMemoryEvidenceContentLength
        ? value
        : value.substring(0, maxMemoryEvidenceContentLength);
