import 'package:get/get.dart';

import '../controllers/edit_wallet_controller.dart';

class EditWalletBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<EditWalletController>(
      () => EditWalletController(),
    );
  }
}
