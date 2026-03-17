import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod/riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'firebase_options.dart';

import 'package:tokyo_trip_planner/screens/login_screen.dart';
import 'package:tokyo_trip_planner/theme/app_theme.dart';

base class LoggerObserver extends ProviderObserver {
  @override
  void didAddProvider(ProviderObserverContext context, Object? value) {
    print(
      'RIVERPOD: Provider ${context.provider.runtimeType} added with $value',
    );
  }

  @override
  void didUpdateProvider(
    ProviderObserverContext context,
    Object? previousValue,
    Object? newValue,
  ) {
    print(
      'RIVERPOD: Provider ${context.provider.runtimeType} updated: $previousValue -> $newValue',
    );
  }

  @override
  void didDisposeProvider(ProviderObserverContext context) {
    print('RIVERPOD: Provider ${context.provider.runtimeType} disposed');
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  print('@@@ App starting: JKC8 VERSION 2 @@@');

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await initializeDateFormatting();
  runApp(ProviderScope(observers: [LoggerObserver()], child: const MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JKC8 | Japan Travel App',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('zh', 'TW'), Locale('en', 'US')],
      home: const LoginScreen(),
    );
  }
}
