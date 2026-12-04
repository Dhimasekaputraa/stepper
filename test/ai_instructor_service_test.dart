import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stepper/data/models/chat_message.dart';
import 'package:stepper/data/models/day_steps.dart';
import 'package:stepper/data/models/user_profile.dart';
import 'package:stepper/services/ai_instructor_service.dart';

ChatMessage _msg(
  String role,
  String text, {
  String status = ChatMessage.statusSent,
}) =>
    ChatMessage(
      id: 1,
      sessionId: 1,
      role: role,
      content: text,
      status: status,
      createdAt: 0,
    );

AiContext _context() => AiContext(
      profile: const UserProfile(
        nickname: 'Stepper',
        age: 20,
        gender: Gender.male,
        heightCm: 180,
        weightKg: 70,
        dailyStepTarget: 10000,
        dailyCalorieTarget: 550,
        createdAt: 0,
        updatedAt: 0,
      ),
      todaySteps: 8621,
      previousDays: [
        DaySteps(date: DateTime(2026, 12, 2), steps: 7600, target: 10000),
      ],
      now: DateTime(2026, 12, 3, 8, 0),
    );

http.Response _json(Object body, int status) => http.Response(
      jsonEncode(body),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

void main() {
  group('buildContents', () {
    test('membuang pesan model di awal, pesan gagal, dan menggabung peran sama', () {
      final contents = AiInstructorService.buildContents([
        _msg('model', 'Halo!'),
        _msg('user', 'Satu'),
        _msg('user', 'Gagal', status: ChatMessage.statusFailed),
        _msg('user', 'Dua'),
        _msg('model', 'Jawab'),
        _msg('user', 'Tiga'),
      ]);

      expect(contents.map((c) => c['role']).toList(), ['user', 'model', 'user']);
      final first = (contents.first['parts'] as List).first as Map;
      expect(first['text'], 'Satu\n\nDua');
    });
  });

  group('reply', () {
    test('memanggil generateContent dengan format yang benar', () async {
      late http.Request captured;
      final client = MockClient((request) async {
        captured = request;
        return _json({
          'candidates': [
            {
              'content': {
                'role': 'model',
                'parts': [
                  {'text': 'Semangat, '},
                  {'text': 'Stepper!'},
                ],
              },
            },
          ],
        }, 200);
      });
      final service = AiInstructorService(
        apiKey: 'test-key',
        modelName: 'gemini-3.5-flash-lite',
        client: client,
      );

      final reply = await service.reply(
        context: _context(),
        history: [_msg('user', 'Beri saran')],
      );

      expect(reply, 'Semangat, Stepper!');
      expect(
        captured.url.toString(),
        'https://generativelanguage.googleapis.com/v1beta/models/'
        'gemini-3.5-flash-lite:generateContent',
      );
      expect(captured.headers['x-goog-api-key'], 'test-key');

      final body = jsonDecode(captured.body) as Map<String, dynamic>;
      expect(body.containsKey('generationConfig'), isFalse,
          reason: 'Gemini 3.x: jangan kirim temperature/top_p/top_k');
      final contents = body['contents'] as List;
      expect(contents.last['role'], 'user');

      final system =
          ((body['systemInstruction'] as Map)['parts'] as List).first['text'] as String;
      expect(system, contains('Stevi'));
      expect(system, contains('8.621'));
      expect(system, contains('Stepper'));
    });

    test('API key kosong -> AiException tanpa request', () async {
      var called = false;
      final client = MockClient((_) async {
        called = true;
        return _json({}, 200);
      });
      final service = AiInstructorService(
        apiKey: '',
        modelName: 'gemini-3.5-flash-lite',
        client: client,
      );

      await expectLater(
        service.reply(context: _context(), history: [_msg('user', 'Hai')]),
        throwsA(isA<AiException>()),
      );
      expect(called, isFalse);
    });

    test('status 429 -> pesan batas permintaan', () async {
      final client = MockClient((_) async => _json({
            'error': {'message': 'Quota exceeded'},
          }, 429));
      final service = AiInstructorService(
        apiKey: 'k',
        modelName: 'gemini-3.5-flash-lite',
        client: client,
      );

      await expectLater(
        service.reply(context: _context(), history: [_msg('user', 'Hai')]),
        throwsA(
          isA<AiException>().having((e) => e.message, 'message', contains('Batas')),
        ),
      );
    });

    test('jawaban kosong -> AiException', () async {
      final client = MockClient((_) async => _json({'candidates': []}, 200));
      final service = AiInstructorService(
        apiKey: 'k',
        modelName: 'gemini-3.5-flash-lite',
        client: client,
      );

      await expectLater(
        service.reply(context: _context(), history: [_msg('user', 'Hai')]),
        throwsA(isA<AiException>()),
      );
    });
  });
}
