import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app_state.dart';
import 'screens/welcome_screen.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = AppSettings();
  await settings.load();
  runApp(KardiyoApp(settings: settings));
}

class KardiyoApp extends StatefulWidget {
  const KardiyoApp({super.key, required this.settings});
  final AppSettings settings;

  @override
  State<KardiyoApp> createState() => _KardiyoAppState();
}

class _KardiyoAppState extends State<KardiyoApp> {
  final PatientState _patient = PatientState();
  final ValueNotifier<int> _tab = ValueNotifier<int>(0);

  @override
  void dispose() {
    _patient.dispose();
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.settings;
    return AppScope(
      settings: s,
      patient: _patient,
      tab: _tab,
      child: ListenableBuilder(
        listenable: s,
        builder: (context, _) => MaterialApp(
          title: 'Kardiyo MLP',
          debugShowCheckedModeBanner: false,
          themeMode: s.themeMode,
          theme: buildTheme(dark: false, highContrast: s.highContrast),
          darkTheme: buildTheme(dark: true, highContrast: s.highContrast),
          locale: Locale(s.english ? 'en' : 'tr'),
          supportedLocales: const [Locale('tr'), Locale('en')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (context, child) {
            final mq = MediaQuery.of(context);
            final system = mq.textScaler.scale(1);
            final scale = (system * s.textScale).clamp(1.0, 2.2).toDouble();
            return MediaQuery(
              data: mq.copyWith(textScaler: TextScaler.linear(scale)),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: const WelcomeScreen(),
        ),
      ),
    );
  }
}
