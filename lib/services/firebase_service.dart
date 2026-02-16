import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/user_model.dart';
import '../models/event_model.dart';
import '../models/reservation_model.dart';
import '../models/ticket_model.dart';

class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Auth
  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<User?> signInWithEmail(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential.user;
    } on FirebaseAuthException {
      rethrow;
    }
  }

  Future<User?> signUpWithEmail(String email, String password) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await _createUserDocument(credential.user);
      return credential.user;
    } on FirebaseAuthException {
      rethrow;
    }
  }

  Future<User?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null;

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      await _createUserDocument(userCredential.user);
      return userCredential.user;
    } on FirebaseAuthException {
      rethrow;
    }
  }

  Future<void> signOut() async {
    await Future.wait([_auth.signOut(), _googleSignIn.signOut()]);
  }

  Future<void> _createUserDocument(User? user) async {
    if (user == null) return;

    final userDoc = _firestore.collection('users').doc(user.uid);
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
  }

  // User
  Future<UserModel?> getUserData(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return UserModel.fromFirestore(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<void> updateUserData(String uid, Map<String, dynamic> data) async {
    await _firestore.collection('users').doc(uid).update(data);
  }

  // Events CRUD
  CollectionReference<Map<String, dynamic>> get _eventsCollection =>
      _firestore.collection('events');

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
      return null;
    }
  }

  Future<void> createEvent(EventModel event) async {
    await _eventsCollection.doc(event.id).set(event.toFirestore());
  }

  Future<void> updateEvent(String id, Map<String, dynamic> data) async {
    await _eventsCollection.doc(id).update(data);
  }

  Future<void> deleteEvent(String id) async {
    await _eventsCollection.doc(id).delete();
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
      return [];
    }
  }

  // Reservations CRUD
  CollectionReference<Map<String, dynamic>> get _reservationsCollection =>
      _firestore.collection('reservations');

  Future<String> createReservation(ReservationModel reservation) async {
    final docRef = _reservationsCollection.doc();
    await docRef.set(reservation.copyWith(id: docRef.id).toFirestore());
    return docRef.id;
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
      return null;
    }
  }

  Future<void> updateReservationStatus(
    String id,
    ReservationStatus status,
  ) async {
    await _reservationsCollection.doc(id).update({
      'status': status.name,
      if (status == ReservationStatus.confirmed)
        'confirmedAt': DateTime.now().toIso8601String(),
      if (status == ReservationStatus.cancelled)
        'cancelledAt': DateTime.now().toIso8601String(),
    });
  }

  // Tickets CRUD
  CollectionReference<Map<String, dynamic>> get _ticketsCollection =>
      _firestore.collection('tickets');

  Future<void> createTicket(TicketModel ticket) async {
    await _ticketsCollection.doc(ticket.id).set(ticket.toFirestore());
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
      return null;
    }
  }

  Future<void> markTicketAsUsed(String id) async {
    await _ticketsCollection.doc(id).update({'isUsed': true});
  }
}
