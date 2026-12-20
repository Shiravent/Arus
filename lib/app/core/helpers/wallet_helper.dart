import 'package:arus/app/data/database.dart';
import 'package:arus/app/data/repos/wallet_repo.dart';
import 'package:flutter/material.dart';

extension WalletTypeX on WalletType {
  String get label => switch (this) {
    WalletType.cash => 'Cash',
    WalletType.bank => 'Bank',
    WalletType.ewallet => 'E-wallet',
    WalletType.other => 'Lainnya',
  };

  IconData get icon => switch (this) {
    WalletType.cash => Icons.payments_rounded,
    WalletType.bank => Icons.account_balance_rounded,
    WalletType.ewallet => Icons.account_balance_wallet_rounded,
    WalletType.other => Icons.savings_rounded,
  };
}

extension WalletSortX on WalletSort {
  String get label => switch (this) {
    WalletSort.nameAsc => 'Nama (A–Z)',
    WalletSort.nameDesc => 'Nama (Z–A)',
    WalletSort.balanceDesc => 'Saldo terbesar',
    WalletSort.balanceAsc => 'Saldo terkecil',
    WalletSort.newest => 'Terbaru',
  };
}
