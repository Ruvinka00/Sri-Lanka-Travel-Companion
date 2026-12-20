
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sri_lanka_travel_companion/main.dart';
import 'package:sri_lanka_travel_companion/data/trip_repository.dart';

void main() {
  testWidgets('Travel Companion app builds', (WidgetTester tester) async {
    final repository = TripRepository();
    await repository.initialise();

    await tester.pumpWidget(
      TravelApp(repository: repository),
    );

    expect(find.byType(TravelApp), findsOneWidget);
  });

}

