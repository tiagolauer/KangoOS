const minimumBackupPassphraseLength = 12;

class WrongDatabaseKeyException implements Exception {
  const WrongDatabaseKeyException(this.cause);

  final Object cause;

  @override
  String toString() =>
      'Could not read the database with the given key or passphrase (wrong '
      'secret, or the file is corrupted or not actually encrypted): $cause';
}

void requireBackupPassphrase(String passphrase) {
  if (passphrase.length < minimumBackupPassphraseLength) {
    throw ArgumentError.value(
      '<redacted>',
      'passphrase',
      'must have at least $minimumBackupPassphraseLength characters',
    );
  }
}
