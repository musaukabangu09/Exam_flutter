class TicketModel {
  final String id;
  final String reservationId;
  final String eventId;
  final String userId;
  final String ticketCode;
  final int ticketNumber;
  final DateTime createdAt;
  final bool isUsed;

  TicketModel({
    required this.id,
    required this.reservationId,
    required this.eventId,
    required this.userId,
    required this.ticketCode,
    required this.ticketNumber,
    required this.createdAt,
    this.isUsed = false,
  });

  factory TicketModel.fromFirestore(Map<String, dynamic> data, String id) {
    return TicketModel(
      id: id,
      reservationId: data['reservationId'] ?? '',
      eventId: data['eventId'] ?? '',
      userId: data['userId'] ?? '',
      ticketCode: data['ticketCode'] ?? '',
      ticketNumber: data['ticketNumber'] ?? 0,
      createdAt: data['createdAt'] != null
          ? DateTime.parse(data['createdAt'])
          : DateTime.now(),
      isUsed: data['isUsed'] ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'reservationId': reservationId,
      'eventId': eventId,
      'userId': userId,
      'ticketCode': ticketCode,
      'ticketNumber': ticketNumber,
      'createdAt': createdAt.toIso8601String(),
      'isUsed': isUsed,
    };
  }

  TicketModel copyWith({
    String? id,
    String? reservationId,
    String? eventId,
    String? userId,
    String? ticketCode,
    int? ticketNumber,
    DateTime? createdAt,
    bool? isUsed,
  }) {
    return TicketModel(
      id: id ?? this.id,
      reservationId: reservationId ?? this.reservationId,
      eventId: eventId ?? this.eventId,
      userId: userId ?? this.userId,
      ticketCode: ticketCode ?? this.ticketCode,
      ticketNumber: ticketNumber ?? this.ticketNumber,
      createdAt: createdAt ?? this.createdAt,
      isUsed: isUsed ?? this.isUsed,
    );
  }

  String get qrData => 'TICKET:$id|$eventId|$userId|$ticketCode';
}
