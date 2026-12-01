import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/views/home_view.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('shows an error when the movie asset cannot be loaded',
      (WidgetTester tester) async {
    final TestDefaultBinaryMessenger messenger =
        tester.binding.defaultBinaryMessenger;
    messenger.setMockMessageHandler(
      'flutter/assets',
      (ByteData? message) async => null,
    );
    addTearDown(() {
      messenger.setMockMessageHandler('flutter/assets', null);
    });

    await tester.pumpWidget(
      const MaterialApp(home: HomeView()),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Could not load the films:'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
}
