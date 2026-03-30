import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'controllers/account_controller.dart';
import 'controllers/anime_controller.dart';
import 'controllers/auth_controller.dart';
import 'controllers/tracking_controller.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';
import 'services/account_service.dart';
import 'services/anime_service.dart';
import 'services/auth_service.dart';
import 'services/tracking_service.dart';
import 'views/shared/auth_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const AnipediaApp());
}

class AnipediaApp extends StatelessWidget {
  const AnipediaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(create: (_) => AuthService()),
        Provider(create: (_) => AnimeService()),
        Provider(create: (_) => TrackingService()),
        Provider(create: (_) => AccountService()),
        ChangeNotifierProvider(
          create: (context) =>
              AuthController(authService: context.read<AuthService>()),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              AnimeController(animeService: context.read<AnimeService>()),
        ),
        ChangeNotifierProvider(
          create: (context) => TrackingController(
            trackingService: context.read<TrackingService>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              AccountController(accountService: context.read<AccountService>()),
        ),
      ],
      child: MaterialApp(
        title: 'Anipedia',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const AuthGate(),
      ),
    );
  }
}
