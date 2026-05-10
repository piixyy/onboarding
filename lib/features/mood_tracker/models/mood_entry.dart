class MoodEntry {
  final String mood;       // e.g., "Happy", "Sad"
  final String thoughts;   // The text area content
  final DateTime date;
  final String? aiAdvice;  // The AI's recommendation

  MoodEntry({required this.mood, required this.thoughts, required this.date, this.aiAdvice});
}