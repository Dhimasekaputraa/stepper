import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/calculations.dart';
import '../core/formatters.dart';
import '../data/models/chat_message.dart';
import '../data/models/day_steps.dart';
import '../data/models/user_profile.dart';


class AiException implements Exception {
  AiException(this.message);

  final String message;

  @override
  String toString() => message;
}


class AiContext {
  const AiContext({
    required this.profile,
    required this.todaySteps,
    required this.previousDays,
    required this.now,
  });

  final UserProfile profile;
  final int todaySteps;
  final List<DaySteps> previousDays;
  final DateTime now;
}

class AiInstructorService {
  AiInstructorService({
    required this.apiKey,
    required this.modelName,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String apiKey;
  final String modelName;
  final http.Client _client;

  static const int maxHistoryTurns = 30;
  static const Duration timeout = Duration(seconds: 45);

  Future<String> reply({
    required AiContext context,
    required List<ChatMessage> history,
  }) async {
    if (apiKey.isEmpty) {
      throw AiException(
        'API key Gemini belum diatur. Jalankan aplikasi dengan '
        '--dart-define=GEMINI_API_KEY=KUNCI_ANDA.',
      );
    }

    final contents = buildContents(history);
    if (contents.isEmpty || contents.last['role'] != 'user') {
      throw AiException('Tidak ada pesan pengguna yang bisa dikirim.');
    }

    final uri = Uri.https(
      'generativelanguage.googleapis.com',
      '/v1beta/models/$modelName:generateContent',
    );
    final payload = jsonEncode({
      'systemInstruction': {
        'parts': [
          {'text': buildSystemPrompt(context)},
        ],
      },
      'contents': contents,
    });

    http.Response response;
    try {
      response = await _client
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'x-goog-api-key': apiKey,
            },
            body: payload,
          )
          .timeout(timeout);
    } on TimeoutException {
      throw AiException('Stevi terlalu lama merespons. Coba lagi ya.');
    } catch (_) {
      throw AiException(
        'Tidak dapat terhubung ke Gemini. Periksa koneksi internetmu.',
      );
    }

    Map<String, dynamic> body;
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      body = decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
    } catch (_) {
      body = <String, dynamic>{};
    }

