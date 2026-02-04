import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnboardingProvider extends ChangeNotifier {
  final PageController pageController = PageController();

  int currentPage = 0;
  bool isOnboardingSeen = false;
  bool isPrefsLoaded = false;

  Future<void> loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    isOnboardingSeen = prefs.getBool("isOnboardingSeen") ?? false;
    isPrefsLoaded = true;  // new flag
    notifyListeners();
  }


  void onPageChanged(int index) {
    currentPage = index;
    notifyListeners();
  }

  Future<void> finishOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool("isOnboardingSeen", true);
    isOnboardingSeen = true;
    notifyListeners();
  }
}
