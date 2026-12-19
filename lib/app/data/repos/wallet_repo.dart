import 'package:arus/app/data/database.dart';
import 'package:drift/drift.dart';

enum WalletSort { newest, nameAsc, nameDesc, balanceAsc, balanceDesc }

class WalletWithBalance {
  const WalletWithBalance({required this.wallet, required this.balance});

  final Wallet wallet;
  final int balance;
}

class WalletRepo {
  const WalletRepo({required this._db});

  final AppDatabase _db;

  // CREATE
  Future<void> createWallet(
    String name,
    WalletType type,
    String currency,
    int initialBalance,
  ) async {
    await _db
        .into(_db.wallets)
        .insert(
          WalletsCompanion.insert(
            name: name,
            type: type,
            currency: Value(currency),
            initialBalance: Value(initialBalance),
          ),
        );
  }

  // READ
  Stream<List<WalletWithBalance>> watchFunds() {
    final wallets = _db.wallets;
    final entries = _db.transactionEntries;
    final total = entries.amount.sum();

    final query =
        _db.select(wallets).join([
            leftOuterJoin(entries, entries.walletId.equalsExp(wallets.id)),
          ])
          ..addColumns([total])
          ..where(wallets.isArchived.equals(false))
          ..groupBy([wallets.id])
          ..orderBy([OrderingTerm.desc(wallets.name)]);

    return query.watch().map(
      (rows) => rows.map((row) {
        final wallet = row.readTable(wallets);
        return WalletWithBalance(
          wallet: wallet,
          balance: wallet.initialBalance + (row.read(total) ?? 0),
        );
      }).toList(),
    );
  }

  // UPDATE
  Future<void> updateWallet({
    required String uid,
    required String name,
    required WalletType type,
    required String currency,
    required int initialBalance,
  }) async {
    await (_db.update(_db.wallets)..where((w) => w.id.equals(uid))).write(
      WalletsCompanion(
        name: Value(name),
        type: Value(type),
        currency: Value(currency),
        initialBalance: Value(initialBalance),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  // DELETE (ARCHIVED)
  Future<bool> archiveWallet(String uid) async {
    final result =
        await (_db.update(_db.wallets)..where((tbl) => tbl.id.equals(uid)))
            .write(WalletsCompanion(isArchived: Value(true)));
    return result > 0;
  }

  Future<bool> undoDeleteWallet(String uid) async {
    final result =
        await (_db.update(_db.wallets)..where((tbl) => tbl.id.equals(uid)))
            .write(WalletsCompanion(isArchived: Value(false)));
    return result > 0;
  }
}
