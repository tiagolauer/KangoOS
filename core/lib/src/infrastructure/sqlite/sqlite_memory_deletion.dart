import 'package:drift/drift.dart';

import '../../database/database.dart';
import '../../database/tables/activity_summaries_table.dart';
import '../../memory/imported_memory.dart';
import '../../memory/memory_deletion.dart';

class SqliteMemoryDeletion {
  const SqliteMemoryDeletion(this.database);

  final KangoosDatabase database;

  Future<MemoryDeletionPreview> preview(MemoryDeletionFilter filter) async {
    filter.validate();
    return (await _memoryDeletionTargets(filter)).preview;
  }

  Future<MemoryDeletionResult> delete(MemoryDeletionFilter filter) =>
      database.transaction(() async {
        filter.validate();
        final targets = await _memoryDeletionTargets(filter);
        final activityIds = targets.activities.map((row) => row.id).toList();
        if (activityIds.isNotEmpty) {
          if (filter.modalities.isEmpty ||
              filter.modalities.contains(MemoryModality.metadata)) {
            for (final ids in _idChunks(activityIds)) {
              await (database.delete(database.activities)
                ..where((row) => row.id.isIn(ids))).go();
            }
          } else {
            final values = ActivitiesCompanion(
              capturedText:
                  filter.modalities.contains(MemoryModality.vision)
                      ? const Value(null)
                      : const Value.absent(),
              capturedScreenText:
                  filter.modalities.contains(MemoryModality.vision)
                      ? const Value(null)
                      : const Value.absent(),
              capturedClipboard:
                  filter.modalities.contains(MemoryModality.clipboard)
                      ? const Value(null)
                      : const Value.absent(),
              capturedUrl:
                  filter.modalities.contains(MemoryModality.browser)
                      ? const Value(null)
                      : const Value.absent(),
              capturedAudioText:
                  filter.modalities.contains(MemoryModality.audio)
                      ? const Value(null)
                      : const Value.absent(),
            );
            for (final ids in _idChunks(activityIds)) {
              await (database.update(database.activities)
                ..where((row) => row.id.isIn(ids))).write(values);
            }
          }
        }

        for (final ids in _idChunks(
          targets.episodes.map((row) => row.id).toList(),
        )) {
          await (database.delete(database.memoryEpisodes)
            ..where((row) => row.id.isIn(ids))).go();
        }
        for (final ids in _idChunks(
          targets.summaries.map((row) => row.id).toList(),
        )) {
          await (database.delete(database.activitySummaries)
            ..where((row) => row.id.isIn(ids))).go();
        }
        if (filter.coversEverything) {
          await database.customUpdate(
            'UPDATE imported_documents SET body = ? WHERE native_id IS NULL',
            variables: [Variable.withString(erasedImportedDocumentBody)],
            updates: {database.importedDocuments},
          );
        }
        return MemoryDeletionResult(
          activities: targets.preview.activities,
          episodes: targets.preview.episodes,
          summaries: targets.preview.summaries,
          embeddings: targets.preview.embeddings,
        );
      });

  Future<_MemoryDeletionTargets> _memoryDeletionTargets(
    MemoryDeletionFilter filter,
  ) async {
    final candidates = await _matchingActivities(filter);
    final candidateIds = candidates.map((row) => row.id).toSet();
    final deletesActivities = filter.memoryTypes.contains(MemoryType.activity);
    final deletesEpisodes =
        deletesActivities || filter.memoryTypes.contains(MemoryType.episode);
    final deletesAutomaticSummaries =
        deletesEpisodes ||
        filter.memoryTypes.contains(MemoryType.automaticSummary);

    final episodeQuery = database.select(database.memoryEpisodes);
    episodeQuery.where((row) {
      Expression<bool> predicate = const Constant(true);
      if (filter.start != null) {
        predicate &= row.endedAt.isBiggerThanValue(filter.start!);
      }
      if (filter.end != null) {
        predicate &= row.startedAt.isSmallerThanValue(filter.end!);
      }
      return predicate;
    });
    final matchingEpisodes =
        deletesEpisodes
            ? (await episodeQuery.get()).where((episode) {
              if (filter.preserveImported &&
                  isImportedEpisodeKey(episode.sourceKey)) {
                return false;
              }
              if (episode.sourceActivityIds.any(candidateIds.contains)) {
                return true;
              }
              if (episode.sourceActivityIds.isNotEmpty) return false;
              if (filter.activityIds.isNotEmpty) {
                return candidates.any(
                  (activity) =>
                      !activity.capturedAt.isBefore(episode.startedAt) &&
                      activity.capturedAt.isBefore(episode.endedAt),
                );
              }
              return _matchesApplications(episode.applications, filter);
            }).toList()
            : const <MemoryEpisode>[];

    final summaryQuery = database.select(database.activitySummaries);
    summaryQuery.where((row) {
      Expression<bool> predicate = const Constant(true);
      if (filter.start != null) {
        predicate &= row.periodEnd.isBiggerThanValue(filter.start!);
      }
      if (filter.end != null) {
        predicate &= row.periodStart.isSmallerThanValue(filter.end!);
      }
      return predicate;
    });
    final matchingSummaries =
        (await summaryQuery.get()).where((summary) {
          final automaticDurable =
              summary.kind == SummaryKind.durable &&
              summary.content.startsWith(automaticDurableMemoryPrefix);
          final selected = switch (summary.kind) {
            SummaryKind.manual => filter.memoryTypes.contains(
              MemoryType.manualSummary,
            ),
            SummaryKind.durable =>
              automaticDurable
                  ? deletesAutomaticSummaries
                  : filter.memoryTypes.contains(MemoryType.durableMemory),
            _ => deletesAutomaticSummaries,
          };
          if (!selected) return false;
          if (summary.kind == SummaryKind.manual ||
              (summary.kind == SummaryKind.durable && !automaticDurable) ||
              (filter.activityIds.isEmpty &&
                  filter.applications.isEmpty &&
                  filter.modalities.isEmpty)) {
            return true;
          }
          if (automaticDurable) {
            final evidenceIds =
                RegExp(r'episódio #(\d+)')
                    .allMatches(summary.content)
                    .map((match) => int.parse(match.group(1)!))
                    .toSet();
            if (evidenceIds.isNotEmpty &&
                matchingEpisodes.any(
                  (episode) => evidenceIds.contains(episode.id),
                )) {
              return true;
            }
          }
          return candidates.any(
            (activity) =>
                !activity.capturedAt.isBefore(summary.periodStart) &&
                activity.capturedAt.isBefore(summary.periodEnd),
          );
        }).toList();

    final affectedActivities =
        deletesActivities ? candidates : const <Activity>[];
    return _MemoryDeletionTargets(
      activities: affectedActivities,
      episodes: matchingEpisodes,
      summaries: matchingSummaries,
    );
  }

