import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'providers/sales_providers.dart';
import 'repositories/memory_ticket_repository.dart';
import 'repositories/sqlite_ticket_repository.dart';
import 'repositories/ticket_repository.dart';
import 'screens/home_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Türkçe tarih/para biçimlendirmesi için yerel ayar verisini yükle.
  await initializeDateFormatting('tr_TR');

  final repository = await _openRepository();

  runApp(
    ProviderScope(
      overrides: [
        ticketRepositoryProvider.overrideWithValue(repository),
      ],
      child: const BiletTakipApp(),
    ),
  );
}

/// Cihazda kalıcı olan SQLite deposunu açar; beklenmedik bir sorun olursa
/// uygulamanın yine de çalışabilmesi için bellek deposuna düşer.
Future<TicketRepository> _openRepository() async {
  try {
    return await SqliteTicketRepository.open();
  } catch (_) {
    return MemoryTicketRepository();
  }
}

class BiletTakipApp extends StatelessWidget {
  const BiletTakipApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bilet Takip',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(Brightness.light),
      darkTheme: buildAppTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      scrollBehavior: const _NoStretchScrollBehavior(),
      locale: const Locale('tr'),
      supportedLocales: const [Locale('tr'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const HomeShell(),
    );
  }
}

class _NoStretchScrollBehavior extends MaterialScrollBehavior {
  const _NoStretchScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
}
