import 'dart:io';

import 'package:kangoos_core/kangoos_core_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'database_encryption.dart';

const desktopDatabaseFileName = 'kangoos.db';

class DesktopDatabase {
  const DesktopDatabase({
    required this.supportDirectory,
    required this.file,
    required this.encryptionKey,
  });

  final Directory supportDirectory;
  final File file;
  final String encryptionKey;

  static Future<DesktopDatabase> resolve() async {
    final supportDirectory = await getApplicationSupportDirectory();
    final environmentKey = databaseEncryptionKeyFromEnvironment(
      Platform.environment,
    );
    final encryptionKey =
        environmentKey ??
        await DatabaseEncryptionKeyProvider().getOrCreateKey();
    return DesktopDatabase(
      supportDirectory: supportDirectory,
      file: File(
        Platform.environment[databasePathEnvironmentKey] ??
            p.join(supportDirectory.path, desktopDatabaseFileName),
      ),
      encryptionKey: encryptionKey,
    );
  }

  Future<KangoosDatabase> open() async {
    final encrypted = EncryptedDatabaseFile(file, encryptionKey);
    encrypted.applyPendingRestore();
    EncryptedDatabaseFile.removePlaintextBackups(file);
    if (EncryptedDatabaseFile.isPlaintext(file)) {
      encrypted.encryptFromPlaintext();
    }
    await encrypted.backupBeforeMigration(
      schemaVersion: KangoosDatabase.currentSchemaVersion,
    );
    final database = KangoosDatabase.native(file, encryptionKey: encryptionKey);
    await database.allSnippets();
    return database;
  }
}
