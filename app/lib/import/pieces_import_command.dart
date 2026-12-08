import 'dart:io';

import 'package:kangoos_core/kangoos_core.dart';
import 'package:path/path.dart' as p;

import '../desktop_database.dart';

const importPiecesArgument = '--import-pieces';
const piecesImportLogFileName = 'pieces-import.log';

const _dryRunFlag = '--dry-run';
const _includeCredentialsFlag = '--include-credentials';
const _usage =
    'kangoos_app $importPiecesArgument <folder> '
    '[$_dryRunFlag] [$_includeCredentialsFlag]';
const _exitOk = 0;
const _exitUsage = 64;
const _exitInvalidArchive = 65;
const _exitFailure = 70;

bool isPiecesImportInvocation(List<String> arguments) =>
    arguments.isNotEmpty && arguments.first == importPiecesArgument;

class PiecesImportRequest {
  const PiecesImportRequest({required this.archive, required this.options});

  final Directory archive;
  final PiecesImportOptions options;

  static PiecesImportRequest parse(List<String> arguments) {
    if (!isPiecesImportInvocation(arguments) || arguments.length < 2) {
      throw const FormatException('Usage: $_usage');
    }
    final flags = arguments.skip(2).toSet();
    final unknown = flags.difference({_dryRunFlag, _includeCredentialsFlag});
    if (unknown.isNotEmpty) {
      throw FormatException('Unknown option ${unknown.first}. Usage: $_usage');
    }
    return PiecesImportRequest(
      archive: Directory(arguments[1]),
      options: PiecesImportOptions(
        dryRun: flags.contains(_dryRunFlag),
        includeCredentials: flags.contains(_includeCredentialsFlag),
      ),
    );
  }
}

Future<int> runPiecesImportCommand(List<String> arguments) async {
  final desktop = await DesktopDatabase.resolve();
  final log = File(
    p.join(desktop.supportDirectory.path, piecesImportLogFileName),
  ).openSync(mode: FileMode.write);
  void write(String line) =>
      log
        ..writeStringSync('$line\n')
        ..flushSync();

  try {
    final PiecesImportRequest request;
    try {
      request = PiecesImportRequest.parse(arguments);
    } on FormatException catch (error) {
      write('Error: ${error.message}');
      return _exitUsage;
    }
    final database = await desktop.open();
    try {
      final report = await importPiecesArchive(
        database,
        request.archive,
        options: request.options,
        onProgress:
            (collection, processed, total) =>
                write('$collection: $processed/$total'),
      );
      final stored = await piecesStoredMemory(database);
      _reportLines(report, stored).forEach(write);
      return _exitOk;
    } on FormatException catch (error) {
      write('Error: ${error.message}');
      return _exitInvalidArchive;
    } finally {
      await database.close();
    }
  } on Object catch (error, stackTrace) {
    write('Error: $error\n$stackTrace');
    return _exitFailure;
  } finally {
    log.closeSync();
  }
}

List<String> _reportLines(
  PiecesImportReport report,
  PiecesStoredMemory stored,
) => [
  report.dryRun ? 'Dry run: nothing was written.' : 'Import finished.',
  'Archived documents: ${report.archived} '
      '(already imported: ${report.alreadyImported})',
  'Activities: ${report.activities}',
  'Episodes: ${report.episodes}',
  'Conversations: ${report.conversations} (messages: ${report.messages})',
  'Credential documents skipped: ${report.credentialDocumentsSkipped}',
  'Invalid documents: ${report.invalidDocuments.length}',
  'Stored now: archived=${stored.archived} '
      'activities=${stored.activities} episodes=${stored.episodes}',
];
