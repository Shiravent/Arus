import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import 'package:arus/app/data/database.dart';
import 'package:arus/app/data/repos/wallet_repo.dart';

import '../controllers/funds_controller.dart';

final _rupiahFmt = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 0,
);
String _rupiah(int value) => _rupiahFmt.format(value);

// ---------- Label & ikon per enum ----------

extension WalletTypeX on WalletType {
  String get label => switch (this) {
    WalletType.cash => 'Cash',
    WalletType.bank => 'Bank',
    WalletType.ewallet => 'E-wallet',
    WalletType.other => 'Lainnya',
  };

  IconData get icon => switch (this) {
    WalletType.cash => Icons.payments_rounded,
    WalletType.bank => Icons.account_balance_rounded,
    WalletType.ewallet => Icons.account_balance_wallet_rounded,
    WalletType.other => Icons.savings_rounded,
  };
}

extension WalletSortX on WalletSort {
  String get label => switch (this) {
    WalletSort.nameAsc => 'Nama (A–Z)',
    WalletSort.nameDesc => 'Nama (Z–A)',
    WalletSort.balanceDesc => 'Saldo terbesar',
    WalletSort.balanceAsc => 'Saldo terkecil',
    WalletSort.newest => 'Terbaru',
  };
}

// ---------- View ----------

class FundsView extends GetView<FundsController> {
  const FundsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _summary(context),
          _filters(),
          _sortMenu(),
          Expanded(child: _list(context)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('Wallet'),
      ),
    );
  }

  // ----- App bar: urutkan -----

  Widget _sortMenu() => Align(
    alignment: Alignment.centerRight,
    child: Obx(
      () => MenuAnchor(
        style: MenuStyle(
          alignment: Alignment.bottomLeft,
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadiusGeometry.circular(16),
              side: BorderSide(color: Colors.grey),
            ),
          ),
        ),
        alignmentOffset: Offset(-125, 0),
        consumeOutsideTap: true,
        animated: true,
        builder: (context, menu, _) => Transform.flip(
          flipX: true,
          child: IconButton(
            tooltip: 'Urutkan',
            icon: const Icon(Icons.sort),
            onPressed: () => menu.isOpen ? menu.close() : menu.open(),
          ),
        ),
        menuChildren: [
          for (final s in WalletSort.values)
            RadioMenuButton<WalletSort>(
              value: s,
              groupValue: controller.sort.value,
              onChanged: (v) {
                if (v != null) controller.setSort(v);
              },
              child: Text(s.label),
            ),
        ],
      ),
    ),
  );

  // ----- Ringkasan total saldo -----

  Widget _summary(BuildContext context) {
    final theme = Theme.of(context);
    return Obx(
      () => Container(
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        clipBehavior:
            Clip.antiAlias, // supaya ikon dekoratif terpotong di sudut
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.blue.shade600, Colors.blueGrey.shade900],
          ),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 12,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          children: [
            // dekorasi: ikon besar transparan di pojok kanan bawah
            const Positioned(
              right: -16,
              bottom: -16,
              child: Icon(
                Icons.account_balance_wallet_rounded,
                size: 110,
                color: Colors.white10,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    controller.showArchived.value
                        ? 'Total saldo (diarsipkan)'
                        : 'Total saldo',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _rupiah(controller.totalBalance),
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${controller.wallets.length} wallet',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ----- Filter: tipe wallet + diarsipkan -----

  Widget _filters() => SizedBox(
    height: 56,
    child: ShaderMask(
      shaderCallback: (rect) => const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Colors.transparent,
          Colors.black,
          Colors.black,
          Colors.transparent,
        ],
        stops: [0.0, 0.05, 0.9, 1.0], // lebar fade: 5% kiri & kanan
      ).createShader(rect),
      blendMode: BlendMode.dstIn,
      child: Obx(
        () => ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          children: [
            ChoiceChip(
              label: const Text('Semua'),
              showCheckmark: false,
              selected: controller.typeFilter.value == null,
              onSelected: (_) => controller.setTypeFilter(null),
            ),
            for (final t in WalletType.values) ...[
              const SizedBox(width: 8),
              ChoiceChip(
                avatar: Icon(t.icon, size: 18),
                label: Text(t.label),
                showCheckmark: false,
                selected: controller.typeFilter.value == t,
                onSelected: (_) => controller.setTypeFilter(t),
              ),
            ],
            const SizedBox(width: 16),
            FilterChip(
              avatar: const Icon(Icons.archive_outlined, size: 18),
              label: const Text('Diarsipkan'),
              selected: controller.showArchived.value,
              onSelected: controller.setShowArchived,
            ),
          ],
        ),
      ),
    ),
  );

  // ----- Daftar wallet -----

  Widget _list(BuildContext context) => Obx(() {
    if (controller.isLoading.value) {
      return const Center(child: CircularProgressIndicator());
    }

    final items = controller.wallets;
    if (items.isEmpty) return _empty(context);

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 88), // ruang untuk FAB
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (_, i) => _walletTile(context, items[i]),
    );
  });

  Widget _empty(BuildContext context) {
    final String message;
    var canAdd = false;

    if (controller.showArchived.value) {
      message = 'Tidak ada wallet yang diarsipkan';
    } else if (controller.typeFilter.value != null) {
      message = 'Tidak ada wallet dengan tipe ini';
    } else {
      message = 'Belum ada wallet';
      canAdd = true;
    }

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.account_balance_wallet_outlined,
            size: 64,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 12),
          Text(message),
          if (canAdd) ...[
            const SizedBox(height: 12),
            FilledButton.tonal(
              onPressed: () => _showAddSheet(context),
              child: const Text('Tambah wallet pertama'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _walletTile(BuildContext context, WalletWithBalance item) {
    final wallet = item.wallet;
    final scheme = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: scheme.primaryContainer,
          foregroundColor: scheme.onPrimaryContainer,
          child: Icon(wallet.type.icon),
        ),
        title: Text(wallet.name),
        subtitle: Text(wallet.type.label),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _rupiah(item.balance),
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: item.balance < 0 ? scheme.error : null,
              ),
            ),
            IconButton(
              tooltip: wallet.isArchived ? 'Pulihkan' : 'Arsipkan',
              icon: Icon(
                wallet.isArchived
                    ? Icons.unarchive_outlined
                    : Icons.archive_outlined,
              ),
              onPressed: () => {},
              // wallet.isArchived
              //     ? controller.restore(wallet.id)
              //     : _archive(context, item),
            ),
          ],
        ),
      ),
    );
  }

  // ----- Arsipkan (dengan konfirmasi kalau saldo masih ada) -----

  Future<void> _archive(BuildContext context, WalletWithBalance item) async {
    if (item.balance != 0) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('Arsipkan ${item.wallet.name}?'),
          content: Text(
            'Saldo wallet ini masih ${_rupiah(item.balance)} dan tidak akan '
            'dihitung di total saldo. Pindahkan dulu lewat transfer kalau '
            'uangnya masih dipakai.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Arsipkan'),
            ),
          ],
        ),
      );
      if (ok != true) return;
    }

    // await controller.archive(item.wallet.id);
    if (!context.mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${item.wallet.name} diarsipkan'),
          action: SnackBarAction(
            label: 'Urungkan',
            onPressed: () =>
                //  controller.restore(item.wallet.id)
                {},
          ),
        ),
      );
  }

  // ----- Tambah wallet -----

  Future<void> _showAddSheet(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _AddWalletSheet(controller: controller),
    );
  }
}

