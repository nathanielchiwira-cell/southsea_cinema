import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUp(() async {
    sqfliteFfiInit();

    final Database database =
        await databaseFactoryFfiNoIsolate.openDatabase(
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
  });

  Booking buildRecord(int number, String summary, double total) {
    return Booking(
      bookingNumber: number,
      summary: summary,
      total: total,
      date: '01/01/2026 10:00',
    );
  }

  group('CinemaDatabase', () {
    test('saves a booking and returns its generated id', () async {
      final int id = await CinemaDatabase.instance.insertBooking(
        buildRecord(1001, '2 x Test Film', 20.0),
      );

      expect(id, greaterThan(0));

      final List<Booking> bookings =
          await CinemaDatabase.instance.getAllBookings();

      expect(bookings.length, 1);
      expect(bookings[0].id, id);
      expect(bookings[0].bookingNumber, 1001);
      expect(bookings[0].summary, '2 x Test Film');
      expect(bookings[0].total, 20.0);
      expect(bookings[0].date, '01/01/2026 10:00');
    });

    test('next number starts at 1001 and increments the maximum', () async {
      expect(
        await CinemaDatabase.instance.getNextBookingNumber(),
        1001,
      );

      await CinemaDatabase.instance.insertBooking(
        buildRecord(1005, 'Test booking', 10.0),
      );

      expect(
        await CinemaDatabase.instance.getNextBookingNumber(),
        1006,
      );
    });

    test('returns bookings with the highest number first', () async {
      await CinemaDatabase.instance.insertBooking(
        buildRecord(1001, 'First', 5.0),
      );
      await CinemaDatabase.instance.insertBooking(
        buildRecord(1003, 'Third', 9.0),
      );
      await CinemaDatabase.instance.insertBooking(
        buildRecord(1002, 'Second', 7.0),
      );

      final List<Booking> bookings =
          await CinemaDatabase.instance.getAllBookings();

      expect(bookings.length, 3);
      expect(bookings[0].bookingNumber, 1003);
      expect(bookings[1].bookingNumber, 1002);
      expect(bookings[2].bookingNumber, 1001);
    });
  });
}