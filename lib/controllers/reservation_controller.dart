import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/reservation_model.dart';
import '../models/ticket_model.dart';
import '../models/event_model.dart';
import '../services/firebase_service.dart';

class ReservationController extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();

  List<ReservationModel> _reservations = [];
  List<TicketModel> _tickets = [];
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  List<ReservationModel> get reservations => _reservations;
  List<TicketModel> get tickets => _tickets;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  Future<void> loadUserReservations(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _reservations = await _firebaseService.getUserReservations(userId);
    } catch (e) {
      _errorMessage = 'Erreur lors du chargement des réservations';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadUserTickets(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _tickets = await _firebaseService.getUserTickets(userId);
    } catch (e) {
      _errorMessage = 'Erreur lors du chargement des tickets';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<String?> createReservation({
    required String eventId,
    required String userId,
    required EventModel event,
    required int numberOfTickets,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      // Vérifier la disponibilité des places
      if (event.availableSeats < numberOfTickets) {
        _errorMessage = 'Pas assez de places disponibles';
        _isLoading = false;
        notifyListeners();
        return null;
      }

      // Créer la réservation
      final totalPrice = event.price * numberOfTickets;
      final reservation = ReservationModel(
        id: '',
        eventId: eventId,
        userId: userId,
        numberOfTickets: numberOfTickets,
        totalPrice: totalPrice,
        status: ReservationStatus.confirmed,
        createdAt: DateTime.now(),
        confirmedAt: DateTime.now(),
      );

      final reservationId =
          await _firebaseService.createReservation(reservation);

      // Créer les tickets
      for (int i = 0; i < numberOfTickets; i++) {
        final ticketCode = _generateTicketCode(reservationId, i + 1);
        final ticket = TicketModel(
          id: const Uuid().v4(),
          reservationId: reservationId,
          eventId: eventId,
          userId: userId,
          ticketCode: ticketCode,
          ticketNumber: i + 1,
          createdAt: DateTime.now(),
        );
        await _firebaseService.createTicket(ticket);
      }

      // Mettre à jour le nombre de places disponibles
      final newAvailableSeats = event.availableSeats - numberOfTickets;
      await _firebaseService.updateEvent(eventId, {
        'availableSeats': newAvailableSeats,
      });

      _successMessage = 'Réservation confirmée ! $numberOfTickets billet(s) créé(s)';
      
      // Recharger les données
      await loadUserReservations(userId);
      await loadUserTickets(userId);

      _isLoading = false;
      notifyListeners();
      return reservationId;
    } catch (e) {
      _errorMessage = 'Erreur lors de la création de la réservation';
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  String _generateTicketCode(String reservationId, int ticketNumber) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return 'TKT-${reservationId.substring(0, 8)}-$ticketNumber-$timestamp';
  }

  Future<bool> cancelReservation(String reservationId, String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _firebaseService.updateReservationStatus(
        reservationId,
        ReservationStatus.cancelled,
      );

      // Recharger les données
      await loadUserReservations(userId);
      _successMessage = 'Réservation annulée avec succès';
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Erreur lors de l\'annulation';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> validateTicket(String ticketCode) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final ticket = await _firebaseService.getTicketByCode(ticketCode);
      
      if (ticket == null) {
        _errorMessage = 'Ticket invalide';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      if (ticket.isUsed) {
        _errorMessage = 'Ce ticket a déjà été utilisé';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      await _firebaseService.markTicketAsUsed(ticket.id);
      _successMessage = 'Ticket validé avec succès';
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Erreur lors de la validation du ticket';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }
}
