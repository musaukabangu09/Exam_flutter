enum ReservationStatus {
  pending,
  confirmed,
  cancelled,
  completed,
}

class ReservationModel {
  final String id;
  final String eventId;
  final String userId;
  final int numberOfTickets;
  final double totalPrice;
  final ReservationStatus status;
  final DateTime createdAt;
  final DateTime? confirmedAt;
  final DateTime? cancelledAt;

  ReservationModel({
    required this.id,
    required this.eventId,
    required this.userId,
    required this.numberOfTickets,
    required this.totalPrice,
    required this.status,
    required this.createdAt,
    this.confirmedAt,
    this.cancelledAt,
  });

  factory ReservationModel.fromFirestore(Map<String, dynamic> data, String id) {
    return ReservationModel(
      id: id,
      eventId: data['eventId'] ?? '',
      userId: data['userId'] ?? '',
      numberOfTickets: data['numberOfTickets'] ?? 0,
      totalPrice: (data['totalPrice'] ?? 0).toDouble(),
      status: ReservationStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => ReservationStatus.pending,
      ),
      createdAt: data['createdAt'] != null
          ? DateTime.parse(data['createdAt'])
          : DateTime.now(),
      confirmedAt: data['confirmedAt'] != null
          ? DateTime.parse(data['confirmedAt'])
          : null,
      cancelledAt: data['cancelledAt'] != null
          ? DateTime.parse(data['cancelledAt'])
          : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'eventId': eventId,
      'userId': userId,
      'numberOfTickets': numberOfTickets,
      'totalPrice': totalPrice,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'confirmedAt': confirmedAt?.toIso8601String(),
      'cancelledAt': cancelledAt?.toIso8601String(),
    };
  }

  ReservationModel copyWith({
    String? id,
    String? eventId,
    String? userId,
    int? numberOfTickets,
    double? totalPrice,
    ReservationStatus? status,
    DateTime? createdAt,
    DateTime? confirmedAt,
    DateTime? cancelledAt,
  }) {
    return ReservationModel(
      id: id ?? this.id,
      eventId: eventId ?? this.eventId,
      userId: userId ?? this.userId,
      numberOfTickets: numberOfTickets ?? this.numberOfTickets,
      totalPrice: totalPrice ?? this.totalPrice,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      confirmedAt: confirmedAt ?? this.confirmedAt,
      cancelledAt: cancelledAt ?? this.cancelledAt,
    );
  }

  bool get isPending => status == ReservationStatus.pending;
  bool get isConfirmed => status == ReservationStatus.confirmed;
  bool get isCancelled => status == ReservationStatus.cancelled;
  bool get isCompleted => status == ReservationStatus.completed;
}
