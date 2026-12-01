import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/models/booking.dart';

void main() {
  group('Booking', () {
    const Booking booking = Booking(
      bookingNumber: 1004,
      summary: '2 x Black Panther (2018)',
      total: 20.0,
      date: '30/11/2026 19:30',
    );

    test('constructor assigns properties and toMap omits a null id', () {
      expect(booking.id, isNull);
      expect(booking.bookingNumber, 1004);
      expect(booking.summary, '2 x Black Panther (2018)');
      expect(booking.total, 20.0);
      expect(booking.date, '30/11/2026 19:30');

      expect(booking.toMap(), <String, Object?>{
        'booking_number': 1004,
        'summary': '2 x Black Panther (2018)',
        'total': 20.0,
        'date': '30/11/2026 19:30',
      });
    });

    test('fromMap restores every field and toMap includes the id', () {
      final Map<String, Object?> row = <String, Object?>{
        'id': 7,
        'booking_number': 1005,
        'summary': '1 x Test Film',
        'total': 12.50,
        'date': '30/11/2026 20:00',
      };

      final Booking restored = Booking.fromMap(row);

      expect(restored.id, 7);
      expect(restored.bookingNumber, 1005);
      expect(restored.summary, '1 x Test Film');
      expect(restored.total, 12.50);
      expect(restored.date, '30/11/2026 20:00');
      expect(restored.toMap(), row);
    });

    test('fromMap converts a whole-number total into a double', () {
      final Map<String, Object?> row = booking.toMap();
      row['total'] = 10;

      final Booking restored = Booking.fromMap(row);

      expect(restored.total, 10.0);
      expect(restored.total, isA<double>());
    });
  });
}
