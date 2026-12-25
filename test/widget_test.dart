import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mjkai_app/splash_screen.dart';

void main() {
  testWidgets('splash skip advances to the app exactly once', (tester) async {
    var finishes = 0;
    await tester.pumpWidget(MaterialApp(
      home: MjkAiSplashScreen(
        duration: const Duration(seconds: 30),
        onFinished: () => finishes++,
      ),
    ));

    await tester.tap(find.text('SKIP'));
    await tester.pump();
    expect(finishes, 1);

    await tester.tap(find.text('SKIP'));
    await tester.pump();
    expect(finishes, 1);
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
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, Colors.black);
  });
}
