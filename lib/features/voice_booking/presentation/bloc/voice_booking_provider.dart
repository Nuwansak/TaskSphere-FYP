import 'package:flutter/material.dart';
import '../../../../core/backend/voice_service.dart';
import '../../../../core/utils/voice_command_parser.dart';
import '../../../home/presentation/bloc/matching_provider.dart';

enum VoiceBookingStatus {
  idle,
  listening,
  processing,
  confirmationPending,
  booking,
  success,
  error,
  permissionDenied,
}

class VoiceBookingProvider extends ChangeNotifier {
  final VoiceService _voiceService;
  final MatchingProvider _matchingProvider;

  VoiceBookingStatus _status = VoiceBookingStatus.idle;
  String _transcript = '';
  ParsedCommand? _parsedCommand;
  String? _spokenResponse;
  String? _errorMessage;
  bool _isListening = false;

  VoiceBookingStatus get status => _status;
  String get transcript => _transcript;
  ParsedCommand? get parsedCommand => _parsedCommand;
  String? get spokenResponse => _spokenResponse;
  String? get errorMessage => _errorMessage;
  bool get isListening => _isListening;

  VoiceBookingProvider({
    required VoiceService voiceService,
    required MatchingProvider matchingProvider,
  })  : _voiceService = voiceService,
        _matchingProvider = matchingProvider;

  Future<void> startListening() async {
    _status = VoiceBookingStatus.listening;
    _transcript = '';
    _isListening = true;
    notifyListeners();

    final initialized = await _voiceService.initialize();
    if (!initialized) {
      _status = VoiceBookingStatus.permissionDenied;
      _errorMessage = 'Microphone permission is required for voice booking.';
      _isListening = false;
      notifyListeners();
      return;
    }

    await _voiceService.speak('Listening. Tell me what service you need.');
    await _voiceService.startListening((transcript) {
      _onTranscriptReceived(transcript);
    });
  }

  void _onTranscriptReceived(String transcript) async {
    _transcript = transcript;
    _status = VoiceBookingStatus.processing;
    notifyListeners();

    final command = VoiceCommandParser.parse(transcript);
    _parsedCommand = command;

    _spokenResponse = _buildSpokenResponse(command);
    await _voiceService.speak(_spokenResponse!);

    if (command.confidence >= 0.6) {
      _status = VoiceBookingStatus.confirmationPending;
    } else {
      _status = VoiceBookingStatus.error;
      _errorMessage = "I didn't quite understand. Please try again.";
    }
    _isListening = false;
    notifyListeners();
  }

  String _buildSpokenResponse(ParsedCommand command) {
    final cat = command.serviceCategory;
    final day = command.dayReference;
    final time = command.timeOfDay;

    if (cat != null && day != null && time != null) {
      return 'I heard you need a $cat $day $time. Shall I find available providers?';
    } else if (cat != null && day != null) {
      return 'I heard you need a $cat on $day. Shall I search?';
    } else if (cat != null) {
      return 'I heard you need $cat work. Shall I find providers?';
    } else {
      return "I didn't catch which service you need. Please say something like: book a cleaner for tomorrow morning.";
    }
  }

  // Callback to navigate after confirmation — set by the VoiceBookingPage
  Function(String category, String? notes)? onConfirmed;

  Future<void> confirmBooking() async {
    if (_parsedCommand?.serviceCategory == null) return;

    _status = VoiceBookingStatus.booking;
    notifyListeners();

    final category = _parsedCommand!.serviceCategory!;
    final notes = _parsedCommand!.intentDescription;

    await _matchingProvider.loadMatches(category);
    
    await _voiceService.speak('Great! Here are the available providers for you.');
    _status = VoiceBookingStatus.success;
    _lastCategory = category;
    _lastNotes = notes;
    notifyListeners();
  }

  String? _lastCategory;
  String? _lastNotes;
  String? get lastCategory => _lastCategory;
  String? get lastNotes => _lastNotes;

  /// Processes a typed text command through the same NLP pipeline as voice.
  /// Used as a fallback when STT is unavailable (e.g., on emulators).
  void processTextCommand(String text) {
    _transcript = text;
    _status = VoiceBookingStatus.processing;
    notifyListeners();
    _onTranscriptReceived(text);
  }

  void cancelAndReset() {
    _status = VoiceBookingStatus.idle;
    _transcript = '';
    _parsedCommand = null;
    _spokenResponse = null;
    _errorMessage = null;
    _isListening = false;
    _voiceService.speak('Okay, cancelled.');
    notifyListeners();
  }

  Future<void> retryListening() async {
    _status = VoiceBookingStatus.idle;
    notifyListeners();
    await startListening();
  }

  @override
  void dispose() {
    _voiceService.dispose();
    super.dispose();
  }
}
