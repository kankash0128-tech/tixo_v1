import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'constants/app_theme.dart';
import 'providers/game_provider.dart';
import 'providers/tournament_provider.dart';
import 'screens/splash_screen.dart';
import 'services/purchase_service.dart';
import 'services/sound_service.dart';

class TixoApp extends StatefulWidget {
  const TixoApp({super.key});

  @override
  State<TixoApp> createState() => _TixoAppState();
}

class _TixoAppState extends State<TixoApp> {
  late final PurchaseService _purchaseService;

  @override
  void initState() {
    super.initState();
    _purchaseService = PurchaseService();
    // Init both services — fire and forget; UI shows immediately
    SoundService.instance.init();
    _purchaseService.init();
  }

  @override
  void dispose() {
    _purchaseService.dispose();
    SoundService.instance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => GameProvider()),
        ChangeNotifierProvider(create: (_) => TournamentProvider()),
        // PurchaseService — pre-created so it survives rebuilds
        ChangeNotifierProvider<PurchaseService>.value(value: _purchaseService),
        // SoundService — expose singleton for settings UI to react to toggle
        ChangeNotifierProvider<SoundService>.value(value: SoundService.instance),
      ],
      child: MaterialApp(
        title: 'Tixo',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        home: const SplashScreen(),
      ),
    );
  }
}
