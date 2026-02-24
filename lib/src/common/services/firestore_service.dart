import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:logger/logger.dart';

class FirestoreService {
  // Singleton pattern
  FirestoreService._internal();
  static final FirestoreService _instance = FirestoreService._internal();
  factory FirestoreService() => _instance;

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final _log = Logger();

  // Save user profile
  Future<void> saveUserProfile(String uid, Map<String, dynamic> data) async {
    try {
      await _db.collection('users').doc(uid).set(data, SetOptions(merge: true));
      _log.i('User profile saved for $uid');
    } catch (e) {
      _log.e('Error saving user profile: $e');
    }
  }

  // Get user display name from profile (one-time read)
  Future<String?> getUserName(String uid) async {
    try {
      final doc = await _db.collection('users').doc(uid).get();
      return doc.data()?['name'] as String?;
    } catch (e) {
      _log.e('Error getting user name: $e');
      return null;
    }
  }

  // Check if user exists
  Future<bool> checkUserExists(String uid) async {
    try {
      final doc = await _db.collection('users').doc(uid).get();
      return doc.exists;
    } catch (e) {
      _log.e('Error checking user existence: $e');
      return false;
    }
  }

  // Get user profile
  Stream<DocumentSnapshot> getUserProfile(String uid) {
    return _db.collection('users').doc(uid).snapshots();
  }

  // Get game favorites
  Stream<QuerySnapshot> getFavorites(String uid) {
    return _db.collection('users').doc(uid).collection('favorites').snapshots();
  }

  // Toggle favorite
  Future<void> toggleFavorite(
    String uid,
    int gameId,
    Map<String, dynamic> gameData,
  ) async {
    try {
      final docRef = _db
          .collection('users')
          .doc(uid)
          .collection('favorites')
          .doc(gameId.toString());

      final doc = await docRef.get();
      if (doc.exists) {
        await docRef.delete();
        _log.i('Game $gameId removed from favorites for $uid');
      } else {
        await docRef.set(gameData);
        _log.i('Game $gameId added to favorites for $uid');
      }
    } catch (e) {
      _log.e('Error toggling favorite for game $gameId: $e');
      rethrow;
    }
  }
}
