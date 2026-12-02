import '../models/models.dart';

/// Bagi [total] rata ke [n] orang. Sisa rupiah dari pembulatan dibagikan
/// satu-satu ke orang pertama, jadi jumlahnya selalu tepat [total].
List<int> splitEqual(int total, int n) {
  if (n <= 0) return const [];
  final base = total ~/ n;
  final rest = total - base * n;
  return [for (var i = 0; i < n; i++) base + (i < rest ? 1 : 0)];
}

/// Bagi [total] sesuai bobot (porsi) dengan metode sisa terbesar,
/// sehingga hasilnya bulat dan jumlahnya tepat [total].
List<int> splitByWeights(int total, List<int> weights) {
  final sum = weights.fold<int>(0, (a, b) => a + b);
  if (sum <= 0) return [for (final _ in weights) 0];
  final result = <int>[];
  final remainders = <(int index, int rem)>[];
  var assigned = 0;
  for (var i = 0; i < weights.length; i++) {
    final exact = total * weights[i];
    final part = exact ~/ sum;
    result.add(part);
    assigned += part;
    remainders.add((i, exact - part * sum));
  }
  remainders.sort((a, b) {
    final byRem = b.$2.compareTo(a.$2);
    return byRem != 0 ? byRem : a.$1.compareTo(b.$1);
  });
  for (var k = 0; k < total - assigned; k++) {
    result[remainders[k].$1]++;
  }
  return result;
}

/// Hitung bagian tiap anggota. [weights] berisi pasangan (memberId, bobot);
/// anggota dengan bobot 0 tidak ikut.
List<Share> computeShares(
  SplitMode mode,
  int total,
  List<(String, int)> weights,
) {
  final active = [
    for (final w in weights)
      if (w.$2 > 0) w,
  ];
  final amounts = switch (mode) {
    SplitMode.equal => splitEqual(total, active.length),
    SplitMode.exact => [for (final w in active) w.$2],
    SplitMode.shares => splitByWeights(total, [for (final w in active) w.$2]),
  };
  return [
    for (var i = 0; i < active.length; i++)
      Share(
        memberId: active[i].$1,
        weight: mode == SplitMode.equal ? 1 : active[i].$2,
        amount: amounts[i],
      ),
  ];
}

class Transfer {
  const Transfer(this.fromId, this.toId, this.amount);
  final String fromId;
  final String toId;
  final int amount;

  @override
  bool operator ==(Object other) =>
      other is Transfer &&
      other.fromId == fromId &&
      other.toId == toId &&
      other.amount == amount;

  @override
  int get hashCode => Object.hash(fromId, toId, amount);

  @override
  String toString() => '$fromId→$toId:$amount';
}

/// Ubah saldo bersih menjadi daftar transfer sesedikit mungkin.
///
/// Yang utangnya paling besar membayar ke yang piutangnya paling besar,
/// berulang sampai semua nol. Hasilnya paling banyak (n − 1) transfer.
List<Transfer> settle(Map<String, int> balances, {List<String>? order}) {
  final rank = {for (var i = 0; i < (order?.length ?? 0); i++) order![i]: i};
  int tie(String a, String b) =>
      (rank[a] ?? 1 << 30).compareTo(rank[b] ?? 1 << 30) != 0
      ? (rank[a] ?? 1 << 30).compareTo(rank[b] ?? 1 << 30)
      : a.compareTo(b);

  final creditors = [
    for (final e in balances.entries)
      if (e.value > 0) [e.key, e.value],
  ];
  final debtors = [
    for (final e in balances.entries)
      if (e.value < 0) [e.key, -e.value],
  ];
  void sortDesc(List<List<Object>> list) => list.sort((a, b) {
    final c = (b[1] as int).compareTo(a[1] as int);
    return c != 0 ? c : tie(a[0] as String, b[0] as String);
  });

  final transfers = <Transfer>[];
  while (creditors.isNotEmpty && debtors.isNotEmpty) {
    sortDesc(creditors);
    sortDesc(debtors);
    final c = creditors.first;
    final d = debtors.first;
    final amount = (c[1] as int) < (d[1] as int) ? c[1] as int : d[1] as int;
    transfers.add(Transfer(d[0] as String, c[0] as String, amount));
    c[1] = (c[1] as int) - amount;
    d[1] = (d[1] as int) - amount;
    if (c[1] == 0) creditors.removeAt(0);
    if (d[1] == 0) debtors.removeAt(0);
  }
  return transfers;
}

