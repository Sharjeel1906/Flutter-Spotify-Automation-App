import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreDatabase {
  /// Save playlist info to Firestore
  Future<void> savePlaylistToFirestore({
    required String name,
    required String date,
    required String region,
    int songCount = 0, // pass number of songs added to this playlist
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final playlistRef = FirebaseFirestore.instance.collection('playlists').doc();
    final userRef = FirebaseFirestore.instance.collection('users').doc(user.uid);
    final batch = FirebaseFirestore.instance.batch();
    // 1️⃣ Create playlist
    batch.set(playlistRef, {
      'name': name,
      'date': date,
      'region': region,
      'songCount': songCount,
      'userId': user.uid,
      'createdAt': FieldValue.serverTimestamp(),
    });
    // 2️⃣ Update user stats
    batch.set(
      userRef,
      {
        'playlistCount': FieldValue.increment(1),
        'songCount': FieldValue.increment(songCount),
        'regionsChosen': FieldValue.arrayUnion([region]), // adds region uniquely
      },
      SetOptions(merge: true),
    );

    // 3️⃣ Commit batch
    await batch.commit();
  }

  /// Stream playlists for current user
  Stream<QuerySnapshot> getMyPlaylists() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const Stream.empty();

    return FirebaseFirestore.instance
        .collection('playlists')
        .where('userId', isEqualTo: user.uid)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  /// Delete a playlist from Firestore
  Future<void> deletePlaylist(String playlistId) async {
    await FirebaseFirestore.instance
        .collection('playlists')
        .doc(playlistId)
        .delete();
  }

  Stream<DocumentSnapshot> getUserStats() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const Stream.empty();
    return FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots();
  }
}
