import 'package:flutter/material.dart';
import 'package:playlist_maker/view/home_screen.dart';
import 'package:playlist_maker/view/login_screen.dart';
import 'package:playlist_maker/view/onboarding_screen.dart';
import 'package:playlist_maker/view_model/onboarding_provider.dart';
import 'package:playlist_maker/model/authentication_service.dart';
import 'package:provider/provider.dart';
class DecideScreen extends StatelessWidget {
  const DecideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    var provider = context.watch<OnboardingProvider>();
    var auth = AuthenticationService();

    return FutureBuilder<bool>(
      future: auth.loadLoginStatus(), // async call
      builder: (context, snapshot) {
        if (!provider.isPrefsLoaded || !snapshot.hasData) {
          // Waiting for prefs or login status
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        bool isLoggedIn = snapshot.data!;
        if (!provider.isOnboardingSeen && !isLoggedIn) {
          return const OnboardingScreen();
        }
        if (!isLoggedIn) {
          return LoginScreen();
        }
        return const HomeScreen();
      },
    );
  }
}
