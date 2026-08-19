import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'data/app_settings.dart';
import 'data/collection_repository.dart';
import 'screens/root_shell.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  final box = await Hive.openBox<Map>(CollectionRepository.boxName);
  final settingsBox = await Hive.openBox(AppSettings.boxName);
  await initializeDateFormatting('tr_TR', null);

  runApp(CollectorsNotebookApp(
    repository: CollectionRepository(box),
    settings: AppSettings(settingsBox),
  ));
}

/// Koleksiyoner Kayıt Defteri — kitap, Lego, Hot Wheels ve muhtelif koleksiyon
/// parçalarının kalıcı olarak takip edildiği mobil uygulama.
class CollectorsNotebookApp extends StatelessWidget {
  final CollectionRepository repository;
  final AppSettings settings;

  const CollectorsNotebookApp({super.key, required this.repository, required this.settings});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Koleksiyoner Defterim',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      locale: const Locale('tr', 'TR'),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('tr', 'TR')],
      home: RootShell(repository: repository, settings: settings),
    );
  }
}
