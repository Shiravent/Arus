import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../controllers/funds_controller.dart';

class FundsView extends GetView<FundsController> {
  const FundsView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('FundsView'),
        centerTitle: true,
      ),
      body: const Center(
        child: Text(
          'FundsView is working',
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