class _AddWalletSheet extends StatefulWidget {
  const _AddWalletSheet({required this.controller});

  final FundsController controller;

  @override
  State<_AddWalletSheet> createState() => _AddWalletSheetState();
}

class _AddWalletSheetState extends State<_AddWalletSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _balanceCtrl = TextEditingController();

  WalletType _type = WalletType.bank;
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _balanceCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      // await widget.controller.addWallet(
      //   name: _nameCtrl.text,
      //   type: _type,
      //   initialBalance: int.tryParse(_balanceCtrl.text) ?? 0,
      // );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal menyimpan: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 +
            MediaQuery.viewInsetsOf(context)
                .bottom, // naik saat keyboard muncul
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tambah wallet', style: theme.textTheme.titleLarge),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameCtrl,
              autofocus: true,
              maxLength: 50,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nama wallet',
                hintText: 'mis. BCA, GoPay, Dompet',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
            ),
            const SizedBox(height: 8),
            Text('Tipe', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final t in WalletType.values)
                  ChoiceChip(
                    avatar: Icon(t.icon, size: 18),
                    label: Text(t.label),
                    showCheckmark: false,
                    selected: _type == t,
                    onSelected: (_) => setState(() => _type = t),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _balanceCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Saldo awal',
                prefixText: 'Rp ',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _saving ? null : _submit,
                child: const Text('Simpan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
