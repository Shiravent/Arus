import 'package:get/get.dart';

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
  ];
}
