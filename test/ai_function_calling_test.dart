import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stepper/core/formatters.dart';
import 'package:stepper/data/models/chat_message.dart';
import 'package:stepper/data/models/day_steps.dart';
import 'package:stepper/data/models/step_target_proposal.dart';
import 'package:stepper/data/models/user_profile.dart';
import 'package:stepper/services/ai_instructor_service.dart';
import 'package:stepper/services/ai_tools.dart';

// Hari ini: Minggu, 6 Des 2026. Minggu berjalan = Senin 30 Nov sampai Minggu 6 Des.
final DateTime _now = DateTime(2026, 12, 6, 9, 0);

const Map<String, int> _steps = {
  // minggu lalu
  '2026-11-23': 6000,
  '2026-11-24': 7000,
  '2026-11-25': 8000,
  '2026-11-26': 9000,
  '2026-11-27': 10000,
  '2026-11-28': 5000,
  '2026-11-29': 4000,
  // minggu ini
  '2026-11-30': 7000,
  '2026-12-01': 8000,
  '2026-12-02': 9000,
  '2026-12-03': 10500,
  '2026-12-04': 6000,
  '2026-12-05': 7500,
  '2026-12-06': 8621,
};

UserProfile _profile({DateTime? createdAt, int target = 10000}) => UserProfile(
  nickname: 'Stepper',
  age: 20,
  gender: Gender.male,
  heightCm: 180,
  weightKg: 70,
  dailyStepTarget: target,
  dailyCalorieTarget: 550,
  createdAt: (createdAt ?? DateTime(2026, 11, 1)).millisecondsSinceEpoch,
  updatedAt: 0,
);

Future<List<DaySteps>> _load(DateTime from, DateTime to) async {
  final out = <DaySteps>[];
  var day = dateOnly(from);
  final last = dateOnly(to);
  while (!day.isAfter(last)) {
    out.add(
      DaySteps(date: day, steps: _steps[dateKey(day)] ?? 0, target: 10000),
    );
    day = addDays(day, 1);
  }
  return out;
}

AiToolExecutor _executor({UserProfile? profile, StepRangeLoader? loader}) =>
    AiToolExecutor(
      profile: profile ?? _profile(),
      loadRange: loader ?? _load,
      now: _now,
    );

Map<String, Object?> _args(Map<String, Object?> m) => m;

Map<String, Object?> _error(AiToolOutcome o) =>
    o.response['error'] as Map<String, Object?>;

// --------------------------------------------------------------- Gemini palsu

ChatMessage _user(String text) => ChatMessage(
  id: 1,
  sessionId: 1,
  role: 'user',
  content: text,
  status: ChatMessage.statusSent,
  createdAt: 0,
);

AiContext _context() => AiContext(
  profile: _profile(),
  todaySteps: 8621,
  previousDays: [
    DaySteps(date: DateTime(2026, 12, 5), steps: 7500, target: 10000),
  ],
  now: _now,
);

