import 'package:drift/drift.dart';

// TODO: sesuaikan path import dengan struktur project lo
import 'package:arus/app/data/database.dart';

/// Ringkasan satu bulan. Keduanya positif (expense sudah dibalik tandanya).
class MonthSummary {
  const MonthSummary({required this.income, required this.expense});

  final int income;
  final int expense;
}

/// Transaksi beserta wallet dan kategorinya, siap ditampilkan di daftar.
class RecentTransaction {
  const RecentTransaction({
    required this.entry,
    required this.wallet,
    this.category,
  });

  final TransactionEntry entry;
  final Wallet wallet;
  final Category? category; // null untuk transfer / penyesuaian
}

/// Baru sisi baca (dipakai Home). Sisi tulis (buat transaksi + item,
/// transfer, edit, hapus) menyusul di file yang sama.
class TransactionRepo {
  TransactionRepo(this._db);

  final AppDatabase _db;

  /// Transaksi terbaru lintas wallet, urut dari yang paling baru.
  Stream<List<RecentTransaction>> watchRecent({int limit = 5}) {
    final e = _db.transactionEntries;
    final w = _db.wallets;
    final c = _db.categories;

    final query =
        _db.select(e).join([
            innerJoin(w, w.id.equalsExp(e.walletId)),
            leftOuterJoin(c, c.id.equalsExp(e.categoryId)),
          ])
          ..orderBy([OrderingTerm.desc(e.date), OrderingTerm.desc(e.createdAt)])
          ..limit(limit);

    return query.watch().map(
      (rows) => rows
          .map(
            (r) => RecentTransaction(
              entry: r.readTable(e),
              wallet: r.readTable(w),
              category: r.readTableOrNull(c),
            ),
          )
          .toList(),
    );
  }

  /// Total pemasukan dan pengeluaran pada bulan [month].
  /// Transfer dan penyesuaian saldo sengaja tidak dihitung.
  Stream<MonthSummary> watchMonthSummary(DateTime month) {
    final start = DateTime(month.year, month.month);
    final end = DateTime(month.year, month.month + 1);

    final e = _db.transactionEntries;
    final incomeSum = e.amount.sum(
      filter: e.type.equalsValue(TransactionType.income),
    );
    final expenseSum = e.amount.sum(
      filter: e.type.equalsValue(TransactionType.expense),
    );

    final query = _db.selectOnly(e)
      ..addColumns([incomeSum, expenseSum])
      ..where(
        e.date.isBiggerOrEqualValue(start) & e.date.isSmallerThanValue(end),
      );

    return query.watchSingle().map(
      (row) => MonthSummary(
        income: row.read(incomeSum) ?? 0,
        expense: -(row.read(expenseSum) ?? 0), // disimpan negatif
      ),
    );
  }
}
