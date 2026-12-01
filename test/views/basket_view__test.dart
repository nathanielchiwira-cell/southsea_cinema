import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:southsea_cinema/models/basket_item.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/views/basket_view.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const Movie testMovie = Movie(
  id: 'test-movie',
  title: 'Test Movie',
  synopsis: 'A film for testing.',
  ageRating: 'PG',
  screeningTime: 'Friday 19:30',
  ticketPrice: 10.0,
  imagePath: 'assets/images/test.jpg',
);

const Movie secondTestMovie = Movie(
  id: 'second-test-movie',
  title: 'Second Test Movie',
  synopsis: 'Another film for testing.',
  ageRating: '12A',
  screeningTime: 'Saturday 18:00',
  ticketPrice: 6.0,
  imagePath: 'assets/images/second-test.jpg',
);

void main() {
  final BasketRepository basket = BasketRepository.instance;

  setUp(() async {
    basket.clear();
    sqfliteFfiInit();

    final Database database = await databaseFactoryFfiNoIsolate.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: CinemaDatabase.instance.createTables,
      ),
    );

    CinemaDatabase.instance.setDatabase(database);
  });

  tearDown(() async {
    await CinemaDatabase.instance.close();
    basket.clear();
  });

  group('BasketView', () {
    testWidgets('shows empty basket and empty booking history',
        (WidgetTester tester) async {
      await tester.runAsync(() async {
        await tester.pumpWidget(
          const MaterialApp(home: BasketView()),
        );
        await tester.pumpAndSettle();
      });
      await tester.pump();

      expect(find.text('Your basket is empty'), findsOneWidget);
      expect(find.text('Checkout'), findsNothing);
      expect(find.text('Past bookings'), findsOneWidget);
      expect(find.text('No bookings yet'), findsOneWidget);
    });

    testWidgets('shows an error when booking history fails to load',
        (WidgetTester tester) async {
      await tester.runAsync(() async {
        final Database database = await CinemaDatabase.instance.database;
        await database.execute('DROP TABLE bookings');

        await tester.pumpWidget(
          const MaterialApp(home: BasketView()),
        );
        await tester.pumpAndSettle();
      });
      await tester.pump();

      expect(find.textContaining('Could not load bookings:'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('No bookings yet'), findsNothing);
    });

    testWidgets('shows tickets and totals then removes a basket line',
        (WidgetTester tester) async {
      basket.addItem(
        const BasketItem(movie: testMovie, quantity: 2),
      );

      await tester.runAsync(() async {
        await tester.pumpWidget(
          const MaterialApp(home: BasketView()),
        );
        await tester.pumpAndSettle();
      });
      await tester.pump();

      expect(find.text('2 x Test Movie'), findsOneWidget);
      expect(find.text('£20.00'), findsOneWidget);
      expect(find.text('Tickets: 2'), findsOneWidget);
      expect(find.text('Total: £20.00'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pump();

      expect(basket.getItems(), isEmpty);
      expect(find.text('Your basket is empty'), findsOneWidget);
    });

    testWidgets('Checkout saves a numbered booking and clears the basket',
        (WidgetTester tester) async {
      basket.addItem(
        const BasketItem(movie: testMovie, quantity: 2),
      );

      await tester.runAsync(() async {
        await tester.pumpWidget(
          const MaterialApp(home: BasketView()),
        );
        await tester.pumpAndSettle();
      });
      await tester.pump();

      await tester.ensureVisible(find.text('Checkout'));

      await tester.runAsync(() async {
        await tester.tap(find.text('Checkout'));
        await tester.pumpAndSettle();
      });
      await tester.pumpAndSettle();

      final List<Booking>? bookings = await tester.runAsync(() async {
        return await CinemaDatabase.instance.getAllBookings();
      });

      expect(bookings, isNotNull);

      if (bookings != null) {
        expect(bookings.length, 1);
        expect(bookings[0].bookingNumber, 1001);
        expect(bookings[0].summary, '2 x Test Movie');
        expect(bookings[0].total, 20.0);
        expect(bookings[0].date, isNotEmpty);
      }

      expect(basket.getItems(), isEmpty);
      expect(basket.getTotalTickets(), 0);
      expect(basket.getTotal(), 0.0);
      expect(find.text('Your basket is empty'), findsOneWidget);
      expect(find.text('Booking 1001 saved'), findsOneWidget);
      expect(find.text('Booking #1001'), findsOneWidget);
      expect(find.text('Checkout'), findsNothing);
    });

    testWidgets('Checkout saves a summary and total for multiple movies',
        (WidgetTester tester) async {
      basket.addItem(
        const BasketItem(movie: testMovie, quantity: 2),
      );
      basket.addItem(
        const BasketItem(movie: secondTestMovie, quantity: 3),
      );

      await tester.runAsync(() async {
        await tester.pumpWidget(
          const MaterialApp(home: BasketView()),
        );
        await tester.pumpAndSettle();
      });
      await tester.pump();

      expect(find.text('Tickets: 5'), findsOneWidget);
      expect(find.text('Total: £38.00'), findsOneWidget);

      await tester.ensureVisible(find.text('Checkout'));
      await tester.runAsync(() async {
        await tester.tap(find.text('Checkout'));
        await tester.pumpAndSettle();
      });
      await tester.pumpAndSettle();

      final List<Booking>? bookings = await tester.runAsync(() async {
        return await CinemaDatabase.instance.getAllBookings();
      });

      expect(bookings, isNotNull);
      if (bookings != null) {
        expect(bookings.length, 1);
        expect(
          bookings.single.summary,
          '2 x Test Movie, 3 x Second Test Movie',
        );
        expect(bookings.single.total, 38.0);
        expect(
          bookings.single.date,
          matches(RegExp(r'^\d{2}/\d{2}/\d{4} \d{2}:\d{2}$')),
        );
      }

      expect(basket.getItems(), isEmpty);
      expect(basket.getTotalTickets(), 0);
      expect(basket.getTotal(), 0.0);
      expect(find.text('Booking 1001 saved'), findsOneWidget);
      expect(find.text('Booking #1001'), findsOneWidget);
      expect(
          find.text('2 x Test Movie, 3 x Second Test Movie'), findsOneWidget);
      expect(find.text('£38.00'), findsOneWidget);
    });

    testWidgets('Checkout keeps tickets when saving fails',
        (WidgetTester tester) async {
      basket.addItem(
        const BasketItem(movie: testMovie, quantity: 2),
      );

      await tester.runAsync(() async {
        await tester.pumpWidget(
          const MaterialApp(home: BasketView()),
        );
        await tester.pumpAndSettle();

        final Database database = await CinemaDatabase.instance.database;
        await database.execute('DROP TABLE bookings');
      });
      await tester.pump();

      await tester.ensureVisible(find.text('Checkout'));

      await tester.runAsync(() async {
        await tester.tap(find.text('Checkout'));
        await tester.pumpAndSettle();
      });
      await tester.pumpAndSettle();

      expect(basket.getItems().length, 1);
      expect(basket.getItems().single.quantity, 2);
      expect(basket.getTotal(), 20.0);
      expect(find.text('2 x Test Movie'), findsOneWidget);
      expect(
        find.textContaining('Could not save your booking'),
        findsOneWidget,
      );
      expect(find.text('Booking 1001 saved'), findsNothing);
    });

    testWidgets('shows past bookings with the highest number first',
        (WidgetTester tester) async {
      await tester.runAsync(() async {
        await CinemaDatabase.instance.insertBooking(
          const Booking(
            bookingNumber: 1001,
            summary: '1 x Older Film',
            total: 10.0,
            date: '01/01/2026 10:00',
          ),
        );

        await CinemaDatabase.instance.insertBooking(
          const Booking(
            bookingNumber: 1002,
            summary: '2 x Newer Film',
            total: 20.0,
            date: '02/01/2026 11:00',
          ),
        );

        await tester.pumpWidget(
          const MaterialApp(home: BasketView()),
        );
        await tester.pumpAndSettle();
      });
      await tester.pump();

      expect(find.text('Your basket is empty'), findsOneWidget);
      expect(find.text('Booking #1002'), findsOneWidget);
      expect(find.text('Booking #1001'), findsOneWidget);
      expect(find.text('2 x Newer Film'), findsOneWidget);
      expect(find.text('1 x Older Film'), findsOneWidget);
      expect(find.text('£20.00'), findsOneWidget);
      expect(find.text('02/01/2026 11:00'), findsOneWidget);

      final double newestY = tester.getTopLeft(find.text('Booking #1002')).dy;
      final double oldestY = tester.getTopLeft(find.text('Booking #1001')).dy;
      final double headingY = tester.getTopLeft(find.text('Past bookings')).dy;

      expect(newestY, lessThan(oldestY));
      expect(headingY, lessThan(newestY));
    });
  });
}