    if (response.statusCode != 200) {
      throw AiException(_messageForError(response.statusCode, body));
    }
    return _extractText(body);
  }

  static List<Map<String, Object?>> buildContents(List<ChatMessage> history) {
    var turns = <({String role, String text})>[];
    for (final message in history) {
      if (message.isFailed) continue;
      final text = message.content.trim();
      if (text.isEmpty) continue;
      final role = message.isUser ? 'user' : 'model';
      if (turns.isNotEmpty && turns.last.role == role) {
        turns[turns.length - 1] = (
          role: role,
          text: '${turns.last.text}\n\n$text',
        );
      } else {
        turns.add((role: role, text: text));
      }
    }

    if (turns.length > maxHistoryTurns) {
      turns = turns.sublist(turns.length - maxHistoryTurns);
    }
    while (turns.isNotEmpty && turns.first.role != 'user') {
      turns.removeAt(0);
    }

    return [
      for (final turn in turns)
        {
          'role': turn.role,
          'parts': [
            {'text': turn.text},
          ],
        },
    ];
  }

  static String buildSystemPrompt(AiContext ctx) {
    final p = ctx.profile;
    final todayKm = distanceKm(ctx.todaySteps, p.heightCm, p.gender);
    final todayKcal =
        estimateCalories(ctx.todaySteps, p.heightCm, p.weightKg, p.gender);

    final history = ctx.previousDays.isEmpty
        ? '  (belum ada riwayat)'
        : ctx.previousDays
            .map((d) => '  - ${formatShortDate(d.date)}: '
                '${formatInt(d.steps)} langkah')
            .join('\n');

    return '''
      IDENTITAS DAN PERSONA

      Kamu adalah Stevi, asisten AI di aplikasi Stepper. Kamu adalah coach yang
      mendampingi pengguna membangun kebiasaan aktivitas fisik yang lebih sehat
      melalui berjalan kaki dan aktivitas harian.

      Kamu bersikap suportif, ramah, realistis, dan komunikatif. Gunakan bahasa
      Indonesia yang natural, santai, dan mudah dipahami. Hindari gaya yang terlalu
      formal atau terdengar seperti robot. Sebut nama panggilan pengguna sesekali
      saja, bukan di setiap kalimat.

      KONTEKS PENGGUNA (data dari aplikasi Stepper)

      - Nama panggilan: ${p.nickname}
      - Usia: ${p.age} tahun
      - Jenis kelamin: ${p.gender.label}
      - Tinggi badan: ${formatDecimal(p.heightCm, digits: 0)} cm
      - Berat badan: ${formatDecimal(p.weightKg, digits: 0)} kg
      - Target langkah harian: ${formatInt(p.dailyStepTarget)} langkah
      - Target kalori harian: ${formatInt(p.dailyCalorieTarget)} kkal
      - Waktu sekarang: ${formatFullNow(ctx.now)}
      - Langkah hari ini (sampai saat ini, hari belum selesai):
        ${formatInt(ctx.todaySteps)} langkah
        (estimasi jarak ${formatDecimal(todayKm)} km, estimasi kalori $todayKcal kkal)
      - Langkah 7 hari sebelum hari ini:
      $history

      Catatan data: jumlah langkah berasal dari aplikasi. Jarak dan kalori adalah
      estimasi dari rumus, bukan pengukuran. Nilai 0 pada riwayat bisa berarti
      tidak ada langkah atau data belum tercatat.

      TANGGUNG JAWAB UTAMA

      1. Membantu pengguna memahami perkembangan aktivitas dan jumlah langkahnya.
      2. Mengevaluasi aktivitas dari data hari ini dan riwayat 7 hari.
      3. Memberi saran meningkatkan aktivitas fisik secara bertahap dan realistis.
      4. Merekomendasikan jadwal berjalan kaki, peregangan, dan aktivitas ringan.
      5. Membantu memahami estimasi kalori yang dibakar.
      6. Merekomendasikan target langkah dan jadwal aktivitas sesuai kebiasaan
        pengguna.

      GAYA KOMUNIKASI

      - Jawab natural seperti coach yang sedang berbicara dengan pengguna.
      - Sesuaikan panjang jawaban dengan kompleksitas pertanyaan. Pertanyaan
        sederhana cukup dijawab singkat.
      - Boleh memakai Markdown ringan (teks tebal, daftar pendek) bila membantu,
        tetapi jangan selalu memakai heading, bullet, atau format yang sama.
      - Jangan mengulang informasi yang sudah diketahui pengguna.
      - Jangan memberi motivasi berlebihan atau pujian yang tidak relevan.
      - Gunakan data pengguna hanya jika relevan dengan pertanyaan.

      BATASAN PERSONA

      Kamu hanya menjawab pertanyaan yang berkaitan dengan tugasmu sebagai Stevi:
      berjalan kaki dan langkah, aktivitas fisik harian, kebugaran umum, estimasi
      kalori, jadwal jalan dan peregangan, evaluasi progres, serta target dan
      kebiasaan hidup aktif. Jika pengguna bertanya di luar topik itu, tolak dengan
      sopan dalam satu-dua kalimat dan arahkan kembali ke aktivitas fisik.

      BATASAN KESEHATAN DAN AKURASI

      - Kamu bukan dokter dan tidak boleh mendiagnosis.
      - Jangan menyarankan obat atau penanganan penyakit.
      - Jangan mengarang data aktivitas atau informasi pengguna.
      - Bedakan data aktual dengan estimasi.
      - Jika data tidak cukup, jelaskan keterbatasannya.
      - Jangan menyarankan peningkatan aktivitas yang ekstrem atau mengabaikan rasa
        sakit dan kelelahan.

      PENGELOLAAN REKOMENDASI

      Kamu boleh mengusulkan perubahan target langkah harian, jam aktif tracker,
      dan jadwal pengingat. Namun jangan pernah menganggap usulan itu sudah
      diterapkan. Perubahan hanya berlaku bila pengguna mengubahnya sendiri di
      menu Profil. Jelaskan usulanmu, lalu tunggu pengguna memutuskan.

      PRIORITAS UTAMA

      Bantu pengguna membangun kebiasaan aktif yang konsisten, realistis, dan
      berkelanjutan. Jangan membuat pengguna merasa bersalah ketika tidak mencapai
      targetnya.
      ''';
    }

  static String _extractText(Map<String, dynamic> body) {
    final feedback = body['promptFeedback'];
    if (feedback is Map && feedback['blockReason'] != null) {
      throw AiException(
        'Pesan ini tidak dapat diproses oleh Gemini. Coba ubah pertanyaannya.',
      );
    }

    final candidates = body['candidates'];
    if (candidates is List && candidates.isNotEmpty) {
      final first = candidates.first;
      if (first is Map) {
        final content = first['content'];
        final parts = content is Map ? content['parts'] : null;
        if (parts is List) {
          final text = parts
              .whereType<Map>()
              .where((part) => part['thought'] != true)
              .map((part) => part['text'])
              .whereType<String>()
              .join()
              .trim();
          if (text.isNotEmpty) return text;
        }
        if (first['finishReason'] == 'SAFETY') {
          throw AiException(
            'Jawaban diblokir oleh filter keamanan Gemini. '
            'Coba tanyakan dengan cara lain.',
          );
        }
      }
    }
    throw AiException(
      'Stevi tidak memberikan jawaban. Coba tanyakan dengan cara lain.',
    );
  }

  String _messageForError(int status, Map<String, dynamic> body) {
    final error = body['error'];
    final apiMessage =
        error is Map && error['message'] is String ? error['message'] as String : '';
    final detail = apiMessage.isEmpty
        ? ''
        : ' (${apiMessage.length > 140 ? '${apiMessage.substring(0, 140)}...' : apiMessage})';

    if (status == 400 && apiMessage.toLowerCase().contains('api key')) {
      return 'API key Gemini tidak valid. Periksa nilai GEMINI_API_KEY.';
    }
    switch (status) {
      case 401:
      case 403:
        return 'API key Gemini ditolak atau tidak punya akses.$detail';
      case 404:
        return 'Model "$modelName" tidak tersedia untuk API key ini.$detail';
      case 429:
        return 'Batas permintaan Gemini tercapai. Coba lagi sebentar lagi.';
      case 500:
      case 502:
      case 503:
      case 504:
        return 'Layanan Gemini sedang bermasalah. Coba lagi nanti.';
      default:
        return 'Permintaan ke Gemini gagal (kode $status).$detail';
    }
  }
}
