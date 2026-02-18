import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/auth_controller.dart';
import '../controllers/reservation_controller.dart';
import '../controllers/event_controller.dart';
import '../models/event_model.dart';
import '../models/reservation_model.dart';
import '../widgets/ticket_card.dart';
import '../widgets/loading_widget.dart';

class MyTicketsScreen extends StatefulWidget {
  const MyTicketsScreen({super.key});

  @override
  State<MyTicketsScreen> createState() => _MyTicketsScreenState();
}

class _MyTicketsScreenState extends State<MyTicketsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    final authController = context.read<AuthController>();
    final reservationController = context.read<ReservationController>();

    if (authController.user != null) {
      await reservationController.loadUserReservations(authController.user!.id);
      await reservationController.loadUserTickets(authController.user!.id);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Billets'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          labelColor: const Color(0xFF6C63FF),
          unselectedLabelColor: Colors.grey,
          indicatorColor: const Color(0xFF6C63FF),
          tabs: const [
            Tab(text: 'Billets'),
            Tab(text: 'Réservations'),
          ],
        ),
      ),
      body: Consumer2<ReservationController, EventController>(
        builder: (context, reservationController, eventController, child) {
          if (reservationController.isLoading) {
            return const LoadingWidget(message: 'Chargement de vos billets...');
          }

          return TabBarView(
            controller: _tabController,
            children: [
              // Tickets tab
              _buildTicketsTab(reservationController, eventController),
              // Reservations tab
              _buildReservationsTab(reservationController, eventController),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTicketsTab(
    ReservationController reservationController,
    EventController eventController,
  ) {
    if (reservationController.tickets.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.confirmation_number_outlined,
                size: 80, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(
              'Aucun billet',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Vos billets apparaîtront ici',
              style: TextStyle(color: Colors.grey[500]),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      color: const Color(0xFF6C63FF),
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 16, bottom: 20),
        itemCount: reservationController.tickets.length,
        itemBuilder: (context, index) {
          final ticket = reservationController.tickets[index];
          final event = eventController.events.firstWhere(
            (e) => e.id == ticket.eventId,
            orElse: () => EventModel(
              id: '',
              title: 'Événement',
              description: '',
              location: '',
              date: DateTime.now(),
              imageUrl: '',
              price: 0,
              availableSeats: 0,
              totalSeats: 0,
              category: '',
              organizerId: '',
              createdAt: DateTime.now(),
            ),
          );
          return TicketCard(
            ticket: ticket,
            event: event,
          );
        },
      ),
    );
  }

  Widget _buildReservationsTab(
    ReservationController reservationController,
    EventController eventController,
  ) {
    if (reservationController.reservations.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long_outlined,
                size: 80, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(
              'Aucune réservation',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Vos réservations apparaîtront ici',
              style: TextStyle(color: Colors.grey[500]),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      color: const Color(0xFF6C63FF),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: reservationController.reservations.length,
        itemBuilder: (context, index) {
          final reservation = reservationController.reservations[index];
          final event = eventController.events.firstWhere(
            (e) => e.id == reservation.eventId,
            orElse: () => EventModel(
              id: '',
              title: 'Événement',
              description: '',
              location: '',
              date: DateTime.now(),
              imageUrl: '',
              price: 0,
              availableSeats: 0,
              totalSeats: 0,
              category: '',
              organizerId: '',
              createdAt: DateTime.now(),
            ),
          );
          return _ReservationCard(
            reservation: reservation,
            event: event,
          );
        },
      ),
    );
  }
}

class _ReservationCard extends StatelessWidget {
  final ReservationModel reservation;
  final EventModel event;

  const _ReservationCard({
    required this.reservation,
    required this.event,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  event.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _getStatusColor(reservation.status).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _getStatusText(reservation.status),
                  style: TextStyle(
                    color: _getStatusColor(reservation.status),
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.confirmation_number,
                  size: 16, color: Colors.grey[600]),
              const SizedBox(width: 8),
              Text(
                '${reservation.numberOfTickets} billet(s)',
                style: TextStyle(color: Colors.grey[600]),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total',
                style: TextStyle(color: Colors.grey[600]),
              ),
              Text(
                '${reservation.totalPrice.toStringAsFixed(2)} €',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF6C63FF),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(ReservationStatus status) {
    switch (status.name) {
      case 'confirmed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      case 'completed':
        return Colors.blue;
      default:
        return Colors.orange;
    }
  }

  String _getStatusText(ReservationStatus status) {
    switch (status.name) {
      case 'confirmed':
        return 'Confirmée';
      case 'cancelled':
        return 'Annulée';
      case 'completed':
        return 'Terminée';
      default:
        return 'En attente';
    }
  }
}
