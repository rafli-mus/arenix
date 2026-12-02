import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../engine/ledger.dart';
import '../../models/models.dart';
import '../../providers.dart';
import '../../widgets/common.dart';
import 'expense_form_screen.dart';

Future<void> showExpenseDetail(
  BuildContext context,
  GroupLedger ledger,
  Expense expense,
) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => _ExpenseDetail(ledger: ledger, expense: expense),
  );
}

class _ExpenseDetail extends ConsumerWidget {
  const _ExpenseDetail({required this.ledger, required this.expense});
  final GroupLedger ledger;
  final Expense expense;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final e = expense;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.65,
      maxChildSize: 0.92,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Row(
            children: [
              CategoryIcon(category: e.category, size: 52),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(e.title, style: context.text.titleLarge),
                    const SizedBox(height: 2),
                    Text(
                      '${e.category.label} · ${dateLong(e.date)}',
                      style: context.text.bodySmall?.copyWith(color: p.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(rupiah(e.amount), style: context.text.displaySmall),
          const SizedBox(height: 6),
          Row(
            children: [
              MemberAvatar(member: ledger.member(e.payerId), size: 22),
              const SizedBox(width: 8),
              Text(
                'Dibayar ${ledger.nameOf(e.payerId)}',
                style: context.text.bodyMedium,
              ),
              const Spacer(),
              Pill(
                label: 'Dibagi ${e.splitMode.label.toLowerCase()}',
                color: context.colors.onSurface,
              ),
            ],
          ),
          const SectionTitle('Bagian masing-masing'),
          Card(
            child: Column(
              children: [
                for (var i = 0; i < e.shares.length; i++) ...[
                  if (i > 0) const Divider(indent: 64),
                  ListTile(
                    leading: MemberAvatar(
                      member: ledger.member(e.shares[i].memberId),
                    ),
                    title: Text(ledger.nameOf(e.shares[i].memberId)),
                    subtitle: e.splitMode == SplitMode.shares
                        ? Text(
                            '${e.shares[i].weight} porsi',
                            style: TextStyle(color: p.muted),
                          )
                        : null,
                    trailing: Text(
                      rupiah(e.shares[i].amount),
                      style: context.text.titleSmall?.copyWith(
                        fontFeatures: AppTheme.tabular,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: context.colors.error,
                  ),
                  onPressed: () async {
                    final ok = await confirm(
                      context,
                      title: 'Hapus catatan?',
                      message:
                          '"${e.title}" ${rupiah(e.amount)} akan dihapus '
                          'dan saldo dihitung ulang.',
                      ok: 'Hapus',
                      destructive: true,
                    );
                    if (!ok || !context.mounted) return;
                    Navigator.of(context).pop();
                    await mutate(
                      ref,
                      ledger.group.id,
                      (r) => r.deleteExpense(e.id),
                    );
                  },
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: const Text('Hapus'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
                  onPressed: () {
                    final nav = Navigator.of(context);
                    nav.pop();
                    nav.push(
                      MaterialPageRoute(
                        builder: (_) =>
                            ExpenseFormScreen(ledger: ledger, expense: e),
                      ),
                    );
                  },
                  icon: const Icon(Icons.edit_rounded),
                  label: const Text('Ubah'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
