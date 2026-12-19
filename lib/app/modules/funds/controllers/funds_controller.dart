import 'dart:async';

import 'package:get/get.dart';

import 'package:arus/app/data/database.dart';
import 'package:arus/app/data/repos/wallet_repo.dart';

class FundsController extends GetxController {
  // WalletRepo harus sudah didaftarkan di InitialBinding (Get.put).
  final WalletRepo _repo = Get.find<WalletRepo>();

  StreamSubscription<List<WalletWithBalance>>? _sub;

  // Data mentah dari database (belum difilter/diurutkan).
  final _funds = <WalletWithBalance>[].obs;

  final isLoading = false.obs;
  final sort = WalletSort.nameAsc.obs;
  final typeFilter = Rxn<WalletType>(); // null = semua tipe

  /// Wallet yang tampil di UI: sudah difilter lalu diurutkan.
  /// Dibaca di dalam Obx, jadi otomatis rebuild saat salah satu state berubah.
  List<WalletWithBalance> get wallets {
    final type = typeFilter.value;

    final list = _funds
        .where((w) => type == null || w.wallet.type == type)
        .toList();

    switch (sort.value) {
      case WalletSort.nameAsc:
        list.sort(
          (a, b) => a.wallet.name.toLowerCase().compareTo(
            b.wallet.name.toLowerCase(),
          ),
        );
      case WalletSort.nameDesc:
        list.sort(
          (a, b) => b.wallet.name.toLowerCase().compareTo(
            a.wallet.name.toLowerCase(),
          ),
        );
      case WalletSort.balanceDesc:
        list.sort((a, b) => b.balance.compareTo(a.balance));
      case WalletSort.balanceAsc:
        list.sort((a, b) => a.balance.compareTo(b.balance));
      case WalletSort.newest:
        list.sort((a, b) => b.wallet.createdAt.compareTo(a.wallet.createdAt));
    }
    return list;
  }

  int get totalBalance => wallets.fold<int>(0, (sum, w) => sum + w.balance);

  @override
  void onInit() {
    super.onInit();
    _listen();
    // Ganti sumber data saat toggle "Diarsipkan" berubah.
    everAll([sort, typeFilter], (callback) => _listen());
  }

  void _listen() {
    _sub?.cancel();
    isLoading.value = true;

    _sub = _repo.watchFunds().listen(
      (data) {
        _funds.assignAll(data);
        isLoading.value = false;
      },
      onError: (Object e) {
        isLoading.value = false;
        Get.snackbar('Gagal memuat wallet', e.toString());
      },
    );
  }

  // ---------- UI actions ----------

  void setSort(WalletSort value) => sort.value = value;

  void setTypeFilter(WalletType? type) => typeFilter.value = type;

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }
}
