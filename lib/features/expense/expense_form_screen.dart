import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../engine/ledger.dart';
import '../../models/models.dart';
import '../../providers.dart';
import '../../widgets/common.dart';

/// Catat pengeluaran baru, atau ubah kalau [expense] diisi.
class ExpenseFormScreen extends ConsumerStatefulWidget {
  const ExpenseFormScreen({super.key, required this.ledger, this.expense});
  final GroupLedger ledger;
  final Expense? expense;

  @override
  ConsumerState<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends ConsumerState<ExpenseFormScreen> {
  late final _amount = TextEditingController(
    text: widget.expense == null
        ? ''
        : rupiah(widget.expense!.amount).substring(2),
  );
  late final _title = TextEditingController(text: widget.expense?.title);
  late ExpenseCategory _category =
      widget.expense?.category ?? ExpenseCategory.food;
  late String _payerId =
      widget.expense?.payerId ?? widget.ledger.members.first.id;
  late DateTime _date = widget.expense?.date ?? DateTime.now();
  late SplitMode _mode = widget.expense?.splitMode ?? SplitMode.equal;

  /// Ikut dibagi rata.
  late final Set<String> _included;

  /// Nominal per orang (mode nominal).
  late final Map<String, TextEditingController> _exact;

  /// Jumlah porsi per orang (mode porsi).
  late final Map<String, int> _portions;

  bool _saving = false;

  List<Member> get _members => widget.ledger.members;

  @override
  void initState() {
    super.initState();
    final e = widget.expense;
    final weightOf = {
      for (final s in e?.shares ?? const <Share>[]) s.memberId: s,
    };
    _included = e == null
        ? {for (final m in _members) m.id}
        : {for (final s in e.shares) s.memberId};
    _exact = {
      for (final m in _members)
        m.id: TextEditingController(
          text: e?.splitMode == SplitMode.exact && weightOf[m.id] != null
              ? rupiah(weightOf[m.id]!.amount).substring(2)
              : '',
        ),
    };
    _portions = {
      for (final m in _members)
        m.id: e == null
            ? 1
            : e.splitMode == SplitMode.shares
            ? (weightOf[m.id]?.weight ?? 0)
            : (weightOf[m.id] == null ? 0 : 1),
    };
  }

  @override
  void dispose() {
    _amount.dispose();
    _title.dispose();
    for (final c in _exact.values) {
      c.dispose();
    }
    super.dispose();
  }

  int get _total => parseRupiah(_amount.text) ?? 0;

  List<(String, int)> get _weights => [
    for (final m in _members)
      (
        m.id,
        switch (_mode) {
          SplitMode.equal => _included.contains(m.id) ? 1 : 0,
          SplitMode.exact => parseRupiah(_exact[m.id]!.text) ?? 0,
          SplitMode.shares => _portions[m.id]!,
        },
      ),
  ];

  Map<String, int> get _preview => {
    for (final s in computeShares(_mode, _total, _weights))
      s.memberId: s.amount,
  };

  /// Pesan error, atau null kalau siap disimpan.
  String? get _problem {
    if (_total <= 0) return 'Isi nominalnya dulu';
    final active = _weights.where((w) => w.$2 > 0).length;
    if (active == 0) return 'Pilih minimal satu orang';
    if (_mode == SplitMode.exact) {
      final sum = _weights.fold(0, (a, w) => a + w.$2);
      if (sum < _total) return 'Masih kurang ${rupiah(_total - sum)}';
      if (sum > _total) return 'Kelebihan ${rupiah(sum - _total)}';
    }
    return null;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(
        () => _date = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _date.hour,
          _date.minute,
        ),
      );
    }
  }

  Future<void> _save() async {
    final problem = _problem;
    if (problem != null) {
      toast(context, problem);
      return;
    }
    setState(() => _saving = true);
    final l = widget.ledger;
    final title = _title.text.trim();
    final expense = Expense(
      id: widget.expense?.id ?? newId(),
      groupId: l.group.id,
      title: title.isEmpty ? _category.label : title,
      amount: _total,
      payerId: _payerId,
      category: _category,
      splitMode: _mode,
      date: _date,
      shares: computeShares(_mode, _total, _weights),
    );
    await mutate(ref, l.group.id, (r) => r.saveExpense(expense));
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final problem = _problem;
    final preview = _preview;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.expense == null ? 'Catat pengeluaran' : 'Ubah catatan',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          // Nominal besar
          Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            decoration: BoxDecoration(
              color: p.card,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: context.colors.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Berapa?',
                  style: context.text.labelLarge?.copyWith(color: p.muted),
                ),
                TextField(
                  controller: _amount,
                  autofocus: widget.expense == null,
                  keyboardType: TextInputType.number,
                  inputFormatters: [ThousandsInputFormatter()],
                  onChanged: (_) => setState(() {}),
                  style: context.text.displaySmall,
                  decoration: InputDecoration(
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    hintText: '0',
                    prefixText: 'Rp ',
                    prefixStyle: context.text.headlineSmall?.copyWith(
                      color: p.muted,
                    ),
                  ),
                ),
                const Divider(),
                TextField(
                  controller: _title,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    hintText:
                        'Buat apa? (mis. ${_category.label.toLowerCase()} malam)',
                    icon: Icon(Icons.edit_note_rounded, color: p.muted),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: ExpenseCategory.values.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final c = ExpenseCategory.values[i];
                final selected = c == _category;
                return ChoiceChip(
                  selected: selected,
                  onSelected: (_) => setState(() => _category = c),
                  avatar: Icon(
                    c.icon,
                    size: 18,
                    color: selected ? Colors.white : c.color,
                  ),
                  label: Text(c.label),
                  selectedColor: c.color,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : null,
                    fontWeight: FontWeight.w600,
                  ),
                  side: selected ? BorderSide.none : null,
                );
              },
            ),
          ),
          SectionTitle(
            'Siapa yang bayar?',
            trailing: ActionChip(
              avatar: const Icon(Icons.calendar_today_rounded, size: 16),
              label: Text(
                relativeDay(_date) == 'Hari ini'
                    ? 'Hari ini'
                    : dateMedium(_date),
              ),
              onPressed: _pickDate,
            ),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final m in _members)
                ChoiceChip(
                  selected: m.id == _payerId,
                  onSelected: (_) => setState(() => _payerId = m.id),
                  avatar: MemberAvatar(member: m, size: 24),
                  label: Text(m.name),
                  selectedColor: context.colors.onSurface,
                  labelStyle: TextStyle(
                    color: m.id == _payerId
                        ? Theme.of(context).scaffoldBackgroundColor
                        : null,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
          const SectionTitle('Dibagi ke siapa?'),
          SegmentedButton<SplitMode>(
            showSelectedIcon: false,
            segments: [
              for (final m in SplitMode.values)
                ButtonSegment(value: m, label: Text(m.label)),
            ],
            selected: {_mode},
            onSelectionChanged: (s) => setState(() => _mode = s.first),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 10),
            child: Text(switch (_mode) {
              SplitMode.equal => 'Semua yang dicentang bayar sama besar.',
              SplitMode.exact => 'Tulis nominal masing-masing orang.',
              SplitMode.shares =>
                'Atur porsi, mis. yang pesan 2 porsi bayar 2×.',
            }, style: context.text.bodySmall?.copyWith(color: p.muted)),
          ),
          Card(
            child: Column(
              children: [
                for (var i = 0; i < _members.length; i++) ...[
                  if (i > 0) const Divider(indent: 64),
                  _participantRow(_members[i], preview[_members[i].id]),
                ],
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_total > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  problem ?? _summary(preview),
                  style: context.text.labelLarge?.copyWith(
                    color: problem == null ? p.positive : p.negative,
                  ),
                ),
              ),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _saving ? null : _save,
                child: const Text('Simpan'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _summary(Map<String, int> preview) {
    final n = preview.length;
    if (_mode == SplitMode.equal) {
      final values = preview.values.toSet();
      return values.length == 1
          ? '${rupiah(values.first)} per orang · $n orang'
          : '± ${rupiah(_total ~/ n)} per orang · $n orang';
    }
    if (_mode == SplitMode.shares) {
      final portions = _portions.values.fold(0, (a, b) => a + b);
      return '$portions porsi · ${rupiah(_total ~/ portions)} per porsi';
    }
    return 'Pas! Total ${rupiah(_total)}';
  }

  Widget _participantRow(Member m, int? share) {
    final p = context.palette;
    final amountText = share == null || _total == 0 ? null : rupiah(share);
    switch (_mode) {
      case SplitMode.equal:
        final on = _included.contains(m.id);
        return CheckboxListTile(
          value: on,
          onChanged: (v) =>
              setState(() => v! ? _included.add(m.id) : _included.remove(m.id)),
          secondary: MemberAvatar(member: m),
          title: Text(m.name),
          subtitle: on && amountText != null
              ? Text(amountText, style: TextStyle(color: p.muted))
              : null,
        );
      case SplitMode.exact:
        return ListTile(
          leading: MemberAvatar(member: m),
          title: Text(m.name),
          trailing: SizedBox(
            width: 140,
            child: TextField(
              controller: _exact[m.id],
              keyboardType: TextInputType.number,
              textAlign: TextAlign.right,
              inputFormatters: [ThousandsInputFormatter()],
              onChanged: (_) => setState(() {}),
              style: context.text.titleSmall?.copyWith(
                fontFeatures: AppTheme.tabular,
              ),
              decoration: const InputDecoration(
                isDense: true,
                hintText: '0',
                prefixText: 'Rp ',
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
              ),
            ),
          ),
        );
      case SplitMode.shares:
        final n = _portions[m.id]!;
        return ListTile(
          leading: MemberAvatar(member: m),
          title: Text(m.name),
          subtitle: n > 0 && amountText != null
              ? Text(amountText, style: TextStyle(color: p.muted))
              : null,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton.outlined(
                visualDensity: VisualDensity.compact,
                onPressed: n > 0
                    ? () => setState(() => _portions[m.id] = n - 1)
                    : null,
                icon: const Icon(Icons.remove_rounded, size: 18),
              ),
              SizedBox(
                width: 28,
                child: Text(
                  '$n',
                  textAlign: TextAlign.center,
                  style: context.text.titleMedium,
                ),
              ),
              IconButton.outlined(
                visualDensity: VisualDensity.compact,
                onPressed: n < 20
                    ? () => setState(() => _portions[m.id] = n + 1)
                    : null,
                icon: const Icon(Icons.add_rounded, size: 18),
              ),
            ],
          ),
        );
    }
  }
}
