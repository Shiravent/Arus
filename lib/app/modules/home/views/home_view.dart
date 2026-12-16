import 'package:arus/app/modules/funds/views/funds_view.dart';
import 'package:arus/app/modules/history/views/history_view.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../controllers/home_controller.dart';

class MainPage extends GetView<HomeController> {
  const MainPage({super.key});

  static const _pages = [HomeView(), FundsView(), HistoryView()]; // view pages
  static const _navTabs = [
    CupertinoIcons.home,
    Icons.account_balance_wallet_outlined,
    Icons.history_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Obx(
          () =>
              IndexedStack(index: controller.pageIndex.value, children: _pages),
        ),
      ),

      bottomNavigationBar: Obx(() => _bottomNav(_navTabs)),
    );
  }

  Widget _bottomNav(List<IconData> items) {
    // margin bottom nav
    final double x = 8;
    final double y = 8;

    final double radius = 25; // bottom nav radius

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: 70),
      child: Container(
        margin: EdgeInsets.fromLTRB(x, 0, x, y),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          color: Colors.blueGrey.shade900,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(
            items.length,
            (i) => _bottomNavItem(i, _navTabs[i]),
          ),
        ),
      ),
    );
  }

  Widget _bottomNavItem(int index, IconData icon) {
    final isActive = controller.pageIndex.value == index;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      transform: Matrix4.translationValues(0, isActive ? -5 : 0, 0),
      child: GestureDetector(
        onTap: () => controller.pageIndex.value = index,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: 52,
          child: Icon(icon, color: isActive ? Colors.blue : Colors.grey),
        ),
      ),
    );
  }
}

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(title: const Text('HomeView'), centerTitle: true),
      body: const Center(
        child: Text('HomeView is working', style: TextStyle(fontSize: 20)),
      ),
    );
  }
}