http.Response _json(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

Map<String, Object?> _modelParts(
  List<Map<String, Object?>> parts, {
  String? finish,
}) => {
  'candidates': [
    {
      'content': {'role': 'model', 'parts': parts},
      if (finish != null) 'finishReason': finish,
    },
  ],
};

Map<String, Object?> _text(String text) => _modelParts([
  {'text': text},
]);

Map<String, Object?> _call(
  String name,
  Map<String, Object?> args, {
  String? id,
  String? signature,
}) => {
  'functionCall': {if (id != null) 'id': id, 'name': name, 'args': args},
  if (signature != null) 'thoughtSignature': signature,
};

/// Gemini palsu: membalas sesuai skrip, mencatat setiap request.
class _FakeGemini {
  _FakeGemini(this.script) {
    client = MockClient((request) async {
      requests.add(jsonDecode(request.body) as Map<String, dynamic>);
      final index = requests.length - 1;
      if (index >= script.length)
        return _json({
          'error': {'message': 'habis'},
        }, 500);
      final item = script[index];
      if (item is http.Response) return item;
      return _json(item);
    });
  }

  final List<Object> script;
  final List<Map<String, dynamic>> requests = [];
  late final MockClient client;

  AiInstructorService service() => AiInstructorService(
    apiKey: 'k',
    modelName: 'gemini-3.6-flash',
    client: client,
  );
}

List<dynamic> _contentsOf(Map<String, dynamic> request) =>
    request['contents'] as List<dynamic>;

List<String> _toolNames(Map<String, dynamic> request) {
  final tools = request['tools'] as List<dynamic>;
  final decls = (tools.first as Map)['functionDeclarations'] as List<dynamic>;
  return [for (final d in decls) (d as Map)['name'] as String];
}

void main() {
  group('AiToolExecutor: fungsi baca', () {
    test('get_user_profile_goal', () async {
      final r = (await _executor().execute(
        'get_user_profile_goal',
        {},
      )).response;
      expect(r['nickname'], 'Stepper');
      expect(r['daily_step_target'], 10000);
      expect(r['daily_calorie_target'], 550);
      expect(r['gender'], 'Laki-laki');
      expect(r['height_cm'], 180);
      expect(r['weight_kg'], 70);
    });

    test('get_today_steps', () async {
      final r = (await _executor().execute('get_today_steps', {})).response;
      expect(r['date'], '2026-12-06');
      expect(r['weekday'], 'Minggu');
      expect(r['steps'], 8621);
      expect(r['target'], 10000);
      expect(r['percent'], 86);
      expect(r['remaining'], 1379);
      expect(r['distance_km'], 6.44);
      expect(r['calories_kcal'], 406);
    });

    test('get_steps_by_date_range menghitung total dan rata-rata', () async {
      final r = (await _executor().execute(
        'get_steps_by_date_range',
        _args({'start_date': '2026-12-01', 'end_date': '2026-12-03'}),
      )).response;
      expect((r['days'] as List).length, 3);
      expect(r['total_steps'], 27500);
      expect(r['avg_per_day'], 9167);
      final third = (r['days'] as List)[2] as Map;
      expect(third['date'], '2026-12-03');
      expect(third['target_reached'], isTrue);
    });

    test('get_steps_by_date_range menolak argumen tidak valid', () async {
      Future<String> code(Map<String, Object?> a) async =>
          _error(
                await _executor().execute('get_steps_by_date_range', a),
              )['code']
              as String;

      expect(
        await code({'start_date': '1/12/2026', 'end_date': '2026-12-03'}),
        'invalid_argument',
      );
      expect(
        await code({'start_date': '2026-02-31', 'end_date': '2026-03-03'}),
        'invalid_argument',
      );
      expect(
        await code({'start_date': '2026-12-05', 'end_date': '2026-12-01'}),
        'invalid_range',
      );
      expect(
        await code({'start_date': '2026-12-07', 'end_date': '2026-12-09'}),
        'date_in_future',
      );
      expect(
        await code({'start_date': '2026-09-01', 'end_date': '2026-12-01'}),
        'range_too_long',
      );
      expect(await code({'start_date': '2026-12-01'}), 'invalid_argument');
    });

    test(
      'get_steps_by_date_range memotong end_date yang melewati hari ini',
      () async {
        final r = (await _executor().execute(
          'get_steps_by_date_range',
          _args({'start_date': '2026-12-05', 'end_date': '2026-12-20'}),
        )).response;
        expect((r['days'] as List).length, 2);
        expect(r['note'], isNotNull);
      },
    );

    test(
      'get_weekly_summary minggu ini hanya menghitung hari yang berjalan',
      () async {
        final r = (await _executor().execute(
          'get_weekly_summary',
          {},
        )).response;
        expect(r['week_start'], '2026-11-30');
        expect(r['week_end'], '2026-12-06');
        expect(r['is_current_week'], isTrue);
        expect(r['days_elapsed'], 7);
        expect(r['total_steps'], 56621);
        expect(r['avg_per_day'], 8089);
        expect(r['days_target_reached'], 1);
        expect((r['best_day'] as Map)['steps'], 10500);
        expect((r['lowest_day'] as Map)['date'], '2026-12-04');
        expect((r['days'] as List).length, 7);
      },
    );

    test('get_weekly_summary minggu lalu', () async {
      final r = (await _executor().execute(
        'get_weekly_summary',
        _args({'week_offset': -1}),
      )).response;
      expect(r['week_start'], '2026-11-23');
      expect(r['is_current_week'], isFalse);
      expect(r['total_steps'], 49000);
      expect(r['avg_per_day'], 7000);
      expect(r['days_target_reached'], 1);
    });

    test(
      'get_weekly_summary: hari sebelum profil dibuat tidak dihitung (BR-09)',
      () async {
        final r = (await _executor(
          profile: _profile(createdAt: DateTime(2026, 12, 3)),
        ).execute('get_weekly_summary', {})).response;
        expect(r['days_elapsed'], 4);
        expect(r['total_steps'], 10500 + 6000 + 7500 + 8621);
        expect(r['avg_per_day'], 8155);
      },
    );

    test('get_weekly_summary menolak week_offset tidak valid', () async {
      Future<String> code(Object? offset) async =>
          _error(
                await _executor().execute(
                  'get_weekly_summary',
                  _args({'week_offset': offset}),
                ),
              )['code']
              as String;

      expect(await code(1), 'invalid_argument');
      expect(await code(-53), 'invalid_argument');
      expect(await code('lalu'), 'invalid_argument');
      expect(await code(-1.5), 'invalid_argument');
    });

    test('get_weekly_averages', () async {
      final r = (await _executor().execute(
        'get_weekly_averages',
        _args({'num_weeks': 2}),
      )).response;
      final weeks = r['weeks'] as List;
      expect(weeks.length, 2);
      expect((weeks[0] as Map)['week_start'], '2026-11-30');
      expect((weeks[0] as Map)['avg_per_day'], 8089);
      expect((weeks[1] as Map)['week_start'], '2026-11-23');
      expect((weeks[1] as Map)['avg_per_day'], 7000);
    });

    test('get_weekly_averages: default 4 minggu dan batas 1-12', () async {
      final def = (await _executor().execute(
        'get_weekly_averages',
        {},
      )).response;
      expect((def['weeks'] as List).length, 4);

      for (final bad in [0, 13, 'banyak']) {
        final out = await _executor().execute(
          'get_weekly_averages',
          _args({'num_weeks': bad}),
        );
        expect(_error(out)['code'], 'invalid_argument');
      }
    });

    test('fungsi tidak dikenal dan error internal tidak melempar', () async {
      final unknown = await _executor().execute('hapus_semua_data', {});
      expect(_error(unknown)['code'], 'unknown_function');

      final broken = await _executor(
        loader: (from, to) async => throw StateError('db rusak'),
      ).execute('get_today_steps', {});
      expect(_error(broken)['code'], 'internal_error');
    });
  });

  group('AiToolExecutor: propose_step_target', () {
    test('usulan valid -> menunggu konfirmasi, target TIDAK berubah', () async {
      final executor = _executor();
      final out = await executor.execute(
        'propose_step_target',
        _args({
          'new_target': 11000,
          'reason': 'Rata-ratamu stabil di atas 8.000.',
        }),
      );

      expect(out.response['status'], 'pending_user_confirmation');
      expect(out.response['applied'], isFalse);
      expect(out.response['current_target'], 10000);
      expect(out.response['proposed_target'], 11000);

      final p = executor.proposal!;
      expect(p.currentTarget, 10000);
      expect(p.proposedTarget, 11000);
      expect(p.status, ProposalStatus.pending);
      expect(p.isIncrease, isTrue);
      expect(p.delta, 1000);
      expect(p.reason, 'Rata-ratamu stabil di atas 8.000.');
    });

    test(
      'menerima bilangan bulat berbentuk double dan bisa menurunkan target',
      () async {
        final executor = _executor();
        await executor.execute(
          'propose_step_target',
          _args({'new_target': 9000.0, 'reason': 'Pemulihan.'}),
        );
        expect(executor.proposal!.proposedTarget, 9000);
        expect(executor.proposal!.isIncrease, isFalse);
      },
    );

    test('menolak target tidak valid dan tidak membuat usulan', () async {
      final cases = <(Map<String, Object?>, String)>[
        ({'new_target': 50000, 'reason': 'x'}, 'out_of_range'),
        ({'new_target': 4500, 'reason': 'x'}, 'out_of_range'),
        ({'new_target': 10250, 'reason': 'x'}, 'invalid_step'),
        ({'new_target': 10000, 'reason': 'x'}, 'same_as_current'),
        ({'new_target': '11000', 'reason': 'x'}, 'invalid_argument'),
        ({'new_target': 10500.5, 'reason': 'x'}, 'invalid_argument'),
        ({'reason': 'x'}, 'invalid_argument'),
        ({'new_target': 11000}, 'invalid_argument'),
        ({'new_target': 11000, 'reason': '   '}, 'invalid_argument'),
      ];
      for (final (args, code) in cases) {
        final executor = _executor();
        final out = await executor.execute('propose_step_target', args);
        expect(_error(out)['code'], code, reason: '$args');
        expect(executor.proposal, isNull, reason: '$args');
      }
    });

    test('alasan terlalu panjang dipotong', () async {
      final executor = _executor();
      await executor.execute(
        'propose_step_target',
        _args({'new_target': 11000, 'reason': 'a' * 1000}),
      );
      expect(
        executor.proposal!.reason.length <= AiToolExecutor.maxReasonLength,
        isTrue,
      );
    });
  });

  group('deklarasi fungsi', () {
    test('enam fungsi, parameter wajib ada di properties', () {
      final names = [for (final d in AiToolDeclarations.all) d['name']];
      expect(names, [
        'get_user_profile_goal',
        'get_today_steps',
        'get_steps_by_date_range',
        'get_weekly_summary',
        'get_weekly_averages',
        'propose_step_target',
      ]);

      for (final d in AiToolDeclarations.all) {
        final params = d['parameters'] as Map<String, Object?>?;
        if (params == null) continue;
        final props = params['properties'] as Map<String, Object?>;
        final required = (params['required'] as List<Object?>?) ?? const [];
        for (final r in required) {
          expect(props.containsKey(r), isTrue, reason: '${d['name']}.$r');
        }
      }
      // Harus bisa di-encode ke JSON.
      expect(jsonEncode(AiToolDeclarations.all), isNotNull);
    });
  });

  group('AiInstructorService.respond: function calling Gemini 3.x', () {
    test('alur lengkap: baca data lalu usulkan target, signature dan id dikembalikan utuh', () async {
      final fake = _FakeGemini([
        _modelParts([
          _call(
            'get_weekly_summary',
            {'week_offset': 0},
            id: 'call_1',
            signature: 'SIG_A',
          ),
        ]),
        _modelParts([
          _call(
            'propose_step_target',
            {'new_target': 11000, 'reason': 'Rata-ratamu 8.089 dan stabil.'},
            id: 'call_2',
            signature: 'SIG_B',
          ),
        ]),
        _text('Aku usulkan **11.000** langkah. Tekan Terapkan kalau setuju.'),
      ]);

      final executor = _executor();
      final reply = await fake.service().respond(
        context: _context(),
        history: [_user('Beri rekomendasi penyesuaian target')],
        tools: executor,
      );

      expect(reply.text, contains('11.000'));
      expect(reply.functionRounds, 2);
      expect(reply.proposal, isNotNull);
      expect(reply.proposal!.proposedTarget, 11000);
      expect(reply.proposal!.status, ProposalStatus.pending);
      expect(fake.requests.length, 3);

      // Request 1: fungsi dideklarasikan, tanpa toolConfig / generationConfig.
      expect(_toolNames(fake.requests[0]).length, 6);
      expect(fake.requests[0].containsKey('toolConfig'), isFalse);
      expect(fake.requests[0].containsKey('generationConfig'), isFalse);

      // Request 2: turn model dikembalikan APA ADANYA + functionResponse cocok.
      final c2 = _contentsOf(fake.requests[1]);
      expect(c2.map((c) => (c as Map)['role']).toList(), [
        'user',
        'model',
        'user',
      ]);
      final modelPart = ((c2[1] as Map)['parts'] as List).first as Map;
      expect(modelPart['thoughtSignature'], 'SIG_A');
      expect((modelPart['functionCall'] as Map)['id'], 'call_1');
      final fr =
          (((c2[2] as Map)['parts'] as List).first as Map)['functionResponse']
              as Map;
      expect(fr['id'], 'call_1');
      expect(fr['name'], 'get_weekly_summary');
      expect((fr['response'] as Map)['week_start'], '2026-11-30');

      // Request 3: kedua putaran ada dan signature kedua juga utuh.
      final c3 = _contentsOf(fake.requests[2]);
      expect(c3.length, 5);
      expect(c3.map((c) => (c as Map)['role']).toList(), [
        'user',
        'model',
        'user',
        'model',
        'user',
      ]);
      final modelPart2 = ((c3[3] as Map)['parts'] as List).first as Map;
      expect(modelPart2['thoughtSignature'], 'SIG_B');
      final fr2 =
          (((c3[4] as Map)['parts'] as List).first as Map)['functionResponse']
              as Map;
      expect(fr2['id'], 'call_2');
      expect(fr2['name'], 'propose_step_target');
      expect((fr2['response'] as Map)['applied'], isFalse);
      expect((fr2['response'] as Map)['status'], 'pending_user_confirmation');

      // Selalu diakhiri turn user.
      for (final r in fake.requests) {
        expect((_contentsOf(r).last as Map)['role'], 'user');
      }
    });

    test(
      'panggilan paralel: jumlah, urutan, id, dan nama functionResponse cocok',
      () async {
        final fake = _FakeGemini([
          _modelParts([
            _call('get_today_steps', {}, id: 'p1', signature: 'SIG_P'),
            _call('get_user_profile_goal', {}, id: 'p2'),
          ]),
          _text('Hari ini 8.621 langkah.'),
        ]);

        final reply = await fake.service().respond(
          context: _context(),
          history: [_user('Progres hari ini?')],
          tools: _executor(),
        );

        expect(reply.proposal, isNull);
        final c2 = _contentsOf(fake.requests[1]);
        final modelParts = (c2[1] as Map)['parts'] as List;
        expect(modelParts.length, 2);
        expect((modelParts[0] as Map)['thoughtSignature'], 'SIG_P');
        expect((modelParts[1] as Map).containsKey('thoughtSignature'), isFalse);

        final responses = (c2[2] as Map)['parts'] as List;
        expect(responses.length, 2);
        final r0 = (responses[0] as Map)['functionResponse'] as Map;
        final r1 = (responses[1] as Map)['functionResponse'] as Map;
        expect([r0['id'], r0['name']], ['p1', 'get_today_steps']);
        expect([r1['id'], r1['name']], ['p2', 'get_user_profile_goal']);
      },
    );

    test('teks pembuka yang menyertai functionCall tidak mengganggu', () async {
      final fake = _FakeGemini([
        _modelParts([
          {'text': 'Sebentar, aku cek datamu dulu.'},
          _call('get_today_steps', {}, id: 'x1', signature: 'S'),
        ]),
        _text('Jawaban akhir.'),
      ]);
      final reply = await fake.service().respond(
        context: _context(),
        history: [_user('Halo')],
        tools: _executor(),
      );
      expect(reply.text, 'Jawaban akhir.');
      final modelParts =
          ((_contentsOf(fake.requests[1])[1] as Map)['parts'] as List);
      expect(modelParts.length, 2);
    });

    test(
      'functionCall tanpa id: functionResponse tidak mengarang id',
      () async {
        final fake = _FakeGemini([
          _modelParts([_call('get_today_steps', {})]),
          _text('Oke.'),
        ]);
        await fake.service().respond(
          context: _context(),
          history: [_user('Halo')],
          tools: _executor(),
        );
        final fr =
            ((((_contentsOf(fake.requests[1])[2] as Map)['parts'] as List).first
                    as Map)['functionResponse'])
                as Map;
        expect(fr.containsKey('id'), isFalse);
        expect(fr['name'], 'get_today_steps');
      },
    );

    test(
      'usulan tidak valid: error dikembalikan ke model, tidak ada usulan',
      () async {
        final fake = _FakeGemini([
          _modelParts([
            _call('propose_step_target', {
              'new_target': 99999,
              'reason': 'x',
            }, id: 'b1'),
          ]),
          _text('Maaf, kita coba angka lain.'),
        ]);
        final reply = await fake.service().respond(
          context: _context(),
          history: [_user('Naikkan target')],
          tools: _executor(),
        );
        expect(reply.proposal, isNull);
        final fr =
            ((((_contentsOf(fake.requests[1])[2] as Map)['parts'] as List).first
                    as Map)['functionResponse'])
                as Map;
        expect(
          ((fr['response'] as Map)['error'] as Map)['code'],
          'out_of_range',
        );
      },
    );

    test('batas 5 putaran: putaran ke-6 dipaksa teks (mode NONE)', () async {
      final fake = _FakeGemini([
        for (var i = 1; i <= 5; i++)
          _modelParts([
            _call('get_today_steps', {}, id: 'c$i', signature: 'S$i'),
          ]),
        _text('Ringkasan akhir.'),
      ]);
      final reply = await fake.service().respond(
        context: _context(),
        history: [_user('Analisis')],
        tools: _executor(),
      );

      expect(reply.text, 'Ringkasan akhir.');
      expect(reply.functionRounds, 5);
      expect(fake.requests.length, 6);
      for (var i = 0; i < 5; i++) {
        expect(
          fake.requests[i].containsKey('toolConfig'),
          isFalse,
          reason: 'req $i',
        );
      }
      final last = fake.requests[5];
      expect(
        ((last['toolConfig'] as Map)['functionCallingConfig'] as Map)['mode'],
        'NONE',
      );
      expect(_toolNames(last).length, 6);
    });

    test('model tetap memanggil fungsi setelah batas -> AiException', () async {
      final fake = _FakeGemini([
        for (var i = 1; i <= 6; i++)
          _modelParts([
            _call('get_today_steps', {}, id: 'c$i', signature: 'S$i'),
          ]),
      ]);
      await expectLater(
        fake.service().respond(
          context: _context(),
          history: [_user('Analisis')],
          tools: _executor(),
        ),
        throwsA(isA<AiException>()),
      );
      expect(fake.requests.length, 6);
    });

    test('MALFORMED_FUNCTION_CALL: diulang sekali lalu berhasil', () async {
      final fake = _FakeGemini([
        {
          'candidates': [
            {'finishReason': 'MALFORMED_FUNCTION_CALL'},
          ],
        },
        _text('Berhasil.'),
      ]);
      final reply = await fake.service().respond(
        context: _context(),
        history: [_user('Halo')],
        tools: _executor(),
      );
      expect(reply.text, 'Berhasil.');
      expect(fake.requests.length, 2);
    });

    test('MALFORMED_FUNCTION_CALL berulang -> AiException', () async {
      final malformed = {
        'candidates': [
          {'finishReason': 'MALFORMED_FUNCTION_CALL'},
        ],
      };
      final fake = _FakeGemini([malformed, malformed, malformed]);
      await expectLater(
        fake.service().respond(
          context: _context(),
          history: [_user('Halo')],
          tools: _executor(),
        ),
        throwsA(isA<AiException>()),
      );
      expect(fake.requests.length, 2);
    });

    test('error HTTP di tengah loop -> AiException ramah', () async {
      final fake = _FakeGemini([
        _modelParts([_call('get_today_steps', {}, id: 'a', signature: 'S')]),
        _json({
          'error': {'message': 'Quota'},
        }, 429),
      ]);
      await expectLater(
        fake.service().respond(
          context: _context(),
          history: [_user('Halo')],
          tools: _executor(),
        ),
        throwsA(
          isA<AiException>().having(
            (e) => e.message,
            'message',
            contains('Batas'),
          ),
        ),
      );
    });

    test(
      'tanpa tools: tidak ada tools/toolConfig dan perilaku lama tetap',
      () async {
        final fake = _FakeGemini([_text('Halo juga!')]);
        final reply = await fake.service().respond(
          context: _context(),
          history: [_user('Halo')],
        );
        expect(reply.text, 'Halo juga!');
        expect(reply.proposal, isNull);
        expect(fake.requests.first.containsKey('tools'), isFalse);
        expect(fake.requests.first.containsKey('toolConfig'), isFalse);
      },
    );

    test('reply() lama tetap mengembalikan teks', () async {
      final fake = _FakeGemini([_text('Teks saja.')]);
      final text = await fake.service().reply(
        context: _context(),
        history: [_user('Halo')],
      );
      expect(text, 'Teks saja.');
    });
  });

  group('system prompt', () {
    test(
      'dengan tools: aturan usulan + konfirmasi; tanpa tools: tidak ada',
      () {
        final withTools = AiInstructorService.buildSystemPrompt(
          _context(),
          toolsEnabled: true,
        );
        expect(withTools, contains('propose_step_target'));
        expect(withTools, contains('Terapkan'));
        expect(withTools, contains('kelipatan 500'));
        expect(withTools, contains('Stevi'));
        expect(withTools, contains('8.621'));

        final plain = AiInstructorService.buildSystemPrompt(_context());
        expect(plain.contains('propose_step_target'), isFalse);
        expect(plain, contains('menu Profil'));
      },
    );
  });
}
