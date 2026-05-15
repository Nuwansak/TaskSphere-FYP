class ParsedCommand {
  final String? serviceCategory; // e.g. 'cleaning', 'plumbing', 'technician'
  final String? timeOfDay; // 'morning', 'afternoon', 'evening'
  final String? dayReference; // 'today', 'tomorrow', or a day name
  final bool isBookingIntent; // true if the user wants to book something
  final bool isCancelIntent; // true if the user wants to cancel
  final bool isStatusIntent; // true if the user is asking about a booking
  final double confidence; // 0.0 to 1.0
  final String originalTranscript;
  final String? intentDescription; // pre-fills notes, e.g. "fix leaking tap"

  ParsedCommand({
    this.serviceCategory,
    this.timeOfDay,
    this.dayReference,
    this.isBookingIntent = false,
    this.isCancelIntent = false,
    this.isStatusIntent = false,
    this.confidence = 0.0,
    required this.originalTranscript,
    this.intentDescription,
  });
}

class VoiceCommandParser {
  static const categoryMap = {
    'Home Care': ['home care', 'domestic', 'cleaning', 'housekeeping', 'maid', 'sweep', 'mop', 'cook', 'nanny', 'house help'],
    'Technician': ['technician', 'tech', 'repair', 'fix', 'mechanic', 'it support', 'ac', 'air conditioner', 'appliance', 'laptop', 'tv', 'refrigerator', 'fridge'],
    'Beauticians': ['beautician', 'beauty', 'makeup', 'make up', 'hair', 'salon', 'facial', 'massage', 'cosmetic', 'grooming', 'pedicure', 'manicure'],
    'Plumbing': ['plumb', 'plumber', 'pipe', 'leak', 'tap', 'water', 'drain', 'bathroom', 'toilet', 'shower', 'sink'],
    'Care Taker': ['care taker', 'caretaker', 'elderly care', 'baby sitter', 'babysitter', 'nurse helper', 'companion', 'patient care', 'disability care'],
    'Health Care': ['health care', 'healthcare', 'medical', 'doctor', 'nurse', 'physio', 'therapy', 'treatment', 'medicine', 'clinic', 'first aid', 'wound'],
  };

  // Keywords that signal the job description (what needs to be done)
  static const _intentPrefixes = ['to ', 'for ', 'fix ', 'repair '];

  static ParsedCommand parse(String transcript) {
    final text = transcript.toLowerCase().trim();
    
    // Step B — Detect intent
    bool isBooking = _containsAny(text, ['book', 'need', 'want', 'hire', 'schedule', 'find me', 'get me', 'i need', 'can i book', 'i want to book']);
    bool isCancel = _containsAny(text, ['cancel', 'stop', 'remove booking', 'delete booking']);
    bool isStatus = _containsAny(text, ['status', 'where is', 'when is', 'what time', 'my booking', 'check my']);

    // Step C — Extract service category
    String? category;
    for (var entry in categoryMap.entries) {
      if (_containsAny(text, entry.value)) {
        category = entry.key;
        break;
      }
    }

    // Step D — Extract time of day
    String? timeOfDay;
    if (text.contains('morning') || _containsTimeRange(text, 6, 11)) {
      timeOfDay = 'morning';
    } else if (text.contains('afternoon') || _containsTimeRange(text, 12, 16)) {
      timeOfDay = 'afternoon';
    } else if (text.contains('evening') || _containsTimeRange(text, 17, 21)) {
      timeOfDay = 'evening';
    }

    // Step E — Extract day reference
    String? dayReference;
    final days = ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday'];
    if (text.contains('today')) {
      dayReference = 'today';
    } else if (text.contains('tomorrow')) {
      dayReference = 'tomorrow';
    } else {
      for (var day in days) {
        if (text.contains(day)) {
          dayReference = day;
          break;
        }
      }
    }

    // Step E2 — Extract intent description for notes
    String? intentDescription;
    for (final prefix in _intentPrefixes) {
      final idx = text.indexOf(prefix);
      if (idx != -1) {
        final extracted = transcript.substring(idx + prefix.length).trim();
        if (extracted.length > 3) {
          intentDescription = extracted;
          break;
        }
      }
    }

    // Step F — Calculate confidence
    double confidence = 0.0;
    if (isBooking || isCancel || isStatus) confidence += 0.4;
    if (category != null) confidence += 0.3;
    if (dayReference != null) confidence += 0.2;
    if (timeOfDay != null) confidence += 0.1;

    return ParsedCommand(
      serviceCategory: category,
      timeOfDay: timeOfDay,
      dayReference: dayReference,
      isBookingIntent: isBooking,
      isCancelIntent: isCancel,
      isStatusIntent: isStatus,
      confidence: confidence,
      originalTranscript: transcript,
      intentDescription: intentDescription,
    );
  }

  static bool _containsAny(String text, List<String> keywords) {
    for (var word in keywords) {
      if (text.contains(word)) return true;
    }
    return false;
  }

  static bool _containsTimeRange(String text, int start, int end) {
    // Simple regex to match '8am', '9 am', '10 o'clock'
    final regex = RegExp(r"(\d+)\s*(am|pm|o'clock)?");
    final matches = regex.allMatches(text);
    for (var match in matches) {
      int hour = int.tryParse(match.group(1) ?? '') ?? -1;
      String? suffix = match.group(2);
      
      if (suffix == 'pm' && hour < 12) hour += 12;
      if (suffix == 'am' && hour == 12) hour = 0;
      
      if (hour >= start && hour <= end) return true;
    }
    return false;
  }
}
