import 'package:sqflite/sqflite.dart';

import '../engine/ledger.dart';
import '../models/models.dart';

class Repository {
  Repository(this.db);
  final Database db;

  Future<List<GroupLedger>> loadAll() async {
    final groups = await db.query('groups');
    final ledgers = [for (final g in groups) await _ledger(Group.fromRow(g))];
    ledgers.sort((a, b) => b.lastActivity.compareTo(a.lastActivity));
    return ledgers;
  }

  Future<GroupLedger> load(String groupId) async {
    final rows = await db.query(
      'groups',
      where: 'id = ?',
      whereArgs: [groupId],
    );
    if (rows.isEmpty) throw StateError('Grup tidak ditemukan');
    return _ledger(Group.fromRow(rows.first));
  }

  Future<GroupLedger> _ledger(Group group) async {
    final args = [group.id];
    final members = await db.query(
      'members',
      where: 'group_id = ?',
      whereArgs: args,
    );
    final expenses = await db.query(
      'expenses',
      where: 'group_id = ?',
      whereArgs: args,
    );
    final payments = await db.query(
      'payments',
      where: 'group_id = ?',
      whereArgs: args,
    );
    final shareRows = await db.rawQuery(
      'SELECT s.* FROM expense_shares s '
      'JOIN expenses e ON e.id = s.expense_id WHERE e.group_id = ?',
      args,
    );
    final shares = <String, List<Share>>{};
    for (final r in shareRows) {
      shares
          .putIfAbsent(r['expense_id'] as String, () => [])
          .add(
            Share(
              memberId: r['member_id'] as String,
              weight: r['weight'] as int,
              amount: r['amount'] as int,
            ),
          );
    }
    return GroupLedger(
      group: group,
      members: [for (final m in members) Member.fromRow(m)],
      expenses: [
        for (final e in expenses)
          Expense.fromRow(e, shares[e['id']] ?? const []),
      ],
      payments: [for (final p in payments) Payment.fromRow(p)],
    );
  }

  /// Simpan grup beserta daftar anggotanya. Anggota lama yang tidak ada
  /// di [members] ikut dihapus.
  Future<void> saveGroup(Group group, List<Member> members) async {
    await db.transaction((tx) async {
      await tx.insert(
        'groups',
        group.toRow(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      final keep = {for (final m in members) m.id};
      final existing = await tx.query(
        'members',
        columns: ['id'],
        where: 'group_id = ?',
        whereArgs: [group.id],
      );
      for (final r in existing) {
        if (!keep.contains(r['id'])) {
          await tx.delete('members', where: 'id = ?', whereArgs: [r['id']]);
        }
      }
      for (var i = 0; i < members.length; i++) {
        await tx.insert(
          'members',
          members[i].copyWith(position: i).toRow(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  Future<void> deleteGroup(String id) =>
      db.delete('groups', where: 'id = ?', whereArgs: [id]);

  Future<void> saveExpense(Expense e) async {
    await db.transaction((tx) async {
      await tx.insert(
        'expenses',
        e.toRow(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await tx.delete(
        'expense_shares',
        where: 'expense_id = ?',
        whereArgs: [e.id],
      );
      for (final s in e.shares) {
        await tx.insert('expense_shares', {
          'expense_id': e.id,
          'member_id': s.memberId,
          'weight': s.weight,
          'amount': s.amount,
        });
      }
    });
  }

  Future<void> deleteExpense(String id) =>
      db.delete('expenses', where: 'id = ?', whereArgs: [id]);

  Future<void> savePayment(Payment p) => db.insert(
    'payments',
    p.toRow(),
    conflictAlgorithm: ConflictAlgorithm.replace,
  );

  Future<void> deletePayment(String id) =>
      db.delete('payments', where: 'id = ?', whereArgs: [id]);

  Future<String?> getSetting(String key) async {
    final rows = await db.query('settings', where: 'key = ?', whereArgs: [key]);
    return rows.isEmpty ? null : rows.first['value'] as String;
  }

  Future<void> setSetting(String key, String value) => db.insert('settings', {
    'key': key,
    'value': value,
  }, conflictAlgorithm: ConflictAlgorithm.replace);
}
