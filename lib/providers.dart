import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import 'data/repository.dart';
import 'engine/ledger.dart';

/// Database dibuka di `main()` lalu di-override.
final databaseProvider = Provider<Database>(
  (ref) => throw UnimplementedError('databaseProvider belum di-override'),
);

final repositoryProvider = Provider<Repository>(
  (ref) => Repository(ref.watch(databaseProvider)),
);

final groupsProvider = FutureProvider<List<GroupLedger>>(
  (ref) => ref.watch(repositoryProvider).loadAll(),
);

final groupProvider = FutureProvider.family<GroupLedger, String>(
  (ref, id) => ref.watch(repositoryProvider).load(id),
);

/// Mode gelap awal yang dibaca sebelum aplikasi tampil.
final initialDarkProvider = Provider<bool>((ref) => false);

class DarkModeNotifier extends Notifier<bool> {
  @override
  bool build() => ref.watch(initialDarkProvider);

  Future<void> toggle() async {
    state = !state;
    await ref.read(repositoryProvider).setSetting('dark', state ? '1' : '0');
  }
}

final darkModeProvider = NotifierProvider<DarkModeNotifier, bool>(
  DarkModeNotifier.new,
);

/// Jalankan [action] lalu muat ulang grup [groupId] dan daftar grup.
Future<void> mutate(
  WidgetRef ref,
  String? groupId,
  Future<void> Function(Repository repo) action,
) async {
  await action(ref.read(repositoryProvider));
  if (groupId != null) ref.invalidate(groupProvider(groupId));
  ref.invalidate(groupsProvider);
}
