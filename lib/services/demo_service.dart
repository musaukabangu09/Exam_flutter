import '../models/user_model.dart';
import '../models/event_model.dart';
import '../models/reservation_model.dart';
import '../models/ticket_model.dart';

/// Service de démonstration qui permet à l'application de fonctionner
/// sans configuration Firebase (pour le développement web local)
class DemoService {
  static final DemoService _instance = DemoService._internal();
  factory DemoService() => _instance;
  DemoService._internal();

  static final DateTime _now = DateTime.now();

  // Données de démonstration
  static final List<EventModel> _demoEvents = [
    EventModel(
      id: 'demo_event_1',
      title: 'Concert de Jazz',
      description: 'Une soirée exceptionnelle de jazz avec des artistes internationaux.',
      location: 'Salle Pleyel, Paris',
      date: _now.add(const Duration(days: 7)),
      category: 'Musique',
      price: 45.0,
      imageUrl: 'https://images.unsplash.com/photo-1514320291840-2e0a9bf2a9ae?w=800',
      availableSeats: 150,
      totalSeats: 200,
      organizerId: 'demo_organizer',
      createdAt: _now,
      isActive: true,
    ),
    EventModel(
      id: 'demo_event_2',
      title: 'Festival de Tech',
      description: 'Découvrez les dernières innovations technologiques.',
      location: 'Paris Expo Porte de Versailles',
      date: _now.add(const Duration(days: 14)),
      category: 'Technologie',
      price: 99.0,
      imageUrl: 'https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=800',
      availableSeats: 500,
      totalSeats: 500,
      organizerId: 'demo_organizer',
      createdAt: _now,
      isActive: true,
    ),
    EventModel(
      id: 'demo_event_3',
      title: 'Match de Football',
      description: 'Match amical entre équipes européennes.',
      location: 'Stade de France',
      date: _now.add(const Duration(days: 3)),
      category: 'Sport',
      price: 75.0,
      imageUrl: 'https://images.unsplash.com/photo-1574629810360-7efbbe195018?w=800',
      availableSeats: 1000,
      totalSeats: 1000,
      organizerId: 'demo_organizer',
      createdAt: _now,
      isActive: true,
    ),
    EventModel(
      id: 'demo_event_4',
      title: 'Exposition d\'Art',
      description: 'Oeuvres contemporaines de artistes émergents.',
      location: 'Musée du Louvre',
      date: _now.add(const Duration(days: 21)),
      category: 'Art',
      price: 25.0,
      imageUrl: 'https://images.unsplash.com/photo-1531243269054-5ebf6f34081e?w=800',
      availableSeats: 200,
      totalSeats: 200,
      organizerId: 'demo_organizer',
      createdAt: _now,
      isActive: true,
    ),
    EventModel(
      id: 'demo_event_5',
      title: 'Théâtre - Hamlet',
      description: 'La célèbre pièce de Shakespeare dans une nouvelle interprétation.',
      location: 'Comédie-Française',
      date: _now.add(const Duration(days: 10)),
      category: 'Théâtre',
      price: 55.0,
      imageUrl: 'https://images.unsplash.com/photo-1503095396549-807759245b35?w=800',
      availableSeats: 80,
      totalSeats: 80,
      organizerId: 'demo_organizer',
      createdAt: _now,
      isActive: true,
    ),
  ];

  final List<ReservationModel> _demoReservations = [];
  final List<TicketModel> _demoTickets = [];

  UserModel? _currentUser;

  // Events
  Future<List<EventModel>> getAllEvents() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _demoEvents;
  }

  Future<List<EventModel>> getUpcomingEvents() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _demoEvents.where((e) => e.date.isAfter(_now)).toList();
  }

  Future<EventModel?> getEventById(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    try {
      return _demoEvents.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<List<EventModel>> getEventsByCategory(String category) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _demoEvents.where((e) => e.category == category).toList();
  }

  // Auth (simulation)
  Future<UserModel?> signInWithEmail(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1));
    // Simuler une connexion réussie
    _currentUser = UserModel(
      id: 'demo_user_1',
      email: email,
      displayName: email.split('@').first,
      createdAt: DateTime.now(),
    );
    return _currentUser;
  }

  Future<UserModel?> signUpWithEmail(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1));
    _currentUser = UserModel(
      id: 'demo_user_${DateTime.now().millisecondsSinceEpoch}',
      email: email,
      displayName: email.split('@').first,
      createdAt: DateTime.now(),
    );
    return _currentUser;
  }

  Future<void> signOut() async {
    await Future.delayed(const Duration(milliseconds: 300));
    _currentUser = null;
  }

  UserModel? get currentUser => _currentUser;

  Stream<UserModel?> get authStateChanges {
    return Stream.periodic(const Duration(milliseconds: 100), (count) {
      return _currentUser;
    });
  }

  // Reservations
  Future<String> createReservation(ReservationModel reservation) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final id = 'demo_reservation_${DateTime.now().millisecondsSinceEpoch}';
    final newReservation = reservation.copyWith(id: id);
    _demoReservations.add(newReservation);
    
    // Créer automatiquement un ticket
    final ticketNumber = _demoTickets.length + 1;
    final ticket = TicketModel(
      id: 'demo_ticket_${DateTime.now().millisecondsSinceEpoch}',
      reservationId: id,
      eventId: reservation.eventId,
      userId: reservation.userId,
      ticketCode: 'DEMO-$ticketNumber',
      ticketNumber: ticketNumber,
      createdAt: DateTime.now(),
      isUsed: false,
    );
    _demoTickets.add(ticket);
    
    return id;
  }

  Future<List<ReservationModel>> getUserReservations(String userId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _demoReservations.where((r) => r.userId == userId).toList();
  }

  // Tickets
  Future<List<TicketModel>> getUserTickets(String userId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _demoTickets.where((t) => t.userId == userId).toList();
  }

  Future<TicketModel?> getTicketByCode(String code) async {
    await Future.delayed(const Duration(milliseconds: 200));
    try {
      return _demoTickets.firstWhere((t) => t.ticketCode == code);
    } catch (_) {
      return null;
    }
  }

  Future<void> markTicketAsUsed(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final index = _demoTickets.indexWhere((t) => t.id == id);
    if (index != -1) {
      final oldTicket = _demoTickets[index];
      _demoTickets[index] = TicketModel(
        id: oldTicket.id,
        reservationId: oldTicket.reservationId,
        eventId: oldTicket.eventId,
        userId: oldTicket.userId,
        ticketCode: oldTicket.ticketCode,
        ticketNumber: oldTicket.ticketNumber,
        createdAt: oldTicket.createdAt,
        isUsed: true,
      );
    }
  }

  // User
  Future<UserModel?> getUserData(String uid) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _currentUser;
  }

  Future<void> updateUserData(String uid, Map<String, dynamic> data) async {
    await Future.delayed(const Duration(milliseconds: 300));
    if (_currentUser != null && _currentUser!.id == uid) {
      // Simuler la mise à jour
    }
  }
}
