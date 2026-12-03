import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart'
    show databaseFactoryFfiWebNoWebWorker;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/utils/date_utils.dart';
import 'database/app_database.dart';
import 'features/splash/boot_error_app.dart';
import 'models/app_settings.dart';
import 'models/user_profile.dart';
import 'providers/core_providers.dart';
import 'repositories/local/local_settings_repository.dart';
import 'repositories/local/local_user_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  try {
    const clock = JakartaClock();
    // Versi web (demo portofolio): SQLite berjalan lewat WebAssembly di browser.
    final db = kIsWeb
        ? await AppDatabase.open(
            clock: clock,
            factory: databaseFactoryFfiWebNoWebWorker,
            path: 'finora.db')
        : await AppDatabase.open(clock: clock);

    // Muat preferensi & sesi lebih dulu agar tema langsung benar
    // (tanpa kedipan) saat aplikasi pertama kali tampil.
    final settings =
        AppSettings.fromMap(await LocalSettingsRepository(db).getAll());
    UserProfile? user;
    final sessionId = settings.sessionUserId;
    if (sessionId != null) {
      user = await LocalUserRepository(db).findById(sessionId);
    }

    runApp(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(clock),
          initialSettingsProvider.overrideWithValue(settings),
          initialUserProvider.overrideWithValue(user),
        ],
        child: const FinoraApp(),
      ),
    );
  } catch (error) {
    runApp(BootErrorApp(error: error));
  }
}
