import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../engine/ledger.dart';
import '../../providers.dart';
import '../../widgets/common.dart';
import '../group/group_form_screen.dart';
import '../group/group_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = ref.watch(groupsProvider);
    final dark = ref.watch(darkModeProvider);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        title: const Wordmark(),
        actions: [
          IconButton(
            tooltip: dark ? 'Mode terang' : 'Mode gelap',
            onPressed: () => ref.read(darkModeProvider.notifier).toggle(),
            icon: Icon(
              dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final id = await Navigator.of(context).push<String>(
            MaterialPageRoute(builder: (_) => const GroupFormScreen()),
          );
          if (id != null && context.mounted) {
            Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => GroupScreen(groupId: id)));
          }
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('Grup baru'),
      ),
      body: groups.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Gagal memuat: $e')),
        data: (list) {
          if (list.isEmpty) {
            return const EmptyState(
              emoji: '🧾',
              title: 'Belum ada grup',
              message:
                  'Buat grup untuk trip, kos, atau nongkrong. Catat siapa '
                  'bayar apa, nanti Patungan yang hitung.',
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
            children: [
              _Summary(groups: list),
              const SectionTitle('Grup kamu'),
              for (final g in list) ...[
                _GroupCard(ledger: g),
                const SizedBox(height: 12),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.groups});
  final List<GroupLedger> groups;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final outstanding = groups.fold(0, (a, g) => a + g.outstanding);
    final transfers = groups.fold(0, (a, g) => a + g.transfers.length);
    final spent = groups.fold(0, (a, g) => a + g.totalSpent);
    final open = groups.where((g) => !g.isSettled).length;

    final muted = p.onHero.withValues(alpha: 0.65);
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: p.hero,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Belum beres',
            style: context.text.labelLarge?.copyWith(color: muted),
          ),
          const SizedBox(height: 6),
          Text(
            rupiah(outstanding),
            style: context.text.displaySmall?.copyWith(color: p.onHero),
          ),
          const SizedBox(height: 6),
          Text(
            outstanding == 0
                ? 'Semua grup sudah lunas. Mantap! 🎉'
                : '$transfers transfer lagi di $open grup',
            style: context.text.bodyMedium?.copyWith(color: muted),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _Stat(label: 'Grup', value: '${groups.length}', color: p.onHero),
              _Stat(
                label: 'Total tercatat',
                value: rupiahCompact(spent),
                color: p.onHero,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: context.text.labelMedium?.copyWith(
                color: color.withValues(alpha: 0.65),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: context.text.titleMedium?.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({required this.ledger});
  final GroupLedger ledger;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final g = ledger.group;
    return Card(
      child: InkWell(
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => GroupScreen(groupId: g.id))),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  EmojiTile(g.emoji),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          g.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${ledger.members.length} orang · '
                          '${relativeDay(ledger.lastActivity)}',
                          style: context.text.bodySmall?.copyWith(
                            color: p.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: p.muted),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  AvatarStack(members: ledger.members),
                  const SizedBox(width: 12),
                  const Spacer(),
                  if (ledger.isEmpty)
                    Flexible(
                      flex: 3,
                      child: Pill(label: 'Belum ada catatan', color: p.muted),
                    )
                  else if (ledger.isSettled)
                    Pill(
                      label: 'Lunas',
                      color: p.positive,
                      icon: Icons.check_circle_rounded,
                    )
                  else
                    Flexible(
                      flex: 3,
                      child: Pill(
                        label: '${rupiah(ledger.outstanding)} belum beres',
                        color: context.colors.secondary,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
