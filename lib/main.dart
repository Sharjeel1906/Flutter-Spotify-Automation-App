import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:playlist_maker/view/splash_screen.dart'; // your separate splash screen
import 'package:playlist_maker/view_model/auth_provider.dart';
import 'package:playlist_maker/view_model/database_provider.dart';
import 'package:playlist_maker/view_model/navigation_provider.dart';
import 'package:playlist_maker/view_model/onboarding_provider.dart';
import 'package:playlist_maker/view_model/regions_provider.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  final authProvider = AuthProvider();
  await authProvider.loadSpotifySessionOnStart();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => RegionsProvider()),
        ChangeNotifierProvider(create: (_) => NavigationProvider()),
        ChangeNotifierProvider(create: (_) => DatabaseProvider()),
        ChangeNotifierProvider(create: (_) => OnboardingProvider()..loadPrefs()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BillSpot',
      home: SplashScreen(), // start with your SplashScreen
    );
  }
}
