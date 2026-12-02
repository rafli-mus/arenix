import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../engine/ledger.dart';
import '../../models/models.dart';
import '../../providers.dart';
import '../../widgets/common.dart';
import '../expense/expense_detail_sheet.dart';
import '../expense/expense_form_screen.dart';
import 'balance_tab.dart';
import 'group_form_screen.dart';
import 'share_text.dart';

class GroupScreen extends ConsumerWidget {
  const GroupScreen({super.key, required this.groupId});
  final String groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(groupProvider(groupId));
    return async.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('Gagal memuat: $e')),
      ),
      data: (ledger) => _GroupView(ledger: ledger),
    );
  }
}

class _GroupView extends ConsumerWidget {
  const _GroupView({required this.ledger});
  final GroupLedger ledger;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final ok = await confirm(
      context,
      title: 'Hapus grup?',
      message:
          '"${ledger.group.name}" beserta semua catatannya akan dihapus permanen.',
      ok: 'Hapus',
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    Navigator.of(context).pop();
    await mutate(ref, null, (r) => r.deleteGroup(ledger.group.id));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final g = ledger.group;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 0,
          title: Row(
            children: [
              EmojiTile(g.emoji, size: 36, color: context.palette.card),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  g.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'Salin ringkasan',
              icon: const Icon(Icons.ios_share_rounded),
              onPressed: () async {
                await Clipboard.setData(
                  ClipboardData(text: buildShareText(ledger)),
                );
                if (context.mounted) {
                  toast(context, 'Ringkasan disalin, tinggal tempel di chat');
                }
              },
            ),
            PopupMenuButton<String>(
              onSelected: (v) {
                if (v == 'edit') {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => GroupFormScreen(ledger: ledger),
                    ),
                  );
                } else if (v == 'delete') {
                  _delete(context, ref);
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'edit',
                  child: Text('Ubah grup & anggota'),
                ),
                PopupMenuItem(value: 'delete', child: Text('Hapus grup')),
              ],
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ExpenseFormScreen(ledger: ledger),
            ),
          ),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Catat'),
        ),
        body: NestedScrollView(
          headerSliverBuilder: (context, _) => [
            SliverToBoxAdapter(child: _Hero(ledger: ledger)),
            SliverOverlapAbsorber(
              handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
              sliver: SliverPersistentHeader(
                pinned: true,
                delegate: _TabBarDelegate(
                  color: Theme.of(context).scaffoldBackgroundColor,
                ),
              ),
            ),
          ],
          body: TabBarView(
            children: [
              _HistoryTab(ledger: ledger),
              BalanceTab(ledger: ledger),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  _TabBarDelegate({required this.color});
  final Color color;

  @override
  double get minExtent => 48;
  @override
  double get maxExtent => 48;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) {
    return Container(
      color: color,
      height: maxExtent,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: const TabBar(
        tabs: [
          Tab(text: 'Riwayat'),
          Tab(text: 'Saldo'),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(_TabBarDelegate old) => old.color != color;
}

class _Hero extends StatelessWidget {
  const _Hero({required this.ledger});
  final GroupLedger ledger;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final muted = p.onHero.withValues(alpha: 0.65);
    final n = ledger.members.length;
    final status = ledger.isEmpty
        ? 'Belum ada catatan. Tekan "Catat" untuk mulai.'
        : ledger.isSettled
        ? 'Semua sudah lunas 🎉'
        : '${rupiah(ledger.outstanding)} belum beres · '
              '${ledger.transfers.length} transfer lagi';
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
        decoration: BoxDecoration(
          color: p.hero,
          borderRadius: BorderRadius.circular(26),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Total pengeluaran',
                    style: context.text.labelLarge?.copyWith(color: muted),
                  ),
                ),
                AvatarStack(members: ledger.members, size: 28, border: p.hero),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              rupiah(ledger.totalSpent),
              style: context.text.displaySmall?.copyWith(color: p.onHero),
            ),
            const SizedBox(height: 4),
            Text(
              '≈ ${rupiah(n == 0 ? 0 : ledger.totalSpent ~/ n)} per orang · '
              '${ledger.expenses.length} catatan',
              style: context.text.bodySmall?.copyWith(color: muted),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: ledger.isSettled && !ledger.isEmpty
                    ? AppColors.greenBright.withValues(alpha: 0.18)
                    : p.accent.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                status,
                style: context.text.labelLarge?.copyWith(color: p.onHero),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryTab extends ConsumerWidget {
  const _HistoryTab({required this.ledger});
  final GroupLedger ledger;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ledger.activities;
    return Builder(
      builder: (context) {
        final slivers = <Widget>[
          SliverOverlapInjector(
            handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
          ),
        ];
        if (items.isEmpty) {
          slivers.add(
            const SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                emoji: '🧾',
                title: 'Masih kosong',
                message:
                    'Catat pengeluaran pertama: siapa yang bayar, berapa, '
                    'dan dibagi ke siapa saja.',
              ),
            ),
          );
        } else {
          final days = <DateTime, List<Activity>>{};
          for (final a in items) {
            final d = DateTime(a.date.year, a.date.month, a.date.day);
            days.putIfAbsent(d, () => []).add(a);
          }
          slivers.add(
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
              sliver: SliverList.list(
                children: [
                  for (final entry in days.entries) ...[
                    _DayHeader(day: entry.key, items: entry.value),
                    Card(
                      child: Column(
                        children: [
                          for (var i = 0; i < entry.value.length; i++) ...[
                            if (i > 0) const Divider(indent: 72),
                            _ActivityTile(
                              ledger: ledger,
                              activity: entry.value[i],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }
        return CustomScrollView(
          key: const PageStorageKey('history'),
          slivers: slivers,
        );
      },
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.day, required this.items});
  final DateTime day;
  final List<Activity> items;

  @override
  Widget build(BuildContext context) {
    final rel = relativeDay(day);
    final label = rel == 'Hari ini' || rel == 'Kemarin'
        ? rel
        : dateWeekday(day);
    final spent = items.whereType<ExpenseActivity>().fold(
      0,
      (a, e) => a + e.amount,
    );
    final style = context.text.labelLarge?.copyWith(
      color: context.palette.muted,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          if (spent > 0) Text(rupiah(spent), style: style),
        ],
      ),
    );
  }
}

class _ActivityTile extends ConsumerWidget {
  const _ActivityTile({required this.ledger, required this.activity});
  final GroupLedger ledger;
  final Activity activity;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    switch (activity) {
      case ExpenseActivity(:final expense):
        final n = expense.shares.length;
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 4,
          ),
          leading: CategoryIcon(category: expense.category),
          title: Text(
            expense.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            '${ledger.nameOf(expense.payerId)} bayar · '
            '${n == ledger.members.length ? 'semua' : '$n orang'}',
            style: TextStyle(color: p.muted),
          ),
          trailing: Text(
            rupiah(expense.amount),
            style: context.text.titleSmall?.copyWith(
              fontFeatures: AppTheme.tabular,
            ),
          ),
          onTap: () => showExpenseDetail(context, ledger, expense),
        );
      case PaymentActivity(:final payment):
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 4,
          ),
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: p.positive.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(Icons.swap_horiz_rounded, color: p.positive),
          ),
          title: Text(
            '${ledger.nameOf(payment.fromId)} → ${ledger.nameOf(payment.toId)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text('Pelunasan', style: TextStyle(color: p.muted)),
          trailing: Text(
            rupiah(payment.amount),
            style: context.text.titleSmall?.copyWith(
              color: p.positive,
              fontFeatures: AppTheme.tabular,
            ),
          ),
          onTap: () => _paymentActions(context, ref, payment),
        );
    }
  }

  Future<void> _paymentActions(
    BuildContext context,
    WidgetRef ref,
    Payment payment,
  ) async {
    final ok = await confirm(
      context,
      title: 'Batalkan pelunasan?',
      message:
          '${ledger.nameOf(payment.fromId)} → '
          '${ledger.nameOf(payment.toId)} ${rupiah(payment.amount)} '
          'pada ${dateMedium(payment.date)} akan dihapus dari catatan.',
      ok: 'Hapus',
      destructive: true,
    );
    if (!ok) return;
    await mutate(ref, ledger.group.id, (r) => r.deletePayment(payment.id));
  }
}
