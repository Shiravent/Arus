import 'dart:async';

import 'package:get/get.dart';

import 'package:arus/app/data/repos/transaction_repo.dart';
import 'package:arus/app/data/repos/wallet_repo.dart';

class HomeController extends GetxController {
  // Keduanya harus sudah didaftarkan di InitialBinding (Get.put).
  final WalletRepo _walletRepo = Get.find<WalletRepo>();
  final TransactionRepo _txRepo = Get.find<TransactionRepo>();

  // Navigasi bottom nav (dipakai MainPage)
  final pageIndex = 0.obs;
  void changePageIndex(int index) => pageIndex.value = index;

  // Data Home
  final totalBalance = 0.obs;
  final walletCount = 0.obs;
  final monthIncome = 0.obs;
  final monthExpense = 0.obs;
  final recent = <RecentTransaction>[].obs;

  final List<StreamSubscription<dynamic>> _subs = [];

  @override
  void onInit() {
    super.onInit();

    _subs.addAll([
      _walletRepo.watchFunds().listen((wallets) {
        walletCount.value = wallets.length;
        totalBalance.value = wallets.fold<int>(0, (sum, w) => sum + w.balance);
      }),
      _txRepo.watchMonthSummary(DateTime.now()).listen((summary) {
        monthIncome.value = summary.income;
        monthExpense.value = summary.expense;
      }),
      _txRepo.watchRecent(limit: 5).listen((items) {
        recent.assignAll(items);
      }),
    ]);
  }

  @override
  void onClose() {
    for (final sub in _subs) {
      sub.cancel();
    }
    super.onClose();
  }
}