/// Satu baris riwayat grup: pengeluaran atau pembayaran.
sealed class Activity {
  DateTime get date;
  int get amount;
}

final class ExpenseActivity extends Activity {
  ExpenseActivity(this.expense);
  final Expense expense;
  @override
  DateTime get date => expense.date;
  @override
  int get amount => expense.amount;
}

final class PaymentActivity extends Activity {
  PaymentActivity(this.payment);
  final Payment payment;
  @override
  DateTime get date => payment.date;
  @override
  int get amount => payment.amount;
}

/// Seluruh data satu grup beserta semua hitungannya.
class GroupLedger {
  GroupLedger({
    required this.group,
    required List<Member> members,
    required List<Expense> expenses,
    required List<Payment> payments,
  }) : members = [...members]..sort((a, b) => a.position.compareTo(b.position)),
       expenses = [...expenses]..sort((a, b) => b.date.compareTo(a.date)),
       payments = [...payments]..sort((a, b) => b.date.compareTo(a.date)) {
    for (final m in this.members) {
      _paid[m.id] = 0;
      _consumed[m.id] = 0;
      _sent[m.id] = 0;
      _received[m.id] = 0;
    }
    for (final e in this.expenses) {
      _paid.update(e.payerId, (v) => v + e.amount, ifAbsent: () => e.amount);
      for (final s in e.shares) {
        _consumed.update(
          s.memberId,
          (v) => v + s.amount,
          ifAbsent: () => s.amount,
        );
      }
      _byCategory.update(
        e.category,
        (v) => v + e.amount,
        ifAbsent: () => e.amount,
      );
      totalSpent += e.amount;
    }
    for (final p in this.payments) {
      _sent.update(p.fromId, (v) => v + p.amount, ifAbsent: () => p.amount);
      _received.update(p.toId, (v) => v + p.amount, ifAbsent: () => p.amount);
    }
    for (final m in this.members) {
      balances[m.id] =
          paidBy(m.id) -
          consumedBy(m.id) +
          (_sent[m.id] ?? 0) -
          (_received[m.id] ?? 0);
    }
    transfers = settle(balances, order: [for (final m in this.members) m.id]);
  }

  final Group group;
  final List<Member> members;
  final List<Expense> expenses;
  final List<Payment> payments;

  final _paid = <String, int>{};
  final _consumed = <String, int>{};
  final _sent = <String, int>{};
  final _received = <String, int>{};
  final _byCategory = <ExpenseCategory, int>{};

  int totalSpent = 0;

  /// Saldo bersih: plus = akan menerima, minus = masih harus bayar.
  final balances = <String, int>{};
  late final List<Transfer> transfers;

  int paidBy(String id) => _paid[id] ?? 0;
  int consumedBy(String id) => _consumed[id] ?? 0;
  int balanceOf(String id) => balances[id] ?? 0;

  /// Total uang yang masih harus berpindah tangan.
  int get outstanding =>
      balances.values.where((v) => v > 0).fold(0, (a, b) => a + b);

  bool get isSettled => outstanding == 0;
  bool get isEmpty => expenses.isEmpty && payments.isEmpty;

  /// Kategori diurutkan dari pengeluaran terbesar.
  List<(ExpenseCategory, int)> get byCategory {
    final list = [for (final e in _byCategory.entries) (e.key, e.value)];
    list.sort((a, b) => b.$2.compareTo(a.$2));
    return list;
  }

  DateTime get lastActivity {
    var last = group.createdAt;
    for (final e in expenses) {
      if (e.date.isAfter(last)) last = e.date;
    }
    for (final p in payments) {
      if (p.date.isAfter(last)) last = p.date;
    }
    return last;
  }

  List<Activity> get activities => [
    for (final e in expenses) ExpenseActivity(e),
    for (final p in payments) PaymentActivity(p),
  ]..sort((a, b) => b.date.compareTo(a.date));

  Member? member(String id) {
    for (final m in members) {
      if (m.id == id) return m;
    }
    return null;
  }

  String nameOf(String id) => member(id)?.name ?? 'Anggota terhapus';

  /// Anggota sudah tercatat di transaksi, jadi tidak boleh dihapus.
  bool isInvolved(String memberId) =>
      payments.any((p) => p.fromId == memberId || p.toId == memberId) ||
      expenses.any(
        (e) =>
            e.payerId == memberId ||
            e.shares.any((s) => s.memberId == memberId),
      );
}
