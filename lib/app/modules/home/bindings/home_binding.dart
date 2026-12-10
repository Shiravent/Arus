import 'package:arus/app/modules/funds/controllers/funds_controller.dart';
import 'package:arus/app/modules/history/controllers/history_controller.dart';
import 'package:get/get.dart';

import '../controllers/home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(() => HomeController());
    Get.lazyPut<FundsController>(() => FundsController());
    Get.lazyPut<HistoryController>(() => HistoryController());
  }
}
