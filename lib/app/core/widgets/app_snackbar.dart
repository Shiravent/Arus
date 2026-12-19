import 'package:arus/app/core/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AppSnackbar {
  const AppSnackbar._();

  static void success(
    String message, {
    String title = 'Success',
    IconData icon = Icons.check_circle_outline_rounded,
  }) => _show(title, message, icon, isSuccess: true);

  static void error(
    String message, {
    String title = 'Error',
    IconData icon = Icons.error_outline_rounded,
  }) => _show(title, message, icon, isSuccess: false);

  static void _show(
    String title,
    String message,
    IconData icon, {
    required bool isSuccess,
  }) {
    final theme = Get.theme;
    final colors = theme.extension<AppColors>()!;

    final background = isSuccess ? colors.income : colors.expense;
    final foreground = theme.colorScheme.onPrimary; // teks terang di atas aksen

    Get.snackbar(
      title,
      message,
      icon: Icon(icon, color: foreground),
      backgroundColor: background,
      colorText: foreground, // berlaku untuk judul dan isi pesan
      margin: const EdgeInsets.all(16),
      borderRadius: 14,
      duration: const Duration(seconds: 3),
    );
  }
}
