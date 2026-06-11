import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Service for persisting user favorites to Firestore.
/// Favorites are stored as a subcollection under each user document.
class FavoritesService {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  FavoritesService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  String? get _uid => _auth.currentUser?.uid;

  CollectionReference<Map<String, dynamic>> get _favoritesRef {
    return _firestore
        .collection('users')
        .doc(_uid)
        .collection('favorites');
  }

  /// Returns a real-time stream of favorite property IDs for the current user.
  Stream<Set<String>> get favoritesStream {
    if (_uid == null) return Stream.value({});
    return _favoritesRef.snapshots().map(
          (snap) => snap.docs.map((doc) => doc.id).toSet(),
        );
  }

  /// Load all favorite property IDs once.
  Future<Set<String>> getFavorites() async {
    if (_uid == null) return {};
    final snap = await _favoritesRef.get();
    return snap.docs.map((doc) => doc.id).toSet();
  }

  /// Add a property to favorites.
  Future<void> addFavorite(String propertyId) async {
    if (_uid == null) return;
    await _favoritesRef.doc(propertyId).set({
      'addedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Remove a property from favorites.
  Future<void> removeFavorite(String propertyId) async {
    if (_uid == null) return;
    await _favoritesRef.doc(propertyId).delete();
  }

  /// Toggle a property's favorite status.
  Future<bool> toggleFavorite(String propertyId) async {
    if (_uid == null) return false;
    final doc = await _favoritesRef.doc(propertyId).get();
    if (doc.exists) {
      await removeFavorite(propertyId);
      return false;
    } else {
      await addFavorite(propertyId);
      return true;
    }
  }
}
