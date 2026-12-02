import 'package:arenix/engine/ledger.dart';
import 'package:arenix/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

Member _m(String id, int i) =>
    Member(id: id, groupId: 'g', name: id, colorIndex: i, position: i);

Expense _e(
  String payer,
  int amount,
  List<(String, int)> weights, {
  SplitMode mode = SplitMode.equal,
}) => Expense(
  id: newId(),
  groupId: 'g',
  title: 'x',
  amount: amount,
  payerId: payer,
  category: ExpenseCategory.food,
  splitMode: mode,
  date: DateTime(2026, 11, 1),
  shares: computeShares(mode, amount, weights),
);

void main() {
  group('pembagian', () {
    test('rata dengan sisa pembulatan tetap pas', () {
      final parts = splitEqual(100000, 3);
      expect(parts, [33334, 33333, 33333]);
      expect(parts.reduce((a, b) => a + b), 100000);
    });

    test('porsi memakai sisa terbesar', () {
      final parts = splitByWeights(245000, [1, 2, 1, 1]);
      expect(parts, [49000, 98000, 49000, 49000]);
      final odd = splitByWeights(100, [1, 1, 1]);
      expect(odd.reduce((a, b) => a + b), 100);
    });

    test('bobot 0 tidak ikut dibagi', () {
      final shares = computeShares(SplitMode.equal, 90000, [
        ('a', 1),
        ('b', 0),
        ('c', 1),
      ]);
      expect([for (final s in shares) s.memberId], ['a', 'c']);
      expect([for (final s in shares) s.amount], [45000, 45000]);
    });

    test('nominal dipakai apa adanya', () {
      final shares = computeShares(SplitMode.exact, 156000, [
        ('a', 48000),
        ('b', 62000),
        ('c', 46000),
      ]);
      expect([for (final s in shares) s.amount], [48000, 62000, 46000]);
    });
  });

  group('penyelesaian', () {
    test('transfer paling sedikit dan semua saldo jadi nol', () {
      final balances = {'a': 500, 'b': -200, 'c': -300, 'd': 0};
      final t = settle(balances);
      expect(t, [const Transfer('c', 'a', 300), const Transfer('b', 'a', 200)]);
    });

    test('saldo kosong tidak menghasilkan transfer', () {
      expect(settle({'a': 0, 'b': 0}), isEmpty);
    });

    test('maksimal n-1 transfer dan hasilnya melunasi semua', () {
      final balances = {
        'a': 7000,
        'b': -1000,
        'c': -2500,
        'd': 4000,
        'e': -7500,
      };
      final t = settle(balances);
      expect(t.length, lessThanOrEqualTo(4));
      final after = {...balances};
      for (final x in t) {
        after[x.fromId] = after[x.fromId]! + x.amount;
        after[x.toId] = after[x.toId]! - x.amount;
      }
      expect(after.values.every((v) => v == 0), isTrue);
    });
  });

  test('GroupLedger menghitung saldo, pelunasan, dan kategori', () {
    final members = [_m('a', 0), _m('b', 1), _m('c', 2)];
    final all = [('a', 1), ('b', 1), ('c', 1)];
    final ledger = GroupLedger(
      group: Group(
        id: 'g',
        name: 'Tes',
        emoji: '🎉',
        createdAt: DateTime(2026, 11, 1),
      ),
      members: members,
      expenses: [_e('a', 90000, all), _e('b', 30000, all)],
      payments: [
        Payment(
          id: 'p',
          groupId: 'g',
          fromId: 'c',
          toId: 'a',
          amount: 40000,
          date: DateTime(2026, 11, 2),
        ),
      ],
    );
    // a: bayar 90rb, bagian 40rb, terima 40rb → +10rb
    // b: bayar 30rb, bagian 40rb → −10rb
    // c: bagian 40rb, transfer 40rb → 0
    expect(ledger.balances, {'a': 10000, 'b': -10000, 'c': 0});
    expect(ledger.transfers, [const Transfer('b', 'a', 10000)]);
    expect(ledger.totalSpent, 120000);
    expect(ledger.outstanding, 10000);
    expect(ledger.isInvolved('c'), isTrue);
    expect(ledger.activities.first, isA<PaymentActivity>());
  });
}
