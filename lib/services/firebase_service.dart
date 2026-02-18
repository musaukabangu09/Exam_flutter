import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../models/event_model.dart';
import '../models/reservation_model.dart';
import '../models/ticket_model.dart';

class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  FirebaseAuth? _auth;
  GoogleSignIn? _googleSignIn;
  FirebaseFirestore? _firestore;
  
  bool _isInitialized = false;

  FirebaseAuth get auth {
    if (_auth == null) {
      // En mode web sans Firebase, retourner une instance factice
      _auth = FirebaseAuth.instance;
    }
    return _auth!;
  }

  GoogleSignIn get googleSignIn {
    _googleSignIn ??= GoogleSignIn();
    return _googleSignIn!;
  }

  FirebaseFirestore get firestore {
    if (_firestore == null) {
      _firestore = FirebaseFirestore.instance;
    }
    return _firestore!;
  }

  void setInitialized(bool value) {
    _isInitialized = value;
  }

  // Auth
  Stream<User?> get authStateChanges {
    try {
      if (_auth == null) return const Stream.empty();
      return _auth!.authStateChanges();
    } catch (e) {
      if (kDebugMode) debugPrint('Erreur authStateChanges: $e');
      return const Stream.empty();
    }
  }

  User? get currentUser {
    try {
      return _auth?.currentUser;
    } catch (e) {
      return null;
    }
  }

  Future<User?> signInWithEmail(String email, String password) async {
    try {
      final credential = await auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential.user;
    } on FirebaseAuthException {
      rethrow;
    } catch (e) {
      if (kDebugMode) debugPrint('Erreur signInWithEmail: $e');
      return null;
    }
  }

  Future<User?> signUpWithEmail(String email, String password) async {
    try {
      final credential = await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await _createUserDocument(credential.user);
      return credential.user;
    } on FirebaseAuthException {
      rethrow;
    } catch (e) {
      if (kDebugMode) debugPrint('Erreur signUpWithEmail: $e');
      return null;
    }
  }

  Future<User?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
      if (googleUser == null) return null;

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await auth.signInWithCredential(credential);
      await _createUserDocument(userCredential.user);
      return userCredential.user;
    } on FirebaseAuthException {
      rethrow;
    } catch (e) {
      if (kDebugMode) debugPrint('Erreur signInWithGoogle: $e');
      return null;
    }
  }

  Future<void> signOut() async {
    try {
      await Future.wait([auth.signOut(), googleSignIn.signOut()]);
    } catch (e) {
      if (kDebugMode) debugPrint('Erreur signOut: $e');
    }
  }

  Future<void> _createUserDocument(User? user) async {
    if (user == null) return;

    try {
      final userDoc = firestore.collection('users').doc(user.uid);
      final docSnapshot = await userDoc.get();

      if (!docSnapshot.exists) {
        await userDoc.set({
          'email': user.email,
          'displayName': user.displayName,
          'photoURL': user.photoURL,
          'createdAt': DateTime.now().toIso8601String(),
          'favoriteEvents': [],
        });
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Erreur _createUserDocument: $e');
    }
  }

  // User
  Future<UserModel?> getUserData(String uid) async {
    try {
      final doc = await firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return UserModel.fromFirestore(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      if (kDebugMode) debugPrint('Erreur getUserData: $e');
      return null;
    }
  }

  Future<void> updateUserData(String uid, Map<String, dynamic> data) async {
    try {
      await firestore.collection('users').doc(uid).update(data);
    } catch (e) {
      if (kDebugMode) debugPrint('Erreur updateUserData: $e');
    }
  }

  // Events CRUD
  CollectionReference<Map<String, dynamic>> get _eventsCollection =>
      firestore.collection('events');

  Future<List<EventModel>> getAllEvents() async {
    try {
      final snapshot = await _eventsCollection
          .where('isActive', isEqualTo: true)
          .orderBy('date', descending: false)
          .get();
      return snapshot.docs
          .map((doc) => EventModel.fromFirestore(doc.data(), doc.id))
          .toList();
    } catch (e) {
      if (kDebugMode) debugPrint('Erreur getAllEvents: $e');
      return [];
    }
  }

  Future<List<EventModel>> getUpcomingEvents() async {
    try {
      final now = DateTime.now().toIso8601String();
      final snapshot = await _eventsCollection
          .where('isActive', isEqualTo: true)
          .where('date', isGreaterThan: now)
          .orderBy('date', descending: false)
          .get();
      return snapshot.docs
          .map((doc) => EventModel.fromFirestore(doc.data(), doc.id))
          .toList();
    } catch (e) {
      if (kDebugMode) debugPrint('Erreur getUpcomingEvents: $e');
      return [];
    }
  }

  Future<EventModel?> getEventById(String id) async {
    try {
      final doc = await _eventsCollection.doc(id).get();
      if (doc.exists) {
        return EventModel.fromFirestore(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      if (kDebugMode) debugPrint('Erreur getEventById: $e');
      return null;
    }
  }

  Future<void> createEvent(EventModel event) async {
    try {
      await _eventsCollection.doc(event.id).set(event.toFirestore());
    } catch (e) {
      if (kDebugMode) debugPrint('Erreur createEvent: $e');
    }
  }

  Future<void> updateEvent(String id, Map<String, dynamic> data) async {
    try {
      await _eventsCollection.doc(id).update(data);
    } catch (e) {
      if (kDebugMode) debugPrint('Erreur updateEvent: $e');
    }
  }

  Future<void> deleteEvent(String id) async {
    try {
      await _eventsCollection.doc(id).delete();
    } catch (e) {
      if (kDebugMode) debugPrint('Erreur deleteEvent: $e');
    }
  }

  Future<List<EventModel>> getEventsByCategory(String category) async {
    try {
      final snapshot = await _eventsCollection
          .where('category', isEqualTo: category)
          .where('isActive', isEqualTo: true)
          .orderBy('date', descending: false)
          .get();
      return snapshot.docs
          .map((doc) => EventModel.fromFirestore(doc.data(), doc.id))
          .toList();
    } catch (e) {
      if (kDebugMode) debugPrint('Erreur getEventsByCategory: $e');
      return [];
    }
  }

  // Reservations CRUD
  CollectionReference<Map<String, dynamic>> get _reservationsCollection =>
      firestore.collection('reservations');

  Future<String> createReservation(ReservationModel reservation) async {
    try {
      final docRef = _reservationsCollection.doc();
      await docRef.set(reservation.copyWith(id: docRef.id).toFirestore());
      return docRef.id;
    } catch (e) {
      if (kDebugMode) debugPrint('Erreur createReservation: $e');
      return '';
    }
  }

  Future<List<ReservationModel>> getUserReservations(String userId) async {
    try {
      final snapshot = await _reservationsCollection
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();
      return snapshot.docs
          .map((doc) => ReservationModel.fromFirestore(doc.data(), doc.id))
          .toList();
    } catch (e) {
      if (kDebugMode) debugPrint('Erreur getUserReservations: $e');
      return [];
    }
  }

  Future<ReservationModel?> getReservationById(String id) async {
    try {
      final doc = await _reservationsCollection.doc(id).get();
      if (doc.exists) {
        return ReservationModel.fromFirestore(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      if (kDebugMode) debugPrint('Erreur getReservationById: $e');
      return null;
    }
  }

  Future<void> updateReservationStatus(
    String id,
    ReservationStatus status,
  ) async {
    try {
      await _reservationsCollection.doc(id).update({
        'status': status.name,
        if (status == ReservationStatus.confirmed)
          'confirmedAt': DateTime.now().toIso8601String(),
        if (status == ReservationStatus.cancelled)
          'cancelledAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      if (kDebugMode) debugPrint('Erreur updateReservationStatus: $e');
    }
  }

  // Tickets CRUD
  CollectionReference<Map<String, dynamic>> get _ticketsCollection =>
      firestore.collection('tickets');

  Future<void> createTicket(TicketModel ticket) async {
    try {
      await _ticketsCollection.doc(ticket.id).set(ticket.toFirestore());
    } catch (e) {
      if (kDebugMode) debugPrint('Erreur createTicket: $e');
    }
  }

  Future<List<TicketModel>> getUserTickets(String userId) async {
    try {
      final snapshot = await _ticketsCollection
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();
      return snapshot.docs
          .map((doc) => TicketModel.fromFirestore(doc.data(), doc.id))
          .toList();
    } catch (e) {
      if (kDebugMode) debugPrint('Erreur getUserTickets: $e');
      return [];
    }
  }

  Future<TicketModel?> getTicketByCode(String code) async {
    try {
      final snapshot = await _ticketsCollection
          .where('ticketCode', isEqualTo: code)
          .limit(1)
          .get();
      if (snapshot.docs.isNotEmpty) {
        return TicketModel.fromFirestore(
          snapshot.docs.first.data(),
          snapshot.docs.first.id,
        );
      }
      return null;
    } catch (e) {
      if (kDebugMode) debugPrint('Erreur getTicketByCode: $e');
      return null;
    }
  }

  Future<void> markTicketAsUsed(String id) async {
    try {
      await _ticketsCollection.doc(id).update({'isUsed': true});
    } catch (e) {
      if (kDebugMode) debugPrint('Erreur markTicketAsUsed: $e');
    }
  }
}
