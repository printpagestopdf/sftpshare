import 'package:material_ui/material_ui.dart';
import 'package:sftpshare/utils.dart';
import 'package:sftpshare/share_page.dart';
import 'package:sftpshare/settings_page.dart';
import 'package:sftpshare/theme.dart';
import 'package:provider/provider.dart';
import 'l10n/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  InitialShares sh = InitialShares();
  SettingsPageProvider sp = SettingsPageProvider();
  if (await initPrefs()) {
    sh.initShareListener();
    sp.setPrefsInitialized();
  }
  clearCache();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => sh),
        ChangeNotifierProvider(create: (_) => sp), //SettingsPageProvider()),
      ],
      child: const ShareApp(),
    ),
  );
}

class ShareApp extends StatefulWidget {
  const ShareApp({super.key});

  @override
  State<ShareApp> createState() => _ShareAppState();
}

class _ShareAppState extends State<ShareApp> {
  String _initialRoute = '/loading';

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final route = WidgetsBinding.instance.platformDispatcher.defaultRouteName;

      setState(() {
        _initialRoute = route;
      });
    });

    setState(() {
      _initialRoute = "/";
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: _initialRoute,
      localizationsDelegates: [
        AppLocalizations.delegate, // Add this line
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: [
        Locale('en'), // English
        Locale('de'), // German
      ],
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      routes: {
        '/': (context) => const LoadingPage(),
        '/loading': (context) => const LoadingPage(),
        '/sharing': (context) => const SharePage(),
        '/settings': (context) => const SettingsPage(),
      },
    );
  }
}

class LoadingPage extends StatelessWidget {
  const LoadingPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
      backgroundColor: Colors.white,
    );
  }
}
