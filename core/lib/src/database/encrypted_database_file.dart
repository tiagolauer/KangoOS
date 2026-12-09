import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' show Database, sqlite3;

import 'database_secrets.dart';

class EncryptedDatabaseFile {
  const EncryptedDatabaseFile(this.file, this.key);

  final File file;
  final String key;

  static const _backupPagesPerStep = 16384;
  static const _pendingRestoreSuffix = '.restore-pending';
  static const _restoreRollbackSuffix = '.restore-rollback';
  static const _writingSuffix = '.writing';
  static const _encryptingSuffix = '.encrypting';
  static const _plaintextBackupSuffix = '.plaintext-backup';
  static const _backupFolder = 'backups';
  static const _journalSidecars = ['-wal', '-shm'];
  static final _sqliteMagic = 'SQLite format 3\x00'.codeUnits;

  File get pendingRestore => File('${file.path}$_pendingRestoreSuffix');

  static bool isPlaintext(File file) {
    if (!file.existsSync()) return false;
    final handle = file.openSync();
    try {
      final header = handle.readSync(_sqliteMagic.length);
      if (header.length < _sqliteMagic.length) return false;
      for (var i = 0; i < _sqliteMagic.length; i++) {
        if (header[i] != _sqliteMagic[i]) return false;
      }
      return true;
    } finally {
      handle.closeSync();
    }
  }

  static void removePlaintextBackups(File databaseFile) {
    final prefix = '${p.basename(databaseFile.path)}$_plaintextBackupSuffix';
    if (!databaseFile.parent.existsSync()) return;
    for (final entity in databaseFile.parent.listSync()) {
      final name = p.basename(entity.path);
      if (entity is File && (name == prefix || name.startsWith('$prefix-'))) {
        entity.deleteSync();
      }
    }
  }

  static void Function(Database) cipherSetup(String key) => (database) {
    database.execute('PRAGMA key = ${_sqlString(key)};');
    if (database.select('PRAGMA cipher_version;').isEmpty) {
      throw StateError(
        'SQLCipher native library not found; refusing to open the '
        'database in plaintext.',
      );
    }
    try {
      database.select('SELECT count(*) FROM sqlite_master;');
    } catch (error) {
      throw WrongDatabaseKeyException(error);
    }
  };

  bool canOpen() {
    try {
      _open(file, key).dispose();
      return true;
    } on WrongDatabaseKeyException {
      return false;
    }
  }

  void encryptFromPlaintext() {
    final encrypted = File('${file.path}$_encryptingSuffix');
    if (encrypted.existsSync()) encrypted.deleteSync();

    final database = sqlite3.open(file.path);
    try {
      database.execute(
        'ATTACH DATABASE ${_sqlString(encrypted.path)} AS encrypted '
        'KEY ${_sqlString(key)};',
      );
      database.select("SELECT sqlcipher_export('encrypted');");
      database.execute('DETACH DATABASE encrypted;');
    } finally {
      database.dispose();
    }

    removePlaintextBackups(file);
    final backup = File('${file.path}$_plaintextBackupSuffix');
    file.renameSync(backup.path);
    try {
      encrypted.renameSync(file.path);
      backup.deleteSync();
    } catch (_) {
      if (file.existsSync()) file.deleteSync();
      if (backup.existsSync()) backup.renameSync(file.path);
      if (encrypted.existsSync()) encrypted.deleteSync();
      rethrow;
    }
  }

  Future<File> copyTo(File destination, {String? rekeyTo}) async {
    if (!file.existsSync()) {
      throw ArgumentError.value(file.path, 'source', 'does not exist');
    }
    final sourcePath = p.canonicalize(file.absolute.path).toLowerCase();
    final destinationPath =
        p.canonicalize(destination.absolute.path).toLowerCase();
    if (sourcePath == destinationPath) {
      throw ArgumentError.value(
        destination.path,
        'destination',
        'must differ from the source database',
      );
    }
    destination.parent.createSync(recursive: true);
    final writing = File('${destination.path}$_writingSuffix');
    if (writing.existsSync()) writing.deleteSync();

    final sourceDatabase = _open(file, key);
    final destinationDatabase = _open(writing, key);
    try {
      await sourceDatabase
          .backup(destinationDatabase, nPage: _backupPagesPerStep)
          .drain<void>();
      if (rekeyTo == null) {
        _verifyIntegrity(destinationDatabase);
      } else {
        destinationDatabase.execute('PRAGMA rekey = ${_sqlString(rekeyTo)};');
      }
    } finally {
      destinationDatabase.dispose();
      sourceDatabase.dispose();
    }
    if (rekeyTo != null) {
      final rekeyed = _open(writing, rekeyTo);
      try {
        _verifyIntegrity(rekeyed);
      } finally {
        rekeyed.dispose();
      }
    }

    if (destination.existsSync()) destination.deleteSync();
    writing.renameSync(destination.path);
    return destination;
  }

  Future<File> backupWithPassphrase(File destination, String passphrase) {
    requireBackupPassphrase(passphrase);
    return copyTo(destination, rekeyTo: passphrase);
  }

  Future<File> stageRestoreFrom(File backup) =>
      EncryptedDatabaseFile(backup, key).copyTo(pendingRestore);

  Future<File> stageRestoreWithPassphrase(File backup, String passphrase) =>
      EncryptedDatabaseFile(
        backup,
        passphrase,
      ).copyTo(pendingRestore, rekeyTo: key);

  Future<File?> backupBeforeMigration({
    required int schemaVersion,
    Directory? backupDirectory,
  }) async {
    if (!file.existsSync() || file.lengthSync() == 0) return null;
    final database = _open(file, key);
    late final int version;
    try {
      version =
          database.select('PRAGMA user_version;').first.values.first as int;
    } finally {
      database.dispose();
    }
    if (version >= schemaVersion) return null;

    final directory =
        backupDirectory ?? Directory(p.join(file.parent.path, _backupFolder));
    return copyTo(
      File(
        p.join(
          directory.path,
          'kangoos-pre-migration-v$version-to-v$schemaVersion.db',
        ),
      ),
    );
  }

  void applyPendingRestore() {
    final pending = pendingRestore;
    if (!pending.existsSync()) return;
    final pendingDatabase = _open(pending, key);
    try {
      _verifyIntegrity(pendingDatabase);
    } finally {
      pendingDatabase.dispose();
    }

    final rollback = File('${file.path}$_restoreRollbackSuffix');
    if (rollback.existsSync()) rollback.deleteSync();
    if (file.existsSync()) file.renameSync(rollback.path);
    try {
      pending.renameSync(file.path);
      for (final suffix in _journalSidecars) {
        final sidecar = File('${file.path}$suffix');
        if (sidecar.existsSync()) sidecar.deleteSync();
      }
      if (rollback.existsSync()) rollback.deleteSync();
    } catch (_) {
      if (file.existsSync()) file.deleteSync();
      if (rollback.existsSync()) rollback.renameSync(file.path);
      rethrow;
    }
  }

  static Database _open(File file, String key) {
    final database = sqlite3.open(file.path);
    try {
      cipherSetup(key)(database);
      return database;
    } catch (_) {
      database.dispose();
      rethrow;
    }
  }

  static void _verifyIntegrity(Database database) {
    final result = database.select('PRAGMA integrity_check;');
    if (result.length != 1 || result.first.values.first != 'ok') {
      throw StateError('Database integrity check failed: $result');
    }
  }

  static String _sqlString(String value) => "'${value.replaceAll("'", "''")}'";
}
