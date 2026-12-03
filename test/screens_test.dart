import 'package:arenix/app.dart';
import 'package:arenix/data/database.dart';
import 'package:arenix/data/demo_seed.dart';
import 'package:arenix/data/repository.dart';
import 'package:arenix/features/group/share_text.dart';
import 'package:arenix/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Database db;
  late Repository repo;

  setUpAll(() async {
    sqfliteFfiInit();
    await initializeDateFormatting('id');
  });

  setUp(() async {
    db = await AppDatabase.open(
      factory: databaseFactoryFfiNoIsolate,
      path: inMemoryDatabasePath,
    );
    repo = Repository(db);
    await DemoSeeder(repo, now: DateTime(2026, 12, 1)).seed();
  });

  tearDown(() => db.close());

  test('data contoh menghasilkan saldo yang seimbang', () async {
    final groups = await repo.loadAll();
    expect(groups, hasLength(3));
    for (final g in groups) {
      expect(
        g.balances.values.fold(0, (a, b) => a + b),
        0,
        reason: g.group.name,
      );
    }
    final kopi = groups.firstWhere((g) => g.group.id == 'demo-kopi');
    expect(kopi.isSettled, isTrue);
    final jogja = groups.firstWhere((g) => g.group.id == 'demo-jogja');
    expect(jogja.transfers, isNotEmpty);
    final text = buildShareText(jogja);
    expect(text, contains('Liburan Jogja'));
    expect(text, contains('→'));
  });

  test('hapus grup ikut menghapus semua catatannya', () async {
    await repo.deleteGroup('demo-jogja');
    expect(
      await db.query('expenses', where: "group_id = 'demo-jogja'"),
      isEmpty,
    );
    expect(await repo.loadAll(), hasLength(2));
  });

  testWidgets('beranda → grup → saldo → tandai lunas', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const PatunganApp(),
      ),
    );
    // layar pembuka: logo dimuat dulu (butuh waktu nyata), lalu animasi ±1,5 detik
    await tester.runAsync(
      () => Future.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 2200));
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Liburan Jogja'), findsOneWidget);
    expect(find.text('Lunas'), findsOneWidget);

    await tester.tap(find.text('Kos Melati 3B'));
    await tester.runAsync(
      () => Future.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Token listrik'), findsOneWidget);

    await tester.tap(find.text('Saldo'));
    await tester.pumpAndSettle();
    expect(find.text('Siapa transfer ke siapa'), findsOneWidget);

    final before = (await repo.load('demo-kos')).transfers.length;
    await tester.runAsync(() async {
      await tester.tap(find.text('Tandai lunas').first);
      await Future.delayed(const Duration(milliseconds: 300));
    });
    await tester.pumpAndSettle();
    final after = (await tester.runAsync(() => repo.load('demo-kos')))!;
    expect(after.transfers.length, before - 1);
  });
}