  Future<List<Activity>> _matchingActivities(
    MemoryDeletionFilter filter,
  ) async {
    final sql = StringBuffer('SELECT * FROM activities WHERE 1 = 1');
    final variables = <Variable>[];
    if (filter.preserveImported) {
      sql.write(' AND (source_id IS NULL OR source_id NOT LIKE ?)');
      variables.add(Variable.withString('$piecesActivitySourcePrefix%'));
    }
    if (filter.start != null) {
      sql.write(' AND captured_at >= ?');
      variables.add(Variable.withDateTime(filter.start!));
    }
    if (filter.end != null) {
      sql.write(' AND captured_at < ?');
      variables.add(Variable.withDateTime(filter.end!));
    }
    if (filter.activityIds.isNotEmpty) {
      sql.write(
        ' AND id IN (${List.filled(filter.activityIds.length, '?').join(', ')})',
      );
      variables.addAll(filter.activityIds.map(Variable.withInt));
    }
    final applications =
        filter.applications
            .map((application) => application.trim().toLowerCase())
            .where((application) => application.isNotEmpty)
            .toSet();
    if (applications.isNotEmpty) {
      sql.write(
        ' AND LOWER(app_name) IN (${List.filled(applications.length, '?').join(', ')})',
      );
      variables.addAll(applications.map(Variable.withString));
    }
    if (filter.modalities.isNotEmpty &&
        !filter.modalities.contains(MemoryModality.metadata)) {
      final fields = <String>[];
      if (filter.modalities.contains(MemoryModality.vision)) {
        fields.add("NULLIF(captured_text, '') IS NOT NULL");
        fields.add("NULLIF(captured_screen_text, '') IS NOT NULL");
      }
      if (filter.modalities.contains(MemoryModality.clipboard)) {
        fields.add("NULLIF(captured_clipboard, '') IS NOT NULL");
      }
      if (filter.modalities.contains(MemoryModality.browser)) {
        fields.add("NULLIF(captured_url, '') IS NOT NULL");
      }
      if (filter.modalities.contains(MemoryModality.audio)) {
        fields.add("NULLIF(captured_audio_text, '') IS NOT NULL");
      }
      sql.write(' AND (${fields.join(' OR ')})');
    }
    final rows =
        await database
            .customSelect(
              sql.toString(),
              variables: variables,
              readsFrom: {database.activities},
            )
            .get();
    return rows.map((row) => database.activities.map(row.data)).toList();
  }

  static bool _matchesApplications(
    List<String> episodeApplications,
    MemoryDeletionFilter filter,
  ) {
    if (filter.applications.isEmpty) return true;
    final selected =
        filter.applications
            .map((application) => application.trim().toLowerCase())
            .toSet();
    return episodeApplications
        .map((application) => application.toLowerCase())
        .any(selected.contains);
  }

  static Iterable<List<int>> _idChunks(List<int> ids) sync* {
    const chunkSize = 500;
    for (var start = 0; start < ids.length; start += chunkSize) {
      final end =
          start + chunkSize < ids.length ? start + chunkSize : ids.length;
      yield ids.sublist(start, end);
    }
  }
}

class _MemoryDeletionTargets {
  const _MemoryDeletionTargets({
    required this.activities,
    required this.episodes,
    required this.summaries,
  });

  final List<Activity> activities;
  final List<MemoryEpisode> episodes;
  final List<ActivitySummary> summaries;

  MemoryDeletionPreview get preview => MemoryDeletionPreview(
    activities: activities.length,
    episodes: episodes.length,
    summaries: summaries.length,
    embeddings: episodes.where((episode) => episode.embedding != null).length,
  );
}
