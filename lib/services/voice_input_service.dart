import 'dart:io';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

class VoiceInputService extends ChangeNotifier {
  VoiceInputService({
    SpeechToText? speech,
    this.onSessionCompleted,
  }) : _speech = speech ?? SpeechToText();

  final SpeechToText _speech;
  final void Function(String finalText)? onSessionCompleted;

  bool _initialized = false;
  bool _isListening = false;
  String _transcript = '';
  String? _errorMessage;

  bool get isListening => _isListening;
  String get transcript => _transcript;
  String? get errorMessage => _errorMessage;

  Future<bool> hasInternetConnection() async {
    if (kIsWeb) return true;
    try {
      final result = await InternetAddress.lookup('dns.google')
          .timeout(const Duration(seconds: 3));
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } on SocketException {
      return false;
    } on TimeoutException {
      return false;
    }
  }

  Future<bool> _ensureReady() async {
    _errorMessage = null;

    final status = await Permission.microphone.request();
    if (!status.isGranted) {
      _errorMessage = status.isPermanentlyDenied
          ? 'Izin mikrofon diblokir. Aktifkan lewat Pengaturan aplikasi.'
          : 'Izin mikrofon diperlukan untuk input suara.';
      notifyListeners();
      return false;
    }

    if (!_initialized) {
      _initialized = await _speech.initialize(
        onStatus: (status) {
          if (status == 'done' || status == 'notListening') {
            if (_isListening) {
              _isListening = false;
              final completedText = _transcript.trim();
              notifyListeners();
              if (completedText.isNotEmpty) {
                onSessionCompleted?.call(completedText);
              }
            }
          }
        },
        onError: (error) {
          final hadText = _transcript.trim().isNotEmpty;
          _isListening = false;
          if (!(hadText &&
              (error.errorMsg == 'error_speech_timeout' ||
                  error.errorMsg == 'error_no_match'))) {
            _errorMessage = _mapError(error.errorMsg);
          }
          notifyListeners();
          if (hadText) {
            onSessionCompleted?.call(_transcript.trim());
          }
        },
      );
    }

    if (!_initialized) {
      _errorMessage = 'Layanan pengenalan suara tidak tersedia di perangkat.';
      notifyListeners();
      return false;
    }

    return true;
  }

  Future<void> startListening({String initialText = ''}) async {
    if (_isListening) return;

    final online = await hasInternetConnection();
    if (!online) {
      _errorMessage = 'Tidak ada koneksi internet. Aktifkan jaringan untuk memakai mikrofon.';
      notifyListeners();
      return;
    }

    final ready = await _ensureReady();
    if (!ready) return;

    _transcript = initialText;
    _errorMessage = null;
    _isListening = true;
    notifyListeners();

    await _speech.listen(
      localeId: 'id_ID',
      onResult: _onResult,
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 6),
      listenOptions: SpeechListenOptions(
        partialResults: true,
        cancelOnError: true,
        listenMode: ListenMode.dictation,
      ),
    );
  }

  void _onResult(SpeechRecognitionResult result) {
    final words = result.recognizedWords.trim();
    if (words.isNotEmpty) {
      _transcript = words;
      notifyListeners();
    }
  }

  /// Menghentikan pendengaran dan mengembalikan hasil teks untuk direview.
  Future<String> stopListening() async {
    if (_isListening) {
      await _speech.stop();
      _isListening = false;
      notifyListeners();
    }
    return _transcript.trim();
  }

  Future<void> cancelListening() async {
    if (_isListening || _speech.isListening) {
      await _speech.cancel();
      _isListening = false;
      notifyListeners();
    }
  }

  String _mapError(String code) {
    switch (code) {
      case 'error_no_match':
      case 'error_speech_timeout':
        return 'Suara belum tertangkap. Coba bicara lebih jelas.';
      case 'error_network':
      case 'error_network_timeout':
        return 'Koneksi bermasalah saat mengenali suara.';
      case 'error_audio_capture':
      case 'error_permission':
        return 'Mikrofon tidak dapat diakses.';
      default:
        return 'Gagal mengenali suara. Coba lagi.';
    }
  }

  @override
  void dispose() {
    _speech.cancel();
    super.dispose();
  }
}