import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../engine/ledger.dart';
import '../../models/models.dart';
import '../../providers.dart';
import '../../widgets/common.dart';

class BalanceTab extends ConsumerWidget {
  const BalanceTab({super.key, required this.ledger});
  final GroupLedger ledger;

  Future<void> _markPaid(
    BuildContext context,
    WidgetRef ref,
    Transfer t,
  ) async {
    final payment = Payment(
      id: newId(),
      groupId: ledger.group.id,
      fromId: t.fromId,
      toId: t.toId,
      amount: t.amount,
      date: DateTime.now(),
    );
    await mutate(ref, ledger.group.id, (r) => r.savePayment(payment));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            '${ledger.nameOf(t.fromId)} → '
            '${ledger.nameOf(t.toId)} ${rupiah(t.amount)} dicatat lunas',
          ),
          action: SnackBarAction(
            label: 'Urungkan',
            onPressed: () => mutate(
              ref,
              ledger.group.id,
              (r) => r.deletePayment(payment.id),
            ),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    return Builder(
      builder: (context) {
        return CustomScrollView(
          key: const PageStorageKey('balance'),
          slivers: [
            SliverOverlapInjector(
              handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
              sliver: SliverList.list(
                children: [
                  SectionTitle(
                    'Siapa transfer ke siapa',
                    trailing: ledger.transfers.isEmpty
                        ? null
                        : Text(
                            '${ledger.transfers.length} transfer',
                            style: context.text.labelLarge?.copyWith(
                              color: p.muted,
                            ),
                          ),
                  ),
                  if (ledger.transfers.isEmpty)
                    _AllSettled(empty: ledger.isEmpty)
                  else
                    for (final t in ledger.transfers) ...[
                      _TransferCard(
                        ledger: ledger,
                        transfer: t,
                        onPaid: () => _markPaid(context, ref, t),
                      ),
                      const SizedBox(height: 10),
                    ],
                  if (ledger.transfers.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 2, 4, 0),
                      child: Text(
                        'Sudah dihitung supaya jumlah transfernya paling sedikit.',
                        style: context.text.bodySmall?.copyWith(color: p.muted),
                      ),
                    ),
                  const SectionTitle('Saldo tiap orang'),
                  _BalanceList(ledger: ledger),
                  if (ledger.byCategory.isNotEmpty) ...[
                    const SectionTitle('Habis buat apa'),
                    _CategoryBreakdown(ledger: ledger),
                  ],
                  const SizedBox(height: 20),
                  OutlinedButton.icon(
                    onPressed: () => showPaymentSheet(context, ledger),
                    icon: const Icon(Icons.swap_horiz_rounded),
                    label: const Text('Catat pembayaran lain'),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _AllSettled extends StatelessWidget {
  const _AllSettled({required this.empty});
  final bool empty;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: p.positive.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Text(empty ? '🌱' : '🎉', style: const TextStyle(fontSize: 32)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  empty ? 'Belum ada utang' : 'Semua lunas!',
                  style: context.text.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  empty
                      ? 'Saldo muncul setelah ada pengeluaran.'
                      : 'Nggak ada yang perlu transfer lagi.',
                  style: context.text.bodySmall?.copyWith(color: p.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TransferCard extends StatelessWidget {
  const _TransferCard({
    required this.ledger,
    required this.transfer,
    required this.onPaid,
  });
  final GroupLedger ledger;
  final Transfer transfer;
  final VoidCallback onPaid;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final from = ledger.member(transfer.fromId);
    final to = ledger.member(transfer.toId);
    Widget person(Member? m) => Expanded(
      child: Column(
        children: [
          MemberAvatar(member: m, size: 40),
          const SizedBox(height: 6),
          Text(
            m?.name ?? '?',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.labelLarge,
          ),
        ],
      ),
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
        child: Column(
          children: [
            Row(
              children: [
                person(from),
                Column(
                  children: [
                    Text(
                      rupiah(transfer.amount),
                      style: context.text.titleMedium?.copyWith(
                        fontFeatures: AppTheme.tabular,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(width: 40, height: 2, color: p.accent),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 18,
                          color: p.accent,
                        ),
                      ],
                    ),
                  ],
                ),
                person(to),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonalIcon(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                onPressed: onPaid,
                icon: const Icon(Icons.check_rounded, size: 18),
                label: const Text('Tandai lunas'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BalanceList extends StatelessWidget {
  const _BalanceList({required this.ledger});
  final GroupLedger ledger;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final maxAbs = ledger.balances.values.fold<int>(
      0,
      (a, b) => b.abs() > a ? b.abs() : a,
    );
    return Card(
      child: Column(
        children: [
          for (var i = 0; i < ledger.members.length; i++) ...[
            if (i > 0) const Divider(indent: 64),
            Builder(
              builder: (context) {
                final m = ledger.members[i];
                final bal = ledger.balanceOf(m.id);
                final frac = maxAbs == 0 ? 0.0 : bal.abs() / maxAbs;
                return Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                  child: Row(
                    children: [
                      MemberAvatar(member: m),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    m.name,
                                    style: context.text.titleSmall,
                                  ),
                                ),
                                SignedAmount(bal),
                              ],
                            ),
                            const SizedBox(height: 6),
                            _DivergingBar(fraction: frac, positive: bal >= 0),
                            const SizedBox(height: 6),
                            Text(
                              'Bayar ${rupiah(ledger.paidBy(m.id))} · '
                              'Bagian ${rupiah(ledger.consumedBy(m.id))}',
                              style: context.text.bodySmall?.copyWith(
                                color: p.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

/// Batang dari tengah: ke kanan hijau (akan menerima), ke kiri merah
/// (masih harus bayar).
class _DivergingBar extends StatelessWidget {
  const _DivergingBar({required this.fraction, required this.positive});
  final double fraction;
  final bool positive;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final track = context.colors.surfaceContainerHigh;
    Widget half(bool active, Alignment align) => Expanded(
      child: Container(
        height: 6,
        decoration: BoxDecoration(
          color: track,
          borderRadius: BorderRadius.circular(3),
        ),
        alignment: align,
        child: active
            ? FractionallySizedBox(
                widthFactor: fraction.clamp(0.0, 1.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: positive ? p.positive : p.negative,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              )
            : null,
      ),
    );
    return Row(
      children: [
        half(!positive, Alignment.centerRight),
        Container(width: 2, height: 10, color: context.colors.outline),
        half(positive, Alignment.centerLeft),
      ],
    );
  }
}

class _CategoryBreakdown extends StatelessWidget {
  const _CategoryBreakdown({required this.ledger});
  final GroupLedger ledger;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final cats = ledger.byCategory;
    final total = ledger.totalSpent;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                height: 12,
                child: Row(
                  children: [
                    for (var i = 0; i < cats.length; i++)
                      Expanded(
                        flex: (cats[i].$2 * 1000 ~/ total).clamp(1, 1000),
                        child: Container(
                          margin: EdgeInsets.only(
                            right: i == cats.length - 1 ? 0 : 2,
                          ),
                          color: cats[i].$1.color,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            for (final (cat, amount) in cats)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Icon(cat.icon, size: 18, color: cat.color),
                    const SizedBox(width: 10),
                    Expanded(child: Text(cat.label)),
                    Text(
                      '${(amount * 100 / total).round()}%',
                      style: context.text.labelLarge?.copyWith(color: p.muted),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 110,
                      child: Text(
                        rupiah(amount),
                        textAlign: TextAlign.right,
                        style: context.text.labelLarge,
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
}

/// Lembar untuk mencatat pembayaran bebas antar-anggota.
Future<void> showPaymentSheet(BuildContext context, GroupLedger ledger) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => _PaymentSheet(ledger: ledger),
  );
}

class _PaymentSheet extends ConsumerStatefulWidget {
  const _PaymentSheet({required this.ledger});
  final GroupLedger ledger;

  @override
  ConsumerState<_PaymentSheet> createState() => _PaymentSheetState();
}

class _PaymentSheetState extends ConsumerState<_PaymentSheet> {
  late String _from = widget.ledger.members.first.id;
  late String _to = widget.ledger.members[1].id;
  final _amount = TextEditingController();

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final amount = parseRupiah(_amount.text) ?? 0;
    if (amount <= 0) {
      toast(context, 'Isi nominalnya dulu');
      return;
    }
    if (_from == _to) {
      toast(context, 'Pengirim dan penerima harus beda orang');
      return;
    }
    final l = widget.ledger;
    await mutate(
      ref,
      l.group.id,
      (r) => r.savePayment(
        Payment(
          id: newId(),
          groupId: l.group.id,
          fromId: _from,
          toId: _to,
          amount: amount,
          date: DateTime.now(),
        ),
      ),
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final members = widget.ledger.members;
    DropdownButtonFormField<String> picker(
      String label,
      String value,
      ValueChanged<String> onChanged,
    ) => DropdownButtonFormField<String>(
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final m in members)
          DropdownMenuItem(
            value: m.id,
            child: Row(
              children: [
                MemberAvatar(member: m, size: 24),
                const SizedBox(width: 10),
                Text(m.name),
              ],
            ),
          ),
      ],
      onChanged: (v) => setState(() => onChanged(v!)),
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Catat pembayaran', style: context.text.titleLarge),
          const SizedBox(height: 16),
          picker('Dari', _from, (v) => _from = v),
          const SizedBox(height: 12),
          picker('Ke', _to, (v) => _to = v),
          const SizedBox(height: 12),
          TextField(
            controller: _amount,
            keyboardType: TextInputType.number,
            inputFormatters: [ThousandsInputFormatter()],
            decoration: const InputDecoration(
              labelText: 'Nominal',
              prefixText: 'Rp ',
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton(onPressed: _save, child: const Text('Simpan')),
          ),
        ],
      ),
    );
  }
}
