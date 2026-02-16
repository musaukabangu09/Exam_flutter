import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/event_model.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  // API externe pour les événements (Ticketmaster-like API simulation)
  // Vous pouvez remplacer cette URL par une vraie API comme:
  // - https://app.ticketmaster.com/discovery/v2/events.json
  // - https://public.opendatasoft.com/api/explore/v2.1/records
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com';

  final http.Client _client = http.Client();

  // Fetch des événements depuis une API externe
  // Cette méthode simule l'import de données depuis une API externe
  Future<List<EventModel>> fetchExternalEvents() async {
    try {
      // Simulation d'API d'événements avec des données placeholder
      // Dans un vrai projet, vous utiliseriez une API comme Ticketmaster, Eventbrite, etc.
      final response = await _client.get(
        Uri.parse('$_baseUrl/posts?_limit=10'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);

        // Transformer les données de l'API en événements
        return _transformToEvents(data);
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // Transformer les données API en EventModel
  List<EventModel> _transformToEvents(List<dynamic> data) {
    final List<EventModel> events = [];
    final categories = [
      'Concert',
      'Festival',
      'Théâtre',
      'Sport',
      'Exposition',
    ];
    final locations = [
      'Paris, France',
      'Lyon, France',
      'Marseille, France',
      'Bordeaux, France',
      'Toulouse, France',
      'Nice, France',
      'Nantes, France',
      'Lille, France',
      'Strasbourg, France',
      'Rennes, France',
    ];

    for (int i = 0; i < data.length; i++) {
      final item = data[i];
      final categoryIndex = i % categories.length;
      final locationIndex = i % locations.length;

      events.add(
        EventModel(
          id: 'ext_${item['id']}',
          title: _capitalizeFirst(item['title'] ?? 'Event ${item['id']}'),
          description: item['body'] ?? 'Description de l\'événement',
          location: locations[locationIndex],
          date: DateTime.now().add(Duration(days: i + 1, hours: i * 2)),
          imageUrl: 'https://picsum.photos/seed/${item['id']}/800/400',
          price: (i + 1) * 15.0,
          availableSeats: 100 - (i * 5),
          totalSeats: 100,
          category: categories[categoryIndex],
          organizerId: 'api_import',
          createdAt: DateTime.now(),
          isActive: true,
        ),
      );
    }
    return events;
  }

  String _capitalizeFirst(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1).toLowerCase();
  }

  // Exemple avec une vraie API d'événements (Optionnel)
  Future<List<EventModel>> fetchRealEventsFromAPI(String apiKey) async {
    try {
      // Exemple avec Ticketmaster API
      final response = await _client.get(
        Uri.parse(
          'https://app.ticketmaster.com/discovery/v2/events.json?apikey=$apiKey&countryCode=FR',
        ),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> events = data['_embedded']?['events'] ?? [];

        return events
            .map(
              (event) => EventModel(
                id: event['id'] ?? '',
                title: event['name'] ?? '',
                description: event['info'] ?? '',
                location: event['_embedded']?['venues']?[0]?['name'] ?? '',
                date:
                    DateTime.tryParse(
                      event['dates']?['start']?['dateTime'] ?? '',
                    ) ??
                    DateTime.now(),
                imageUrl: event['images']?[0]?['url'] ?? '',
                price: 0,
                availableSeats: 0,
                totalSeats: 0,
                category:
                    event['classifications']?[0]?['segment']?['name'] ?? '',
                organizerId: '',
                createdAt: DateTime.now(),
              ),
            )
            .toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  void dispose() {
    _client.close();
  }
}
