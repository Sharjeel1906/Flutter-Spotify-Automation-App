import 'package:flutter/material.dart';

import '../view/home_screen.dart';
import '../view/profile_screen.dart';
import '../view/regions_screen.dart';

class NavigationProvider with ChangeNotifier {
  int _currentIndex = 0;
  int get currentIndex => _currentIndex;

  void onItemTapped(BuildContext context, int index) {
    _currentIndex = index;
    notifyListeners();

    // Navigate to corresponding screen
    if (index == 0) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => HomeScreen()),
      );
    } else if (index == 1) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => RegionsScreen()),
      );
    } else if (index == 2) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ProfileScreen()),
      );
    }
  }
}
