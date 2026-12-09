import 'dart:ffi';
import 'dart:io';

import 'package:kangoos_core/kangoos_core.dart';
import 'package:kangoos_core/kangoos_core_storage.dart';
import 'package:sqlite3/open.dart';
import 'package:test/test.dart';

const _libraryEnvironmentKey = 'KANGOOS_SQLCIPHER_LIBRARY';
const _oldMachineKey = 'old-machine-device-key';
const _newMachineKey = 'new-machine-device-key';
const _passphrase = "correct horse's battery";
const _marker = 'portable-backup-marker-61';

void main() {
  final libraryPath = Platform.environment[_libraryEnvironmentKey];
  final sqlCipherSkip =
      libraryPath == null
          ? 'Set $_libraryEnvironmentKey to the bundled SQLCipher library.'
          : false;
  late Directory directory;

  setUp(() {
    if (libraryPath != null) {
      open.overrideFor(
        OperatingSystem.windows,
        () => DynamicLibrary.open(libraryPath),
      );
    }
    directory = Directory.systemTemp.createTempSync('kangoos_portable_backup');
  });

  tearDown(() {
    open.reset();
    directory.deleteSync(recursive: true);
  });

  File file(String name) => File('${directory.path}/$name');

  Future<File> createBackupOnOldMachine() async {
    final source = KangoosDatabase.native(
      file('old.db'),
      encryptionKey: _oldMachineKey,
    );
    await source.createSnippet(
      SnippetsCompanion.insert(title: 'Portable', content: _marker),
    );
    final backup = await source.encryptedFile.backupWithPassphrase(
      file('portable.db'),
      _passphrase,
    );
    await source.close();
    return backup;
  }

  Future<KangoosDatabase> freshDatabaseOnNewMachine() async {
    final database = KangoosDatabase.native(
      file('new.db'),
      encryptionKey: _newMachineKey,
    );
    await database.allSnippets();
    return database;
  }

  test(
    'a password backup restores on a machine with a different device key',
    () async {
      final backup = await createBackupOnOldMachine();
      final target = await freshDatabaseOnNewMachine();

      expect(EncryptedDatabaseFile.isPlaintext(backup), isFalse);
      expect(EncryptedDatabaseFile(backup, _oldMachineKey).canOpen(), isFalse);
      expect(EncryptedDatabaseFile(backup, _passphrase).canOpen(), isTrue);
      expect(EncryptedDatabaseFile(backup, _newMachineKey).canOpen(), isFalse);

      await target.encryptedFile.stageRestoreWithPassphrase(
        backup,
        _passphrase,
      );
      await target.close();
      EncryptedDatabaseFile(
        file('new.db'),
        _newMachineKey,
      ).applyPendingRestore();

      final restored = KangoosDatabase.native(
        file('new.db'),
        encryptionKey: _newMachineKey,
      );
      addTearDown(restored.close);
      expect((await restored.allSnippets()).single.content, _marker);
      expect(restored.schemaVersion, KangoosDatabase.currentSchemaVersion);
    },
    skip: sqlCipherSkip,
  );

  test('a wrong password is rejected before anything is staged', () async {
    final backup = await createBackupOnOldMachine();
    final target = await freshDatabaseOnNewMachine();
    addTearDown(target.close);

    await expectLater(
      target.encryptedFile.stageRestoreWithPassphrase(
        backup,
        'not the right password',
      ),
      throwsA(isA<WrongDatabaseKeyException>()),
    );
    expect(file('new.db.restore-pending').existsSync(), isFalse);
  }, skip: sqlCipherSkip);

  test(
    'a device-key backup is still recognised and restores without a password',
    () async {
      final database = KangoosDatabase.native(
        file('device.db'),
        encryptionKey: _oldMachineKey,
      );
      addTearDown(database.close);
      await database.createSnippet(
        SnippetsCompanion.insert(title: 'Device', content: _marker),
      );

      final backup = await database.encryptedFile.copyTo(
        file('device-backup.db'),
      );

      expect(EncryptedDatabaseFile(backup, _oldMachineKey).canOpen(), isTrue);
    },
    skip: sqlCipherSkip,
  );

  test('a short password is refused before the database is touched', () {
    final database = KangoosDatabase.native(
      file('short.db'),
      encryptionKey: _oldMachineKey,
    );
    addTearDown(database.close);

    expect(
      () => database.encryptedFile.backupWithPassphrase(
        file('short-backup.db'),
        'x' * (minimumBackupPassphraseLength - 1),
      ),
      throwsArgumentError,
    );
    expect(file('short-backup.db').existsSync(), isFalse);
  });
}
