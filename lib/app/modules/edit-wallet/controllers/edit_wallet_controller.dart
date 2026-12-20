import 'package:arus/app/core/widgets/app_snackbar.dart';
import 'package:arus/app/data/database.dart';
import 'package:arus/app/data/repos/wallet_repo.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class EditWalletController extends GetxController {
  final WalletRepo _repo = Get.find<WalletRepo>();
  late String uid;
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final initialBalanceController = TextEditingController();
  final currencyController = TextEditingController(text: 'IDR');
  final Rxn<WalletType> type = Rxn<WalletType>();

  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();

    final WalletWithBalance args = Get.arguments;
    final wallet = args.wallet;
    uid = wallet.id;
    nameController.text = wallet.name;
    currencyController.text = wallet.currency;
    type.value = wallet.type;
    initialBalanceController.text = NumberFormat.currency(
      locale: 'id_ID',
      symbol: '',
    ).format(args.balance);
  }

  /// Saldo awal dalam satuan terkecil. Titik pemisah ribuan dibuang dulu.
  int get initialBalance =>
      int.tryParse(
        initialBalanceController.text.replaceAll(RegExp(r'\D'), ''),
      ) ??
      0;

  Future<void> updateWallet() async {
    if (isLoading.value) return;
    if (!formKey.currentState!.validate()) return;

    FocusManager.instance.primaryFocus?.unfocus();
    isLoading.value = true;

    final name = nameController.text.trim();
    final currency = currencyController.text.trim();

    try {
      await _repo.updateWallet(
        uid: uid,
        name: name,
        type: type.value ?? WalletType.other,
        initialBalance: initialBalance,
        currency: currency,
      );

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
