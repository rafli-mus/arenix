import '../engine/ledger.dart';
import '../models/models.dart';
import 'repository.dart';

/// Contoh data supaya aplikasi tidak kosong saat pertama dibuka.
class DemoSeeder {
  DemoSeeder(this.repo, {DateTime? now}) : now = now ?? DateTime.now();
  final Repository repo;
  final DateTime now;

  DateTime _ago(int days, [int hour = 12]) =>
      DateTime(now.year, now.month, now.day - days, hour);

  Future<void> seed() async {
    await _trip();
    await _kos();
    await _nongkrong();
  }

  Future<List<Member>> _group(
    String id,
    String name,
    String emoji,
    int daysAgo,
    List<String> names,
  ) async {
    final group = Group(
      id: id,
      name: name,
      emoji: emoji,
      createdAt: _ago(daysAgo, 8),
    );
    final members = [
      for (var i = 0; i < names.length; i++)
        Member(id: '$id-m$i', groupId: id, name: names[i], colorIndex: i),
    ];
    await repo.saveGroup(group, members);
    return members;
  }

  Future<void> _expense(
    String groupId,
    String title,
    int amount,
    Member payer,
    ExpenseCategory category,
    DateTime date,
    List<Member> among, {
    SplitMode mode = SplitMode.equal,
    List<int>? weights,
  }) => repo.saveExpense(
    Expense(
      id: newId(),
      groupId: groupId,
      title: title,
      amount: amount,
      payerId: payer.id,
      category: category,
      splitMode: mode,
      date: date,
      shares: computeShares(mode, amount, [
        for (var i = 0; i < among.length; i++) (among[i].id, weights?[i] ?? 1),
      ]),
    ),
  );

  Future<void> _trip() async {
    const id = 'demo-jogja';
    final m = await _group(id, 'Liburan Jogja', '🏝️', 6, [
      'Dimas',
      'Sari',
      'Bima',
      'Ayu',
    ]);
    final [dimas, sari, bima, ayu] = m;
    await _expense(
      id,
      'Tiket kereta PP',
      1240000,
      dimas,
      ExpenseCategory.transport,
      _ago(5, 7),
      m,
    );
    await _expense(
      id,
      'Homestay 2 malam',
      1100000,
      sari,
      ExpenseCategory.stay,
      _ago(4, 14),
      m,
    );
    await _expense(
      id,
      'Gudeg Yu Djum',
      186000,
      bima,
      ExpenseCategory.food,
      _ago(4, 19),
      m,
    );
    await _expense(
      id,
      'Sewa motor',
      300000,
      ayu,
      ExpenseCategory.transport,
      _ago(3, 9),
      [dimas, sari, ayu],
    );
    await _expense(
      id,
      'Tiket Prambanan',
      200000,
      dimas,
      ExpenseCategory.fun,
      _ago(3, 15),
      m,
    );
    await _expense(
      id,
      'Oleh-oleh bakpia',
      245000,
      sari,
      ExpenseCategory.groceries,
      _ago(2, 17),
      m,
      mode: SplitMode.shares,
      weights: [1, 2, 1, 1],
    );
    await repo.savePayment(
      Payment(
        id: newId(),
        groupId: id,
        fromId: bima.id,
        toId: dimas.id,
        amount: 300000,
        date: _ago(1, 20),
      ),
    );
  }

  Future<void> _kos() async {
    const id = 'demo-kos';
    final m = await _group(id, 'Kos Melati 3B', '🏠', 20, [
      'Raka',
      'Nadia',
      'Fajar',
    ]);
    final [raka, nadia, fajar] = m;
    await _expense(
      id,
      'Token listrik',
      300000,
      nadia,
      ExpenseCategory.bills,
      _ago(12, 10),
      m,
    );
    await _expense(
      id,
      'WiFi bulan ini',
      330000,
      raka,
      ExpenseCategory.bills,
      _ago(10, 9),
      m,
    );
    await _expense(
      id,
      'Galon & sabun',
      87000,
      fajar,
      ExpenseCategory.groceries,
      _ago(2, 16),
      m,
    );
  }

  Future<void> _nongkrong() async {
    const id = 'demo-kopi';
    final m = await _group(id, 'Ngopi Jumat', '☕', 9, [
      'Tio',
      'Laras',
      'Gilang',
    ]);
    final [tio, laras, gilang] = m;
    await _expense(
      id,
      'Kopi & roti bakar',
      156000,
      tio,
      ExpenseCategory.food,
      _ago(8, 20),
      m,
      mode: SplitMode.exact,
      weights: [48000, 62000, 46000],
    );
    await repo.savePayment(
      Payment(
        id: newId(),
        groupId: id,
        fromId: laras.id,
        toId: tio.id,
        amount: 62000,
        date: _ago(7, 9),
      ),
    );
    await repo.savePayment(
      Payment(
        id: newId(),
        groupId: id,
        fromId: gilang.id,
        toId: tio.id,
        amount: 46000,
        date: _ago(7, 11),
      ),
    );
  }
}
