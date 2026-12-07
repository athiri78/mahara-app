import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'screens/home.dart';
import 'screens/onboarding.dart';
import 'state.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();
  state.load();
  runApp(ChangeNotifierProvider.value(value: state, child: const MaharaApp()));
}

const kNavy = Color(0xFF1B2A4E);
const kTeal = Color(0xFF0E9C8F);

class MaharaApp extends StatelessWidget {
  const MaharaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return MaterialApp(
      title: 'Mahara',
      debugShowCheckedModeBanner: false,
      locale: Locale(state.lang),
      supportedLocales: const [Locale('fr'), Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: kTeal, primary: kTeal, secondary: kNavy),
        appBarTheme: const AppBarTheme(backgroundColor: kNavy, foregroundColor: Colors.white),
      ),
      // Sur un grand écran (site web), l'application garde un format de téléphone centré.
      builder: (context, child) => ColoredBox(
        color: const Color(0xFFE8EEF2),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: child,
          ),
        ),
      ),
      home: !state.loaded
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : state.me == null
              ? const OnboardingScreen()
              : const HomeScreen(),
    );
  }
}
