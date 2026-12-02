import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/database.dart';
import 'data/demo_seed.dart';
import 'data/repository.dart';
import 'providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  await initializeDateFormatting('id');

  try {
    final db = await AppDatabase.open();
    final repo = Repository(db);
    if (await repo.getSetting('seeded') == null) {
      await DemoSeeder(repo).seed();
      await repo.setSetting('seeded', '1');
    }
    final dark = (await repo.getSetting('dark')) == '1';

    runApp(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          initialDarkProvider.overrideWithValue(dark),
        ],
        child: const PatunganApp(),
      ),
    );
  } catch (error) {
    runApp(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Patungan gagal dibuka.\n\n$error',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
