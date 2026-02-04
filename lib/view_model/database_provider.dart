import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../model/firestore_database.dart';

class DatabaseProvider extends ChangeNotifier {
  final FirestoreDatabase firestoreDatabase = FirestoreDatabase();

  String _userName = '';
  String _userEmail = '';

  String get userName => _userName;
  String get userEmail => _userEmail;

  // DatabaseProvider() {
  //   // Listen to auth state changes
  //   FirebaseAuth.instance.authStateChanges().listen((user) {
  //     if (user != null) {
  //       _userName = user.displayName ?? "No Name";
  //       _userEmail = user.email ?? "No Email";
  //     } else {
  //       _userName = "";
  //       _userEmail = "";
  //     }
  //     notifyListeners(); // automatically update UI
  //   });
  // }
  Future<void> refreshUser() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await user.reload(); // reload user data from Firebase
      final updatedUser = FirebaseAuth.instance.currentUser;
      _userName = updatedUser?.displayName ?? "No Name";
      _userEmail = updatedUser?.email ?? "No Email";
    } else {
      _userName = "";
      _userEmail = "";
    }
    notifyListeners();
  }

  void clearUserDetails() {
    _userName = "";
    _userEmail = "";
    notifyListeners();
  }

  /// Call FirestoreDatabase to save playlist
  Future<int> savePlaylist({
    required String name,
    required String date,
    required String region,
    int songCount = 0, // number of songs in this playlist
  }) async {
    try {
      await firestoreDatabase.savePlaylistToFirestore(
        name: name,
        date: date,
        region: region,
        songCount: songCount,
      );
      notifyListeners(); // optional if you want UI updates
      return 200;
    } catch (e) {
      debugPrint("Error saving playlist: $e");
      return 500;
    }
  }

  /// Get all playlists for current user
  Stream<QuerySnapshot<Object?>> getPlaylist() {
    return firestoreDatabase.getMyPlaylists();
  }

  /// Delete playlist
  Future<int> deletePlaylist(String playlistId) async {
    try {
      await firestoreDatabase.deletePlaylist(playlistId);
      notifyListeners();
      return 200;
    } catch (e) {
      debugPrint("Error deleting playlist: $e");
      return 500;
    }
  }

  /// Stream user stats for real-time UI updates
  Stream<DocumentSnapshot> getUserStats() {
    return firestoreDatabase.getUserStats();
  }
}
