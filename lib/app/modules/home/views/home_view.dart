import 'package:arus/app/core/themes/app_colors.dart';
import 'package:arus/app/core/widgets/app_snackbar.dart';
import 'package:arus/app/data/database.dart';
import 'package:arus/app/data/repos/transaction_repo.dart';
import 'package:arus/app/modules/funds/views/funds_view.dart';
import 'package:arus/app/modules/history/views/history_view.dart';
import 'package:arus/app/routes/app_pages.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:intl/intl.dart';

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

// ---------- Label & ikon per jenis transaksi ----------
// (Nanti pindahkan ke core/extensions, History juga akan memakainya.)

extension TransactionTypeX on TransactionType {
  String get label => switch (this) {
    TransactionType.income => 'Pemasukan',
    TransactionType.expense => 'Pengeluaran',
    TransactionType.transfer => 'Transfer',
    TransactionType.adjustment => 'Penyesuaian',
  };

  IconData get icon => switch (this) {
    TransactionType.income => Icons.arrow_downward_rounded,
    TransactionType.expense => Icons.arrow_upward_rounded,
    TransactionType.transfer => Icons.swap_horiz_rounded,
    TransactionType.adjustment => Icons.tune_rounded,
  };
}

// ---------- View ----------

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Arus'), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96), // ruang untuk FAB
        children: [
          _balanceCard(context),
          const SizedBox(height: 24),
          _sectionTitle(context, 'Ringkasan ${_monthLabel(DateTime.now())}'),
          const SizedBox(height: 8),
          _monthStats(context),
          const SizedBox(height: 24),
          _recentHeader(context),
          const SizedBox(height: 8),
          _recentList(context),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _onAddPressed(context),
        icon: const Icon(Icons.add),
        label: const Text('Transaksi'),
      ),
    );
  }

  // ----- Kartu total saldo -----

  Widget _balanceCard(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: colors.balanceGradient,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total saldo',
            style: theme.textTheme.labelLarge?.copyWith(
              color: colors.onGradientMuted,
            ),
          ),
          const SizedBox(height: 4),
          Obx(
            () => Text(
              _rupiah(controller.totalBalance.value),
              style: theme.textTheme.headlineMedium?.copyWith(
                color: colors.onGradient,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Obx(
            () => Text(
              '${controller.walletCount.value} wallet aktif',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onGradientMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ----- Pemasukan & pengeluaran bulan ini -----

  Widget _monthStats(BuildContext context) {
    final colors = context.appColors;

    return Row(
      children: [
        Expanded(
          child: Obx(
            () => _statCard(
              context,
              label: 'Pemasukan',
              value: controller.monthIncome.value,
              icon: Icons.arrow_downward_rounded,
              color: colors.income,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Obx(
            () => _statCard(
              context,
              label: 'Pengeluaran',
              value: controller.monthExpense.value,
              icon: Icons.arrow_upward_rounded,
              color: colors.expense,
            ),
          ),
        ),
      ],
    );
  }

  Widget _statCard(
    BuildContext context, {
    required String label,
    required int value,
    required IconData icon,
    required Color color,
  }) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: color.withValues(alpha: 0.15),
                  foregroundColor: color,
                  child: Icon(icon, size: 16),
                ),
                const SizedBox(width: 8),
                Text(label, style: theme.textTheme.labelLarge),
              ],
            ),
            const SizedBox(height: 10),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                _rupiah(value),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ----- Transaksi terbaru -----

  Widget _recentHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _sectionTitle(context, 'Transaksi terbaru'),
        TextButton(
          onPressed: () => controller.changePageIndex(2), // tab History
          child: const Text('Lihat semua'),
        ),
      ],
    );
  }

  Widget _recentList(BuildContext context) => Obx(() {
    final items = controller.recent;
    if (items.isEmpty) return _empty(context);

    return Column(
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _txTile(context, item),
          ),
      ],
    );
  });

  Widget _empty(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 64,
            color: theme.colorScheme.outline,
          ),
          const SizedBox(height: 12),
          const Text('Belum ada transaksi'),
          const SizedBox(height: 4),
          Text(
            'Tekan tombol Transaksi untuk mencatat yang pertama',
            style: theme.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _txTile(BuildContext context, RecentTransaction item) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final entry = item.entry;

    final accent = switch (entry.type) {
      TransactionType.income => colors.income,
      TransactionType.expense => colors.expense,
      TransactionType.transfer => colors.transfer,
      TransactionType.adjustment => colors.warning,
    };
    final amountColor = entry.type == TransactionType.transfer
        ? scheme.onSurface
        : colors.forAmount(entry.amount);
    final sign = entry.amount > 0
        ? '+'
        : entry.amount < 0
        ? '-'
        : '';

    final subtitle = [
      if (item.category != null) item.category!.name,
      item.wallet.name,
      _dateLabel(entry.date),
    ].join(' · ');

    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: accent.withValues(alpha: 0.15),
          foregroundColor: accent,
          child: Icon(entry.type.icon),
        ),
        title: Text(entry.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: Text(
          '$sign${_rupiah(entry.amount.abs())}',
          style: TextStyle(fontWeight: FontWeight.w600, color: amountColor),
        ),
      ),
    );
  }

  // ----- Tombol tambah transaksi -----

  void _onAddPressed(BuildContext context) {
    // Transaksi harus punya wallet, jadi arahkan user membuatnya dulu.
    if (controller.walletCount.value == 0) {
      AppSnackbar.error(
        'Buat wallet dulu di tab Funds sebelum mencatat transaksi.',
        title: 'Belum ada wallet',
      );
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final type in const [
              TransactionType.expense,
              TransactionType.income,
              TransactionType.transfer,
            ])
              ListTile(
                leading: Icon(type.icon),
                title: Text(type.label),
                onTap: () {
                  Navigator.pop(sheetContext);
                  // Halaman ini dibuat berikutnya (get create page:add_transaction)
                  Get.toNamed(Routes.ADD_TRANSACTION, arguments: type);
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String text) => Text(
    text,
    style: Theme.of(context).textTheme.titleMedium
        ?.copyWith(fontWeight: FontWeight.bold),
  );
}

// ---------- Helpers ----------

final _rupiahFmt = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 0,
);
String _rupiah(int value) => _rupiahFmt.format(value);

const _monthsFull = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

const _monthsShort = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

String _monthLabel(DateTime d) => '${_monthsFull[d.month - 1]} ${d.year}';

String _dateLabel(DateTime d) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(d.year, d.month, d.day);
  final diff = today.difference(day).inDays;

  if (diff == 0) return 'Hari ini';
  if (diff == 1) return 'Kemarin';
  return '${d.day} ${_monthsShort[d.month - 1]}';
}
