import 'package:flutter/material.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:southsea_cinema/models/basket_item.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/widgets/nav_drawer.dart';
import 'package:southsea_cinema/widgets/primary_button.dart';

class BasketView extends StatefulWidget {
  const BasketView({super.key});

  @override
  State<BasketView> createState() => _BasketViewState();
}

class _BasketViewState extends State<BasketView> {
  final BasketRepository _basket = BasketRepository.instance;

  String _confirmationMessage = '';
  List<Booking> _bookings = [];
  bool _loadingBookings = true;
  String _bookingErrorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    try {
      final List<Booking> bookings =
          await CinemaDatabase.instance.getAllBookings();

      if (!mounted) {
        return;
      }

      setState(() {
        _bookings = bookings;
        _loadingBookings = false;
        _bookingErrorMessage = '';
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _bookingErrorMessage = 'Could not load bookings: $error';
        _loadingBookings = false;
      });
    }
  }

  String _buildSummary(List<BasketItem> items) {
    final List<String> parts = [];

    for (final BasketItem item in items) {
      parts.add('${item.quantity} x ${item.movie.title}');
    }

    return parts.join(', ');
  }

  String _formatDate(DateTime now) {
    final String day = now.day.toString().padLeft(2, '0');
    final String month = now.month.toString().padLeft(2, '0');
    final String hour = now.hour.toString().padLeft(2, '0');
    final String minute = now.minute.toString().padLeft(2, '0');

    return '$day/$month/${now.year} $hour:$minute';
  }

  Future<void> _checkout(List<BasketItem> items) async {
    final String summary = _buildSummary(items);
    final double total = _basket.getTotal();
    final String date = _formatDate(DateTime.now());

    try {
      final CinemaDatabase database = CinemaDatabase.instance;
      final int bookingNumber = await database.getNextBookingNumber();

      final Booking booking = Booking(
        bookingNumber: bookingNumber,
        summary: summary,
        total: total,
        date: date,
      );

      await database.insertBooking(booking);

      _basket.clear();

      if (!mounted) {
        return;
      }

      setState(() {
        _confirmationMessage = 'Booking $bookingNumber saved';
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _confirmationMessage = 'Could not save your booking: $error';
      });

      return;
    }

    await _loadBookings();
  }

  Widget _buildBookingCard(Booking booking) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Booking #${booking.bookingNumber}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text('£${booking.total.toStringAsFixed(2)}'),
              ],
            ),
            const SizedBox(height: 4),
            Text(booking.summary),
            const SizedBox(height: 4),
            Text(
              booking.date,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingHistory() {
    if (_loadingBookings) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_bookingErrorMessage.isNotEmpty) {
      return Text(_bookingErrorMessage);
    }

    if (_bookings.isEmpty) {
      return const Text('No bookings yet');
    }

    return Column(
      children: [
        for (final Booking booking in _bookings)
          _buildBookingCard(booking),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<BasketItem> items = _basket.getItems();

    return Scaffold(
      appBar: AppBar(title: const Text(appTitle)),
      drawer: const NavDrawer(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Your basket',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          if (items.isEmpty)
            const Text('Your basket is empty')
          else ...[
            for (int index = 0; index < items.length; index++)
              Card(
                child: ListTile(
                  title: Text(
                    '${items[index].quantity} x ${items[index].movie.title}',
                  ),
                  subtitle: Text(
                    '£${items[index].lineTotal.toStringAsFixed(2)}',
                  ),
                  trailing: IconButton(
                    tooltip: 'Remove item',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () {
                      setState(() {
                        _basket.removeItem(index);
                      });
                    },
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Text('Tickets: ${_basket.getTotalTickets()}'),
            Text('Total: £${_basket.getTotal().toStringAsFixed(2)}'),
            const SizedBox(height: 16),
            PrimaryButton(
              label: 'Checkout',
              onPressed: () {
                _checkout(items);
              },
            ),
          ],
          if (_confirmationMessage.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(_confirmationMessage),
          ],
          const SizedBox(height: 32),
          const Text(
            'Past bookings',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _buildBookingHistory(),
        ],
      ),
    );
  }
}