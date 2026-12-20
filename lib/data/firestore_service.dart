import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../domain/trip.dart';

/// Firestore real-time data source. Every user's records are isolated under
/// users/{Firebase Authentication UID}/trips/{trip document ID}.
class FirestoreService {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  FirestoreService({FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  String? get uid => _auth.currentUser?.uid;
  CollectionReference<Map<String, dynamic>>? get _trips => uid == null
      ? null
      : _firestore.collection('users').doc(uid).collection('trips');

  Stream<QuerySnapshot<Map<String, dynamic>>> watchTrips() {
    final collection = _trips;
    if (collection == null) return const Stream.empty();
    return collection.orderBy('startDate').snapshots();
  }

  Future<void> put(String documentId, Trip trip) async {
    final collection = _trips;
    if (collection == null) throw StateError('Sign in to Firebase before syncing.');
    await collection.doc(documentId).set({
      'title': trip.title,
      'destination': trip.destination,
      'startDate': trip.startDate,
      'endDate': trip.endDate,
      'notes': trip.notes,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> delete(String documentId) async {
    final collection = _trips;
    if (collection == null) throw StateError('Sign in to Firebase before syncing.');
    await collection.doc(documentId).delete();
  }

  Future<QuerySnapshot<Map<String, dynamic>>> fetch() async {
    final collection = _trips;
    if (collection == null) throw StateError('Sign in to Firebase before syncing.');
    return collection.get();
  }
}
