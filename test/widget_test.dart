import 'package:cat_hotel_rush/app/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<void> useLandscapeSurface(WidgetTester tester) async {
    tester.view.physicalSize = const Size(844, 390);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('opens the Cat Hotel Rush main menu', (
    WidgetTester tester,
  ) async {
    await useLandscapeSurface(tester);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const CatHotelRushApp());
    await tester.pump();

    expect(find.text('Cat Hotel\nRush'), findsOneWidget);
    expect(find.text('Main'), findsOneWidget);
    expect(find.text('Pilih Level'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('opens level one and pauses the game in compact landscape', (
    WidgetTester tester,
  ) async {
    await useLandscapeSurface(tester);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const CatHotelRushApp());

    await tester.tap(find.text('Pilih Level'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Level 1'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Cara Bermain'), findsOneWidget);
    await tester.tap(find.text('Lewati'));
    await tester.pump();

    expect(find.byIcon(Icons.pause_rounded), findsOneWidget);
    await tester.tap(find.byIcon(Icons.pause_rounded));
    await tester.pump();

    expect(find.text('Game Dijeda'), findsOneWidget);
    await tester.tap(find.text('Mulai Ulang'));
    await tester.pump();

    expect(find.text('Game Dijeda'), findsNothing);
    expect(find.byIcon(Icons.pause_rounded), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('opens the facility upgrade page in compact landscape', (
    WidgetTester tester,
  ) async {
    await useLandscapeSurface(tester);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const CatHotelRushApp());
    await tester.pump();

    await tester.tap(find.text('Upgrade'));
    await tester.pumpAndSettle();

    expect(find.text('Upgrade Fasilitas'), findsOneWidget);
    expect(find.text('Dapur'), findsOneWidget);
    expect(find.text('Salon'), findsOneWidget);
    expect(find.text('Ruang Bermain'), findsOneWidget);
    expect(find.text('Upgrade • 300 koin'), findsNWidgets(3));
    expect(tester.takeException(), isNull);
  });
}
