import 'dart:convert';

class Habit {
  final String id;
  String name;
  String category;
  DateTime startDate;
  DateTime endDate;
  String description;
  String time;
  Set<String> completedDates;

  Habit({
    required this.id,
    required this.name,
    required this.category,
    required this.startDate,
    required this.endDate,
    required this.description,
    required this.time,
    Set<String>? completedDates,
  }) : completedDates = completedDates ?? {};

  bool isDoneOn(DateTime date) => completedDates.contains(_key(date));

  void toggleDone(DateTime date) {
    final key = _key(date);
    if (completedDates.contains(key)) {
      completedDates.remove(key);
    } else {
      completedDates.add(key);
    }
  }

  bool isActiveOn(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    final s = DateTime(startDate.year, startDate.month, startDate.day);
    final e = DateTime(endDate.year, endDate.month, endDate.day);
    return !d.isBefore(s) && !d.isAfter(e);
  }

  int streak() {
    int count = 0;
    DateTime day = DateTime.now();
    while (completedDates.contains(_key(day))) {
      count++;
      day = day.subtract(const Duration(days: 1));
    }
    return count;
  }

  String _key(DateTime d) =>
      "${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";

  // ── Serialization ──────────────────────────────────────────────────────────

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'category': category,
    'startDate': startDate.toIso8601String(),
    'endDate': endDate.toIso8601String(),
    'description': description,
    'time': time,
    'completedDates': completedDates.toList(),
  };

  factory Habit.fromJson(Map<String, dynamic> json) => Habit(
    id: json['id'] as String,
    name: json['name'] as String,
    category: json['category'] as String,
    startDate: DateTime.parse(json['startDate'] as String),
    endDate: DateTime.parse(json['endDate'] as String),
    description: json['description'] as String,
    time: json['time'] as String,
    completedDates:
    Set<String>.from((json['completedDates'] as List<dynamic>).cast<String>()),
  );

  static String encodeList(List<Habit> habits) =>
      jsonEncode(habits.map((h) => h.toJson()).toList());

  static List<Habit> decodeList(String raw) {
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => Habit.fromJson(e as Map<String, dynamic>)).toList();
  }

  // ── Static metadata ────────────────────────────────────────────────────────

  static final Map<String, String> categoryEmoji = {
    "Health": "🏥",
    "Study": "📚",
    "Work": "💼",
    "Home": "🏠",
    "Art": "🎨",
    "Gym": "💪",
    "Outdoor": "🌿",
    "Mindfulness": "🧘",
    "Finance": "💰",
  };

  static final Map<String, int> categoryColor = {
    "Health": 0xFFFF6B8A,
    "Study": 0xFF6B8AFF,
    "Work": 0xFFFF9F6B,
    "Home": 0xFF6BFFC8,
    "Art": 0xFFD16BFF,
    "Gym": 0xFFFF6B6B,
    "Outdoor": 0xFF6BFF8A,
    "Mindfulness": 0xFFFFD16B,
    "Finance": 0xFF6BD1FF,
  };
}