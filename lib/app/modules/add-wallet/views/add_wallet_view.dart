import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import 'package:arus/app/core/themes/app_colors.dart';
import 'package:arus/app/data/database.dart';
import 'package:arus/app/modules/funds/views/funds_view.dart' show WalletTypeX;

import '../controllers/add_wallet_controller.dart';

class AddWalletView extends GetView<AddWalletController> {
  const AddWalletView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah wallet'), centerTitle: true),

      body: Column(
        children: [
          Expanded(
            child: Form(
              key: controller.formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                children: [
                  _preview(context),
                  const SizedBox(height: 24),
                  _nameField(),
                  const SizedBox(height: 20),
                  _typeField(context),
                  const SizedBox(height: 20),
                  _balanceField(),
                  const SizedBox(height: 20),
                  _currencyField(),
                ],
              ),
            ),
          ),
          _saveBar(context),
        ],
      ),
    );
  }

  // ----- Preview kartu (update langsung saat user mengetik) -----

  Widget _preview(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return Obx(() {
      final type = controller.type.value;

      return ListenableBuilder(
        listenable: Listenable.merge([
          controller.nameController,
          controller.initialBalanceController,
        ]),
        builder: (context, child) {
          final name = controller.nameController.text.trim();

          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: colors.balanceGradient,
            ),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: colors.onGradient.withValues(alpha: 0.2),
                  foregroundColor: colors.onGradient,
                  child: Icon((type ?? WalletType.other).icon),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name.isEmpty ? 'Nama wallet' : name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: name.isEmpty
                              ? colors.onGradientMuted
                              : colors.onGradient,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        type?.label ?? 'Pilih tipe',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onGradientMuted,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _rupiah(controller.initialBalance),
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: colors.onGradient,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );
    });
  }

  // ----- Form fields -----

  Widget _nameField() => TextFormField(
    controller: controller.nameController,
    textCapitalization: TextCapitalization.words,
    textInputAction: TextInputAction.next,
    inputFormatters: [LengthLimitingTextInputFormatter(50)],
    decoration: const InputDecoration(
      labelText: 'Nama wallet',
      hintText: 'mis. BCA, GoPay, Dompet',
    ),
    validator: (v) =>
        (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
  );

  Widget _typeField(BuildContext context) {
    final theme = Theme.of(context);

    return FormField<WalletType>(
      validator: (_) =>
          controller.type.value == null ? 'Pilih tipe wallet' : null,
      builder: (state) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Tipe', style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          Obx(
            () => Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final t in WalletType.values)
                  ChoiceChip(
                    avatar: Icon(t.icon, size: 18),
                    label: Text(t.label),
                    showCheckmark: false,
                    selected: controller.type.value == t,
                    onSelected: (_) {
                      controller.type.value = t;
                      state.didChange(t); // hapus pesan error kalau ada
                    },
                  ),
              ],
            ),
          ),
          if (state.hasError)
            Padding(
              padding: const EdgeInsets.only(top: 8, left: 12),
              child: Text(
                state.errorText!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _balanceField() => TextFormField(
    controller: controller.initialBalanceController,
    keyboardType: TextInputType.number,
    textInputAction: TextInputAction.done,
    inputFormatters: [_ThousandsFormatter()],
    decoration: const InputDecoration(
      labelText: 'Saldo awal',
      prefixText: 'Rp ',
      helperText: 'Opsional. Kosongkan kalau mulai dari nol.',
    ),
  );

  Widget _currencyField() => TextFormField(
    controller: controller.currencyController,
    readOnly: true,
    decoration: const InputDecoration(
      labelText: 'Mata uang',
      suffixIcon: Icon(Icons.lock_outline_rounded),
      helperText: 'Multi-currency menyusul.',
    ),
  );

  // ----- Tombol simpan (menempel di bawah) -----

  Widget _saveBar(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: Obx(
          () => FilledButton(
            onPressed: controller.isLoading.value
                ? null
                : controller.createNewWallet,
            child: controller.isLoading.value
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  )
                : const Text('Simpan wallet'),
          ),
        ),
      ),
    ),
  );
}

// ---------- Helpers ----------

final _rupiahFmt = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 0,
);
String _rupiah(int value) => _rupiahFmt.format(value);

/// Memformat angka jadi 1.250.000 selama user mengetik.
class _ThousandsFormatter extends TextInputFormatter {
  final _fmt = NumberFormat.decimalPattern('id_ID');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');

    if (digits.isEmpty) {
      return const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
    }
    if (digits.length > 15) return oldValue; // cegah overflow int

    final text = _fmt.format(int.parse(digits));
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
