import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mjkai_app/splash_screen.dart';

void main() {
  testWidgets('splash screen renders without a skip control', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: MjkAiSplashScreen(duration: Duration.zero),
    ));

    expect(find.byType(Scaffold), findsOneWidget);
    expect(find.text('SKIP'), findsNothing);
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, Colors.black);
  });

  testWidgets('MJKAI splash screen renders its brand on a black canvas', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: MjkAiSplashScreen(duration: Duration.zero),
    ));

    await tester.pump(const Duration(milliseconds: 650));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();

    expect(find.byType(Scaffold), findsOneWidget);
    expect(find.text('MJ KAI'), findsOneWidget);
    expect(find.text('SKIP'), findsNothing);
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, Colors.black);
  });
}
