import 'package:arus/app/core/themes/app_theme.dart';
import 'package:arus/app/data/database.dart';
import 'package:arus/app/data/repos/transaction_repo.dart';
import 'package:arus/app/data/repos/wallet_repo.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';

import 'app/routes/app_pages.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final db = AppDatabase();

  // inject repo
  Get.put<WalletRepo>(WalletRepo(db: db));
  Get.put<TransactionRepo>(TransactionRepo(db));

  runApp(
    GetMaterialApp(
      title: "Application",
      initialRoute: AppPages.INITIAL,
      getPages: AppPages.routes,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.light,
    ),
  );
}
