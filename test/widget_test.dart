import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mjkai_app/services/backend_api.dart';
import 'package:mjkai_app/splash_screen.dart';

void main() {
  testWidgets('MJKAI splash renders without a skip button on black canvas', (tester) async {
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


  test('chat response parser accepts legacy JSON backend replies', () async {
    final bytes = Stream<List<int>>.value(
      utf8.encode('{"reply":"Salam! Main MjkAI hoon."}'),
    );

    expect(
      await parseMjkAiChatResponse(bytes, contentType: 'application/json').toList(),
      ['Salam! Main MjkAI hoon.'],
    );
  });

  test('chat response parser surfaces legacy JSON backend errors', () async {
    final bytes = Stream<List<int>>.value(
      utf8.encode('{"error":"runtime unavailable"}'),
    );

    await expectLater(
      parseMjkAiChatResponse(bytes, contentType: 'application/json').toList(),
      throwsA(isA<StateError>()),
    );
  });

  test('chat SSE parser joins chunks and emits each delta until done', () async {
    final chunks = Stream<List<int>>.fromIterable([
      utf8.encode('event: delta\ndata: {"text":"Hel'),
      utf8.encode('lo"}\n\nevent: delta\ndata: {"text":" world"}\n\nevent: done\ndata: {"model":"MjkAI-1"}\n\n'),
    ]);

    expect(await parseMjkAiChatSse(chunks).toList(), ['Hello', ' world']);
  });

  test('chat SSE parser rejects a truncated stream', () async {
    final chunks = Stream<List<int>>.value(
      utf8.encode('event: delta\ndata: {"text":"partial"}\n\n'),
    );

    await expectLater(
      parseMjkAiChatSse(chunks).toList(),
      throwsA(isA<StateError>()),
    );
  });

  test('chat SSE parser surfaces server error events', () async {
    final chunks = Stream<List<int>>.value(
      utf8.encode('event: error\ndata: {"error":"runtime unavailable"}\n\n'),
    );

    await expectLater(
      parseMjkAiChatSse(chunks).toList(),
      throwsA(isA<Exception>()),
    );
  });
}
