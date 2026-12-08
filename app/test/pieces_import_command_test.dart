import 'package:flutter_test/flutter_test.dart';

import 'package:kangoos_app/import/pieces_import_command.dart';

void main() {
  test('only the import switch selects the import mode', () {
    expect(isPiecesImportInvocation(const []), isFalse);
    expect(isPiecesImportInvocation(const ['--other']), isFalse);
    expect(isPiecesImportInvocation(const ['--import-pieces']), isTrue);
  });

  test('parses the folder with safe defaults', () {
    final request = PiecesImportRequest.parse(const [
      '--import-pieces',
      r'C:\archive',
    ]);

    expect(request.archive.path, r'C:\archive');
    expect(request.options.dryRun, isFalse);
    expect(request.options.includeCredentials, isFalse);
  });

  test('parses the dry-run and credential options', () {
    final request = PiecesImportRequest.parse(const [
      '--import-pieces',
      r'C:\archive',
      '--include-credentials',
      '--dry-run',
    ]);

    expect(request.options.dryRun, isTrue);
    expect(request.options.includeCredentials, isTrue);
  });

  test('rejects a missing folder and unknown options', () {
    expect(
      () => PiecesImportRequest.parse(const ['--import-pieces']),
      throwsFormatException,
    );
    expect(
      () => PiecesImportRequest.parse(const [
        '--import-pieces',
        r'C:\archive',
        '--force',
      ]),
      throwsFormatException,
    );
  });
}
