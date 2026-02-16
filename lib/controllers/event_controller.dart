import 'package:flutter/foundation.dart';
import '../models/event_model.dart';
import '../services/firebase_service.dart';
import '../services/api_service.dart';
import 'package:uuid/uuid.dart';

class EventController extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();
  final ApiService _apiService = ApiService();

  List<EventModel> _events = [];
  List<EventModel> _upcomingEvents = [];
  List<EventModel> _filteredEvents = [];
  EventModel? _selectedEvent;
  bool _isLoading = false;
  String? _errorMessage;
  String _selectedCategory = 'Tous';

  List<EventModel> get events => _events;
  List<EventModel> get upcomingEvents => _upcomingEvents;
  List<EventModel> get filteredEvents => _filteredEvents;
  EventModel? get selectedEvent => _selectedEvent;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get selectedCategory => _selectedCategory;

  List<String> get categories => [
        'Tous',
        'Concert',
        'Festival',
        'Théâtre',
        'Sport',
        'Exposition',
      ];

  Future<void> loadAllEvents() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _events = await _firebaseService.getAllEvents();
      _upcomingEvents = await _firebaseService.getUpcomingEvents();
      _applyFilter();
    } catch (e) {
      _errorMessage = 'Erreur lors du chargement des événements';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadEventsFromAPI() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final externalEvents = await _apiService.fetchExternalEvents();
      
      // Sauvegarder les événements importés dans Firestore
      for (final event in externalEvents) {
        final newEvent = EventModel(
          id: const Uuid().v4(),
          title: event.title,
          description: event.description,
          location: event.location,
          date: event.date,
          imageUrl: event.imageUrl,
          price: event.price,
          availableSeats: event.availableSeats,
          totalSeats: event.totalSeats,
          category: event.category,
          organizerId: 'api_import',
          createdAt: DateTime.now(),
        );
        await _firebaseService.createEvent(newEvent);
      }

      // Recharger les événements
      await loadAllEvents();
    } catch (e) {
      _errorMessage = 'Erreur lors de l\'import des événements';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadEventById(String id) async {
    _isLoading = true;
    _selectedEvent = null;
    notifyListeners();

    try {
      _selectedEvent = await _firebaseService.getEventById(id);
    } catch (e) {
      _errorMessage = 'Erreur lors du chargement de l\'événement';
    }

    _isLoading = false;
    notifyListeners();
  }

  void filterByCategory(String category) {
    _selectedCategory = category;
    _applyFilter();
    notifyListeners();
  }

  void _applyFilter() {
    if (_selectedCategory == 'Tous') {
      _filteredEvents = List.from(_events);
    } else {
      _filteredEvents = _events
          .where((event) => event.category == _selectedCategory)
          .toList();
    }
  }

  Future<void> createEvent(EventModel event) async {
    _isLoading = true;
    notifyListeners();

    try {
      final newEvent = EventModel(
        id: const Uuid().v4(),
        title: event.title,
        description: event.description,
        location: event.location,
        date: event.date,
        imageUrl: event.imageUrl,
        price: event.price,
        availableSeats: event.availableSeats,
        totalSeats: event.totalSeats,
        category: event.category,
        organizerId: event.organizerId,
        createdAt: DateTime.now(),
      );
      await _firebaseService.createEvent(newEvent);
      await loadAllEvents();
    } catch (e) {
      _errorMessage = 'Erreur lors de la création de l\'événement';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateEvent(String id, Map<String, dynamic> data) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _firebaseService.updateEvent(id, data);
      await loadAllEvents();
      if (_selectedEvent?.id == id) {
        await loadEventById(id);
      }
    } catch (e) {
      _errorMessage = 'Erreur lors de la mise à jour de l\'événement';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> deleteEvent(String id) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _firebaseService.deleteEvent(id);
      await loadAllEvents();
    } catch (e) {
      _errorMessage = 'Erreur lors de la suppression de l\'événement';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateAvailableSeats(String eventId, int seats) async {
    try {
      await _firebaseService.updateEvent(eventId, {
        'availableSeats': seats,
      });
      if (_selectedEvent?.id == eventId) {
        await loadEventById(eventId);
      }
    } catch (e) {
      _errorMessage = 'Erreur lors de la mise à jour des places';
    }
  }
}
