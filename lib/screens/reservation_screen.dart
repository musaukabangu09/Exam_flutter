import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/event_model.dart';
import '../controllers/auth_controller.dart';
import '../controllers/reservation_controller.dart';
import '../widgets/snackbar_widget.dart';
import '../widgets/loading_widget.dart';

class ReservationScreen extends StatefulWidget {
  final EventModel event;

  const ReservationScreen({super.key, required this.event});

  @override
  State<ReservationScreen> createState() => _ReservationScreenState();
}

class _ReservationScreenState extends State<ReservationScreen> {
  int _ticketCount = 1;

  @override
  Widget build(BuildContext context) {
    final totalPrice = widget.event.price * _ticketCount;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Réservation'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Consumer<ReservationController>(
        builder: (context, reservationController, child) {
          return LoadingOverlay(
            isLoading: reservationController.isLoading,
            message: 'Traitement de votre réservation...',
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Event summary
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: const Color(0xFF6C63FF).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.event,
                            color: Color(0xFF6C63FF),
                            size: 40,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.event.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                widget.event.location,
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Ticket quantity
                  const Text(
                    'Nombre de billets',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey[200]!),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Places',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${widget.event.availableSeats} disponibles',
                              style: const TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: _ticketCount > 1
                                    ? const Color(0xFF6C63FF)
                                    : Colors.grey[300],
                                shape: BoxShape.circle,
                              ),
                              child: IconButton(
                                icon: Icon(
                                  Icons.remove,
                                  color: _ticketCount > 1
                                      ? Colors.white
                                      : Colors.grey[600],
                                ),
                                onPressed: _ticketCount > 1
                                    ? () {
                                        setState(() {
                                          _ticketCount--;
                                        });
                                      }
                                    : null,
                              ),
                            ),
                            Container(
                              width: 50,
                              alignment: Alignment.center,
                              child: Text(
                                '$_ticketCount',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                color:
                                    _ticketCount < widget.event.availableSeats
                                    ? const Color(0xFF6C63FF)
                                    : Colors.grey[300],
                                shape: BoxShape.circle,
                              ),
                              child: IconButton(
                                icon: Icon(
                                  Icons.add,
                                  color:
                                      _ticketCount < widget.event.availableSeats
                                      ? Colors.white
                                      : Colors.grey[600],
                                ),
                                onPressed:
                                    _ticketCount < widget.event.availableSeats
                                    ? () {
                                        setState(() {
                                          _ticketCount++;
                                        });
                                      }
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Price summary
                  const Text(
                    'Récapitulatif',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey[200]!),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Prix unitaire',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                            Text('${widget.event.price.toStringAsFixed(2)} €'),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Nombre de billets',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                            Text('x $_ticketCount'),
                          ],
                        ),
                        const Divider(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                            Text(
                              '${totalPrice.toStringAsFixed(2)} €',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 24,
                                color: Color(0xFF6C63FF),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Confirm button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => _confirmReservation(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6C63FF),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Confirmer la réservation',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _confirmReservation(BuildContext context) async {
    final authController = context.read<AuthController>();
    final reservationController = context.read<ReservationController>();

    if (authController.user == null) {
      AppSnackbar.showError(context, 'Vous devez être connecté');
      return;
    }

    final userId = authController.user!.id;
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    final reservationId = await reservationController.createReservation(
      eventId: widget.event.id,
      userId: userId,
      event: widget.event,
      numberOfTickets: _ticketCount,
    );

    if (reservationId != null && mounted) {
      scaffoldMessenger.showSnackBar(
        const SnackBar(
          content: Text('Réservation confirmée !'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } else if (mounted) {
      scaffoldMessenger.showSnackBar(
        SnackBar(
          content: Text(
            reservationController.errorMessage ?? 'Erreur lors de la réservation',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
