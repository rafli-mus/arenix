import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../engine/ledger.dart';
import '../../models/models.dart';
import '../../providers.dart';
import '../../widgets/common.dart';

/// Buat grup baru, atau ubah grup kalau [ledger] diisi.
class GroupFormScreen extends ConsumerStatefulWidget {
  const GroupFormScreen({super.key, this.ledger});
  final GroupLedger? ledger;

  @override
  ConsumerState<GroupFormScreen> createState() => _GroupFormScreenState();
}

class _GroupFormScreenState extends ConsumerState<GroupFormScreen> {
  late final String _groupId = widget.ledger?.group.id ?? newId();
  late final _name = TextEditingController(text: widget.ledger?.group.name);
  final _newMember = TextEditingController();
  final _newMemberFocus = FocusNode();
  late String _emoji = widget.ledger?.group.emoji ?? Group.emojis.first;
  late final List<Member> _members = [...?widget.ledger?.members];
  bool _saving = false;

  bool get _editing => widget.ledger != null;

  @override
  void dispose() {
    _name.dispose();
    _newMember.dispose();
    _newMemberFocus.dispose();
    super.dispose();
  }

  void _addMember() {
    final name = _newMember.text.trim();
    if (name.isEmpty) return;
    if (_members.any((m) => m.name.toLowerCase() == name.toLowerCase())) {
      toast(context, '$name sudah ada di grup');
      return;
    }
    final used = {for (final m in _members) m.colorIndex};
    var color = 0;
    while (used.contains(color) && color < Member.palette.length) {
      color++;
    }
    setState(() {
      _members.add(
        Member(
          id: newId(),
          groupId: _groupId,
          name: name,
          colorIndex: color < Member.palette.length ? color : _members.length,
        ),
      );
      _newMember.clear();
    });
    _newMemberFocus.requestFocus();
  }

  Future<void> _rename(int index) async {
    final ctrl = TextEditingController(text: _members[index].name);
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ganti nama'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (name != null && name.trim().isNotEmpty) {
      setState(
        () => _members[index] = _members[index].copyWith(name: name.trim()),
      );
    }
  }

  Future<void> _save() async {
    _addMember();
    final name = _name.text.trim();
    if (name.isEmpty) {
      toast(context, 'Kasih nama grupnya dulu');
      return;
    }
    if (_members.length < 2) {
      toast(context, 'Minimal 2 orang buat patungan');
      return;
    }
    setState(() => _saving = true);
    final group =
        widget.ledger?.group.copyWith(name: name, emoji: _emoji) ??
        Group(
          id: _groupId,
          name: name,
          emoji: _emoji,
          createdAt: DateTime.now(),
        );
    await mutate(ref, group.id, (r) => r.saveGroup(group, _members));
    if (!mounted) return;
    if (_editing) {
      Navigator.of(context).pop();
    } else {
      // Ganti form dengan halaman grup yang baru dibuat.
      Navigator.of(context).pop(group.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Scaffold(
      appBar: AppBar(title: Text(_editing ? 'Ubah grup' : 'Grup baru')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Row(
            children: [
              EmojiTile(_emoji, size: 56, color: p.card),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _name,
                  autofocus: !_editing,
                  textCapitalization: TextCapitalization.sentences,
                  style: context.text.titleMedium,
                  decoration: const InputDecoration(
                    hintText: 'Nama grup, mis. Liburan Bali',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final e in Group.emojis)
                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => setState(() => _emoji = e),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: e == _emoji
                          ? p.accent.withValues(alpha: 0.3)
                          : p.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: e == _emoji
                            ? p.accent
                            : context.colors.outlineVariant,
                        width: e == _emoji ? 2 : 1,
                      ),
                    ),
                    child: Text(e, style: const TextStyle(fontSize: 20)),
                  ),
                ),
            ],
          ),
          SectionTitle(
            'Anggota',
            trailing: Text(
              '${_members.length} orang',
              style: context.text.labelLarge?.copyWith(color: p.muted),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _newMember,
                  focusNode: _newMemberFocus,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _addMember(),
                  decoration: const InputDecoration(
                    hintText: 'Tambah nama teman',
                    prefixIcon: Icon(Icons.person_add_alt_1_rounded),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: _addMember,
                style: IconButton.styleFrom(fixedSize: const Size(52, 52)),
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_members.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'Masukkan nama semua orang yang ikut patungan, termasuk kamu.',
                textAlign: TextAlign.center,
                style: context.text.bodyMedium?.copyWith(color: p.muted),
              ),
            )
          else
            Card(
              child: Column(
                children: [
                  for (var i = 0; i < _members.length; i++) ...[
                    if (i > 0) const Divider(indent: 64),
                    _memberRow(i),
                  ],
                ],
              ),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(_editing ? 'Simpan perubahan' : 'Buat grup'),
        ),
      ),
    );
  }

  Widget _memberRow(int i) {
    final m = _members[i];
    final locked = widget.ledger?.isInvolved(m.id) ?? false;
    return ListTile(
      leading: MemberAvatar(member: m),
      title: Text(m.name),
      subtitle: locked
          ? Text(
              'Sudah ada di catatan',
              style: TextStyle(color: context.palette.muted),
            )
          : null,
      onTap: () => _rename(i),
      trailing: locked
          ? Icon(
              Icons.lock_outline_rounded,
              size: 18,
              color: context.palette.muted,
            )
          : IconButton(
              tooltip: 'Hapus',
              onPressed: () => setState(() => _members.removeAt(i)),
              icon: const Icon(Icons.close_rounded),
            ),
    );
  }
}
