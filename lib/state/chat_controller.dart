import 'package:flutter/foundation.dart';
import '../data/models/chat_message.dart';
import '../data/repositories/chat_repository.dart';
import '../services/ai_instructor_service.dart';
import 'app_state.dart';

class ChatController extends ChangeNotifier {
  ChatController({
    required AppState appState,
    required ChatRepository repository,
    required AiInstructorService ai,
  })  : _app = appState,
        _repo = repository,
        _ai = ai;

  final AppState _app;
  final ChatRepository _repo;
  final AiInstructorService _ai;

  final List<ChatMessage> _messages = [];
  int? _sessionId;
  bool _loading = false;
  bool _sending = false;
  String? _errorText;
  DateTime _greetingAt = DateTime.now();

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get isSending => _sending;
  String? get errorText => _errorText;
  String get modelName => _ai.modelName;

  /// Jam yang ditampilkan pada sapaan awal Stevi.
  DateTime get greetingTime => _greetingAt;

  /// Memuat riwayat obrolan dari database.
  Future<void> ensureLoaded() async {
    if (_sessionId != null || _loading || _app.profile == null) return;
    _loading = true;
    try {
      final sessionId = await _repo.getOrCreateChatSession();
      var loaded = await _repo.messages(sessionId);

      // Versi lama aplikasi menyimpan sapaan sebagai pesan pertama (peran
      // 'model'). Sekarang sapaan tidak disimpan, dan percakapan nyata selalu
      // diawali pesan pengguna, jadi pesan pertama berperan 'model' pasti
      // sapaan lama dan dibuang agar tidak muncul dobel dengan nama usang.
      if (loaded.isNotEmpty && !loaded.first.isUser && loaded.first.id != null) {
        await _repo.deleteMessage(loaded.first.id!);
        loaded = loaded.sublist(1);
      }

      _sessionId = sessionId;
      _messages
        ..clear()
        ..addAll(loaded);
      _greetingAt = DateTime.now();
    } finally {
      _loading = false;
    }
    notifyListeners();
  }

  Future<void> send(String text) async {
    final content = text.trim();
    final sessionId = _sessionId;
    if (content.isEmpty || _sending || sessionId == null) return;
    if (!_app.settings.aiConsentGiven) return;

    _errorText = null;
    final saved = await _repo.add(
      sessionId: sessionId,
      role: ChatMessage.roleUser,
      content: content,
    );
    _messages.add(saved);
    _sending = true;
    notifyListeners();

    await _requestReply(sessionId);
  }

  /// Mengirim ulang pesan pengguna yang gagal.
  Future<void> retry(int messageId) async {
    final sessionId = _sessionId;
    if (_sending || sessionId == null) return;
    final index = _messages.indexWhere((m) => m.id == messageId);
    if (index < 0 || !_messages[index].isFailed) return;
    if (!_app.settings.aiConsentGiven) return;

    _errorText = null;
    await _repo.setStatus(messageId, ChatMessage.statusSent);
    _messages[index] = _messages[index].copyWith(status: ChatMessage.statusSent);
    _sending = true;
    notifyListeners();

    await _requestReply(sessionId);
  }

  /// Menghapus seluruh riwayat obrolan. Sapaan Stevi otomatis muncul lagi
  /// karena dibuat saat layar digambar.
  /// Tidak melakukan apa-apa saat Stevi sedang menjawab, supaya balasan
  /// yang datang terlambat tidak masuk ke percakapan yang sudah dihapus.
  Future<void> clearHistory() async {
    final sessionId = _sessionId;
    if (sessionId == null || _sending) return;

    await _repo.clearHistory(sessionId);
    _messages.clear();
    _errorText = null;
    _greetingAt = DateTime.now();
    notifyListeners();
  }

  Future<void> _requestReply(int sessionId) async {
    try {
      final reply = await _ai.reply(
        context: _app.buildAiContext(),
        history: List<ChatMessage>.of(_messages),
      );
      final saved = await _repo.add(
        sessionId: sessionId,
        role: ChatMessage.roleModel,
        content: reply,
      );
      _messages.add(saved);
    } on AiException catch (e) {
      await _markLastUserMessageFailed();
      _errorText = e.message;
    } catch (_) {
      await _markLastUserMessageFailed();
      _errorText = 'Terjadi kesalahan tak terduga. Coba lagi.';
    } finally {
      _sending = false;
      notifyListeners();
    }
  }

  Future<void> _markLastUserMessageFailed() async {
    for (var i = _messages.length - 1; i >= 0; i--) {
      final message = _messages[i];
      if (message.isUser && message.id != null) {
        await _repo.setStatus(message.id!, ChatMessage.statusFailed);
        _messages[i] = message.copyWith(status: ChatMessage.statusFailed);
        return;
      }
    }
  }
}