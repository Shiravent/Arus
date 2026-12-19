import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:arus/app/core/widgets/app_snackbar.dart';
import 'package:arus/app/data/database.dart';
import 'package:arus/app/data/repos/wallet_repo.dart';

class AddWalletController extends GetxController {
  // WalletRepo harus sudah didaftarkan di InitialBinding (Get.put).
  final WalletRepo _repo = Get.find<WalletRepo>();

  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final initialBalanceController = TextEditingController();
  final currencyController = TextEditingController(text: 'IDR');
  final Rxn<WalletType> type = Rxn<WalletType>();

  final isLoading = false.obs;

  /// Saldo awal dalam satuan terkecil. Titik pemisah ribuan dibuang dulu.
  int get initialBalance =>
      int.tryParse(
        initialBalanceController.text.replaceAll(RegExp(r'\D'), ''),
      ) ??
      0;

  Future<void> createNewWallet() async {
    if (isLoading.value) return;
    if (!formKey.currentState!.validate()) return;

    FocusManager.instance.primaryFocus?.unfocus();
    isLoading.value = true;

    final name = nameController.text.trim();

    try {
      // await _repo.create(
      //   name: name,
      //   type: type.value!, // aman: sudah divalidasi di form
      //   currency: currencyController.text,
      //   initialBalance: initialBalance,
      // );

      Get.back();
      AppSnackbar.success('Wallet "$name" berhasil dibuat');
    } catch (e) {
      AppSnackbar.error('Gagal membuat wallet: $e');
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    initialBalanceController.dispose();
    currencyController.dispose();
    super.onClose();
  }
}
