import 'dart:io';

import 'package:kangoos_core/kangoos_core.dart';
import 'package:kangoos_core/kangoos_core_storage.dart';
import 'package:kangoos_core/src/cli/kango_cli.dart';
import 'package:test/test.dart';

const _report = PiecesImportReport(
  dryRun: false,
  archivedByCollection: {'tags': 2, 'workstreamEvents': 3},
  alreadyImported: 4,
  activities: 3,
  episodes: 1,
  conversations: 1,
  messages: 2,
  credentialDocumentsSkipped: 1,
  invalidDocuments: [],
);

void main() {
  late KangoosDatabase database;
  late Directory archive;
  late StringBuffer out;
  late StringBuffer err;
  PiecesImportOptions? receivedOptions;
  Directory? receivedArchive;

  setUp(() {
    database = KangoosDatabase.memory();
    archive = Directory.systemTemp.createTempSync('kango-cli-import-');
    out = StringBuffer();
    err = StringBuffer();
    receivedOptions = null;
    receivedArchive = null;
  });

  tearDown(() async {
    await database.close();
    archive.deleteSync(recursive: true);
  });

  Future<PiecesImportReport> record(
    Directory folder,
    PiecesImportOptions options,
    PiecesImportProgress onProgress,
  ) async {
    receivedArchive = folder;
    receivedOptions = options;
    onProgress('tags', 2, 2);
    return _report;
  }

  Future<int> run(
    List<String> arguments, {
    PiecesArchiveImport? importPieces,
  }) => runKangoCli(
    arguments,
    snippets: SnippetService(repository: SqliteSnippetRepository(database)),
    importPieces: importPieces,
    out: out,
    err: err,
  );

  test('import requires a source and a folder', () async {
    expect(await run(['import'], importPieces: record), 64);
    expect(await run(['import', 'pieces'], importPieces: record), 64);
    expect(
      await run(['import', 'other', archive.path], importPieces: record),
      64,
    );
    expect(err.toString(), contains('kango import pieces <folder>'));
  });

  test('import rejects a folder that does not exist', () async {
    final code = await run([
      'import',
      'pieces',
      '${archive.path}-missing',
    ], importPieces: record);

    expect(code, 66);
    expect(err.toString(), contains('does not exist'));
  });

  test('import is unavailable when no importer is wired', () async {
    expect(await run(['import', 'pieces', archive.path]), 70);
  });

  test('import runs with safe defaults and prints the report', () async {
    final code = await run([
      'import',
      'pieces',
      archive.path,
    ], importPieces: record);

    final printed = out.toString();
    expect(code, 0);
    expect(receivedArchive?.path, archive.path);
    expect(receivedOptions?.dryRun, isFalse);
    expect(receivedOptions?.includeCredentials, isFalse);
    expect(printed, contains('Import finished.'));
    expect(printed, contains('Archived documents: 5 (already imported: 4)'));
    expect(printed, contains('Activities: 3'));
    expect(printed, contains('Episodes: 1'));
    expect(printed, contains('Conversations: 1 (messages: 2)'));
    expect(printed, contains('Credential documents skipped: 1'));
    expect(printed, contains('Invalid documents: 0'));
    expect(err.toString(), contains('tags: 2/2'));
  });

  test('import forwards the dry-run and credential flags', () async {
    await run([
      'import',
      'pieces',
      archive.path,
      '--dry-run',
      '--include-credentials',
    ], importPieces: record);

    expect(receivedOptions?.dryRun, isTrue);
    expect(receivedOptions?.includeCredentials, isTrue);
  });

  test('import reports an unreadable archive', () async {
    final code = await run(
      ['import', 'pieces', archive.path],
      importPieces:
          (folder, options, onProgress) =>
              throw const FormatException('No Pieces database found.'),
    );

    expect(code, 65);
    expect(err.toString(), contains('No Pieces database found.'));
  });
}
