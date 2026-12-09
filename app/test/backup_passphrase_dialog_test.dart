import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kangoos_app/capture/backup_passphrase_dialog.dart';
import 'package:kangoos_app/l10n/app_localizations.dart';
import 'package:kangoos_core/kangoos_core.dart';

const _validPassphrase = 'a long enough password';

void main() {
  late String? result;

  Future<void> open(
    WidgetTester tester,
    BackupPassphrasePurpose purpose,
  ) async {
    result = null;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder:
              (context) => TextButton(
                onPressed:
                    () async =>
                        result = await askBackupPassphrase(context, purpose),
                child: const Text('open'),
              ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> submit(WidgetTester tester) async {
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
  }

  Finder field(String key) => find.byKey(ValueKey(key));

  testWidgets('creating refuses a password that is too short', (tester) async {
    await open(tester, BackupPassphrasePurpose.create);
    final short = 'x' * (minimumBackupPassphraseLength - 1);
    await tester.enterText(field('backup-passphrase'), short);
    await tester.enterText(field('backup-passphrase-confirmation'), short);

    await submit(tester);

    expect(
      find.text('Use at least $minimumBackupPassphraseLength characters.'),
      findsOneWidget,
    );
    expect(result, isNull);
  });

  testWidgets('creating refuses passwords that do not match', (tester) async {
    await open(tester, BackupPassphrasePurpose.create);
    await tester.enterText(field('backup-passphrase'), _validPassphrase);
    await tester.enterText(
      field('backup-passphrase-confirmation'),
      '$_validPassphrase!',
    );

    await submit(tester);

    expect(find.text('The passwords do not match.'), findsOneWidget);
    expect(result, isNull);
  });

  testWidgets('creating returns the confirmed password', (tester) async {
    await open(tester, BackupPassphrasePurpose.create);
    await tester.enterText(field('backup-passphrase'), _validPassphrase);
    await tester.enterText(
      field('backup-passphrase-confirmation'),
      _validPassphrase,
    );

    await submit(tester);

    expect(result, _validPassphrase);
    expect(find.byType(BackupPassphraseDialog), findsNothing);
  });

  testWidgets('restoring asks once and accepts any length', (tester) async {
    await open(tester, BackupPassphrasePurpose.restore);

    expect(field('backup-passphrase-confirmation'), findsNothing);
    await tester.enterText(field('backup-passphrase'), 'old');
    await submit(tester);

    expect(result, 'old');
  });

  testWidgets('cancelling returns nothing', (tester) async {
    await open(tester, BackupPassphrasePurpose.create);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(result, isNull);
  });
}
