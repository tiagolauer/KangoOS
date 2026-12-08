import 'package:drift/drift.dart';

class ImportedDocuments extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get source => text()();
  TextColumn get collection => text()();
  TextColumn get externalId => text()();
  TextColumn get body => text()();
  TextColumn get nativeTable => text().nullable()();
  IntColumn get nativeId => integer().nullable()();
  DateTimeColumn get importedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column>> get uniqueKeys => [
    {source, collection, externalId},
  ];
}

class ImportedDocumentLinks extends Table {
  TextColumn get nativeTable => text()();
  IntColumn get nativeId => integer()();
  IntColumn get documentId => integer()();

  @override
  Set<Column> get primaryKey => {nativeTable, nativeId, documentId};

  @override
  bool get withoutRowId => true;
}
