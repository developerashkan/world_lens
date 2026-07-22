enum DrivingIntent {
  readLatest,
  filterByCategory,
  whatHappenedToday,
  unknown
}

class VoiceCommand {
  final DrivingIntent intent;
  final String? category;
  final String? query;

  VoiceCommand({required this.intent, this.category, this.query});
}

class VoiceCommandParser {
  VoiceCommand parse(String input) {
    final text = input.toLowerCase();

    if (text.contains('read latest') || text.contains('all news')) {
      return VoiceCommand(intent: DrivingIntent.readLatest);
    }

    if (text.contains('what happened today') || text.contains('today summary')) {
      return VoiceCommand(intent: DrivingIntent.whatHappenedToday);
    }

    // Category detection
    final categories = {
      'world': ['bbc', 'bbc news', 'british broadcasting'],
      'fox': ['fox', 'fox news'],
      'politics': ['politics', 'government', 'election'],
      'conflict': ['war', 'conflict', 'military', 'fighting'],
      'disaster': ['disaster', 'earthquake', 'flood', 'storm'],
      'economy': ['economy', 'finance', 'money', 'stock', 'market'],
      'technology': ['technology', 'tech', 'ai', 'software'],
      'energy': ['energy', 'oil', 'gas', 'power'],
      'usa': ['usa', 'america', 'united states'],
    };

    for (var entry in categories.entries) {
      for (var keyword in entry.value) {
        if (text.contains(keyword)) {
          return VoiceCommand(
            intent: DrivingIntent.filterByCategory,
            category: entry.key,
          );
        }
      }
    }

    return VoiceCommand(intent: DrivingIntent.unknown);
  }
}
