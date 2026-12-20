import 'package:get/get.dart';

import '../modules/add-transaction/bindings/add_transaction_binding.dart';
import '../modules/add-transaction/views/add_transaction_view.dart';
import '../modules/add-wallet/bindings/add_wallet_binding.dart';
import '../modules/add-wallet/views/add_wallet_view.dart';
import '../modules/edit-wallet/bindings/edit_wallet_binding.dart';
import '../modules/edit-wallet/views/edit_wallet_view.dart';
import '../modules/funds/bindings/funds_binding.dart';
import '../modules/funds/views/funds_view.dart';
import '../modules/history/bindings/history_binding.dart';
import '../modules/history/views/history_view.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  // ignore: constant_identifier_names
  static const INITIAL = Routes.HOME;

  static final routes = [
    GetPage(
      name: _Paths.HOME,
      page: () => const MainPage(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: _Paths.FUNDS,
      page: () => const FundsView(),
      binding: FundsBinding(),
    ),
    GetPage(
      name: _Paths.HISTORY,
      page: () => const HistoryView(),
      binding: HistoryBinding(),
    ),
    GetPage(
      name: _Paths.ADD_WALLET,
      page: () => const AddWalletView(),
      binding: AddWalletBinding(),
    ),
    GetPage(
      name: _Paths.EDIT_WALLET,
      page: () => const EditWalletView(),
      binding: EditWalletBinding(),
    ),
    GetPage(
      name: _Paths.ADD_TRANSACTION,
      page: () => const AddTransactionView(),
      binding: AddTransactionBinding(),
    ),
  ];
}
