import 'package:arus/app/data/database.dart';

class Transaction {
  const Transaction({required this.entry, required this.items});

  final TransactionEntry entry;
  final TransactionItem items;
}
