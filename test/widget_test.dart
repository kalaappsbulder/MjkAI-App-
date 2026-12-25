import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mjkai_app/splash_screen.dart';

void main() {
  testWidgets('MJKAI splash screen renders its brand on a black canvas', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: MjkAiSplashScreen(duration: Duration(seconds: 30)),
    ));

    expect(find.byType(Scaffold), findsOneWidget);
    expect(find.text('MJ KAI'), findsOneWidget);
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, Colors.black);
  });
}
