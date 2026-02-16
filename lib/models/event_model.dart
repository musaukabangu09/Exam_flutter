class EventModel {
  final String id;
  final String title;
  final String description;
  final String location;
  final DateTime date;
  final String imageUrl;
  final double price;
  final int availableSeats;
  final int totalSeats;
  final String category;
  final String organizerId;
  final DateTime createdAt;
  final bool isActive;

  EventModel({
    required this.id,
    required this.title,
    required this.description,
    required this.location,
    required this.date,
    required this.imageUrl,
    required this.price,
    required this.availableSeats,
    required this.totalSeats,
    required this.category,
    required this.organizerId,
    required this.createdAt,
    this.isActive = true,
  });

  factory EventModel.fromFirestore(Map<String, dynamic> data, String id) {
    return EventModel(
      id: id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      location: data['location'] ?? '',
      date: data['date'] != null ? DateTime.parse(data['date']) : DateTime.now(),
      imageUrl: data['imageUrl'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      availableSeats: data['availableSeats'] ?? 0,
      totalSeats: data['totalSeats'] ?? 0,
      category: data['category'] ?? '',
      organizerId: data['organizerId'] ?? '',
      createdAt: data['createdAt'] != null
          ? DateTime.parse(data['createdAt'])
          : DateTime.now(),
      isActive: data['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'location': location,
      'date': date.toIso8601String(),
      'imageUrl': imageUrl,
      'price': price,
      'availableSeats': availableSeats,
      'totalSeats': totalSeats,
      'category': category,
      'organizerId': organizerId,
      'createdAt': createdAt.toIso8601String(),
      'isActive': isActive,
    };
  }

  EventModel copyWith({
    String? id,
    String? title,
    String? description,
    String? location,
    DateTime? date,
    String? imageUrl,
    double? price,
    int? availableSeats,
    int? totalSeats,
    String? category,
    String? organizerId,
    DateTime? createdAt,
    bool? isActive,
  }) {
    return EventModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      location: location ?? this.location,
      date: date ?? this.date,
      imageUrl: imageUrl ?? this.imageUrl,
      price: price ?? this.price,
      availableSeats: availableSeats ?? this.availableSeats,
      totalSeats: totalSeats ?? this.totalSeats,
      category: category ?? this.category,
      organizerId: organizerId ?? this.organizerId,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
    );
  }

  bool get isAvailable => availableSeats > 0;
  bool get isUpcoming => date.isAfter(DateTime.now());
}
