import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:permission_handler/permission_handler.dart';

class VoiceService {
  final SpeechToText _stt = SpeechToText();
  final FlutterTts _tts = FlutterTts();
  bool _isInitialized = false;

  Future<bool> initialize() async {
    try {
      // Use a timeout to prevent hanging on broken devices
      return await Future.any([
        Future.delayed(const Duration(seconds: 5), () {
          print('VoiceService: Initialization timed out');
          return false;
        }),
        (() async {
          final status = await Permission.microphone.request();
          if (status.isDenied || status.isPermanentlyDenied) {
            return false;
          }

          bool sttAvailable = await _stt.initialize(
            onError: (error) => print('STT Error: $error'),
            onStatus: (status) => print('STT Status: $status'),
          ).timeout(const Duration(seconds: 3), onTimeout: () => false);

          if (sttAvailable) {
            await _tts.setLanguage('en-US');
            await _tts.setSpeechRate(0.5);
            await _tts.setPitch(1.0);
            _isInitialized = true;
            return true;
          }
          return false;
        })(),
      ]);
    } catch (e) {
      print('VoiceService: Error initializing: $e');
      return false;
    }
  }

  Future<void> startListening(Function(String transcript) onResult) async {
    if (!_isInitialized) {
      await initialize();
    }
    
    if (_isInitialized) {
      await _stt.listen(
        onResult: (result) => onResult(result.recognizedWords),
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 3),
        localeId: 'en_US',
      );
    }
  }

  Future<void> stopListening() async {
    await _stt.stop();
  }

  Future<void> speak(String text) async {
    await _tts.stop();
    await _tts.speak(text);
  }

  Future<void> dispose() async {
    await _stt.stop();
    await _tts.stop();
  }
}
