import 'memory_agent_models.dart';

String renderDeepStudyMarkdown(MemoryInvestigation investigation) {
  final reflection = investigation.reflection;
  final buffer =
      StringBuffer()
        ..writeln('# DeepStudy: ${investigation.query}')
        ..writeln()
        ..writeln('## Avaliação')
        ..writeln()
        ..writeln('- Confiança: ${reflection.confidence.toStringAsFixed(2)}')
        ..writeln(
          '- Cobertura de evidências: ${reflection.evidenceCoverage.toStringAsFixed(2)}',
        )
        ..writeln(
          '- Lacunas: ${reflection.missingEvidence.isEmpty ? 'nenhuma' : reflection.missingEvidence.join(', ')}',
        )
        ..writeln()
        ..writeln('## Contradições')
        ..writeln();
  if (reflection.contradictions.isEmpty) {
    buffer.writeln('Nenhuma contradição detectada.');
  } else {
    for (final contradiction in reflection.contradictions) {
      buffer.writeln(
        '- ${contradiction.description} '
        '${contradiction.evidenceIds.map((id) => '[$id]').join(' ')}',
      );
    }
  }
  buffer
    ..writeln()
    ..writeln('## Trilha de evidências')
    ..writeln();
  for (final item in investigation.evidence) {
    buffer
      ..writeln('### ${item.id} · ${item.title}')
      ..writeln()
      ..writeln(
        '${item.startedAt.toIso8601String()} — ${item.endedAt.toIso8601String()}',
      );
    if (item.sourceUri != null) buffer.writeln('Fonte: ${item.sourceUri}');
    if (item.untrusted) buffer.writeln('Conteúdo externo/não confiável.');
    buffer
      ..writeln()
      ..writeln(item.content)
      ..writeln();
  }
  buffer
    ..writeln('## Referências cruzadas')
    ..writeln();
  if (investigation.crossReferences.isEmpty) {
    buffer.writeln('Nenhuma referência cruzada corroborada foi encontrada.');
  } else {
    for (final entry in investigation.crossReferences.entries) {
      buffer.writeln('- ${entry.key}: ${entry.value.join(', ')}');
    }
  }
  return buffer.toString().trimRight();
}
