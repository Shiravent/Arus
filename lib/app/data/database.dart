import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:path_provider/path_provider.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [Wallets, TransactionEntries, TransactionItems, Categories],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase({QueryExecutor? executor}) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
    onCreate: (m) async {
      await m.createAll();
    },
  );

  static QueryExecutor _openConnection() => driftDatabase(
    name: 'arus_db',
    native: DriftNativeOptions(
      databaseDirectory: getApplicationSupportDirectory,
    ),
  );
}

// Tables

// Wallet enum type
enum WalletType { cash, bank, ewallet, other }

// Wallets Table
class Wallets extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get name => text().withLength(min: 1, max: 50)();
  TextColumn get type => textEnum<WalletType>()();
  TextColumn get currency => text().withDefault(const Constant('IDR'))();
  IntColumn get initialBalance => integer().withDefault(const Constant(0))();

  // IntColumn get colorValue => integer().nullable()();
  // TextColumn get iconKey => text().nullable()();
  // IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  BoolColumn get isArchived =>
      boolean().withDefault(const Constant(false))(); // deleted = arhived
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  // DateTimeColumn get deletedAt => dateTime().nullable()(); // Ga kepake, mending soft delete

  @override
  Set<Column> get primaryKey => {id};
}

enum CategoryType { income, expense }

@DataClassName('Category')
class Categories extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get name => text().withLength(min: 1, max: 50)();
  TextColumn get type => textEnum<CategoryType>()();
  TextColumn get icon => text().nullable()();
  IntColumn get iconColor => integer().nullable()();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  // DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

enum TransactionType { income, expense, transfer, adjustment }

@DataClassName('TransactionEntry')
@TableIndex(name: 'idx_entries_wallet_date', columns: {#walletId, #date})
@TableIndex(name: 'idx_entries_transfer', columns: {#transferId})
class TransactionEntries extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get walletId => text().references(Wallets, #id)();
  TextColumn get categoryId => text().nullable().references(Categories, #id)();
  TextColumn get transferId =>
      text().nullable()(); // transfer target uid wallet

  TextColumn get title => text().withLength(min: 1, max: 100)();
  TextColumn get note => text().nullable()();
  TextColumn get type => textEnum<TransactionType>()();
  IntColumn get amount => integer()(); // total bertanda: income +, expense -

  DateTimeColumn get date => dateTime()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  // DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'idx_items_entry', columns: {#entryId})
class TransactionItems extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get entryId =>
      text().references(TransactionEntries, #id, onDelete: KeyAction.cascade)();

  TextColumn get name => text().withLength(min: 1, max: 50)();
  IntColumn get qty => integer().withDefault(const Constant(1))();
  IntColumn get price => integer()(); // harga per pcs, dalam satuan terkecil

  @override
  Set<Column> get primaryKey => {id};
}
