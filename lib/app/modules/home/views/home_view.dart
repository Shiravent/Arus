import 'package:arus/app/modules/funds/views/funds_view.dart';
import 'package:arus/app/modules/history/views/history_view.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../controllers/home_controller.dart';

class MainPage extends GetView<HomeController> {
  const MainPage({super.key});

  static const _pages = [HomeView(), FundsView(), HistoryView()]; // view pages

  // margin bottom nav
  final double _x = 8;
  final double _y = 8;

  final double _radius = 17.5; // bottom nav radius

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: PageView(
          controller: controller.pageController,
          onPageChanged: (i) => controller.pageIndex.value = i,
          // padEnds: true,
          children: _pages,
        ),
      ),

      bottomNavigationBar: Obx(
        () => ConstrainedBox(
          constraints: BoxConstraints(minHeight: 70),
          child: Container(
            margin: EdgeInsets.fromLTRB(_x, 0, _x, _y),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(_radius),
              color: Colors.blueGrey.shade900,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _bottomNavItem(0, CupertinoIcons.home),
                _bottomNavItem(1, Icons.account_balance_wallet_outlined),
                _bottomNavItem(2, Icons.history_rounded),
              ],
            ),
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
        onTap: () => controller.changePageIndex(index),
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
