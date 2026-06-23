import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/habit.dart';

class StatsScreen extends StatelessWidget {
  final List<Habit> habits;
  final VoidCallback onBack;

  const StatsScreen({super.key, required this.habits, required this.onBack});

  int get totalHabits => habits.length;

  int get totalCompletions =>
      habits.fold(0, (sum, h) => sum + h.completedDates.length);

  int get bestStreak =>
      habits.isEmpty ? 0 : habits.map((h) => h.streak()).reduce((a, b) => a > b ? a : b);

  double get todayRate {
    final active = habits.where((h) => h.isActiveOn(DateTime.now())).toList();
    if (active.isEmpty) return 0;
    final done = active.where((h) => h.isDoneOn(DateTime.now())).length;
    return done / active.length;
  }

  Map<String, int> get categoryBreakdown {
    final map = <String, int>{};
    for (final h in habits) {
      map[h.category] = (map[h.category] ?? 0) + h.completedDates.length;
    }
    return map;
  }

  /// Last 7 days completion counts
  List<_DayStats> get last7Days {
    return List.generate(7, (i) {
      final day = DateTime.now().subtract(Duration(days: 6 - i));
      final active = habits.where((h) => h.isActiveOn(day)).length;
      final done = habits.where((h) => h.isActiveOn(day) && h.isDoneOn(day)).length;
      return _DayStats(day, done, active);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F3FF),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: habits.isEmpty
                  ? _buildEmpty()
                  : ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                children: [
                  _buildSummaryCards(),
                  const SizedBox(height: 24),
                  _buildWeekChart(),
                  const SizedBox(height: 24),
                  _buildCategoryBreakdown(),
                  const SizedBox(height: 24),
                  _buildHabitStreaks(),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _navItem(Icons.home_rounded, "Home", false, onBack),
            const SizedBox(width: 60),
            _navItem(Icons.bar_chart_rounded, "Stats", true, () {}),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFFFF4D8D),
        onPressed: onBack,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text("New Habit",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Widget _navItem(IconData icon, String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon,
              color: selected ? const Color(0xFFFF4D8D) : Colors.black38, size: 24),
          Text(label,
              style: TextStyle(
                fontSize: 11,
                color: selected ? const Color(0xFFFF4D8D) : Colors.black38,
                fontWeight: selected ? FontWeight.w700 : FontWeight.normal,
              )),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: onBack,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8)
                ],
              ),
              child: const Icon(Icons.arrow_back_ios_new_rounded,
                  size: 16, color: Color(0xFF1A1A2E)),
            ),
          ),
          const SizedBox(width: 14),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Your Progress",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1A1A2E),
                  )),
              Text("Keep up the great work 💪",
                  style: TextStyle(fontSize: 13, color: Colors.black45)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCards() {
    return Row(
      children: [
        Expanded(
            child: _statCard("🏆", "Best Streak", "$bestStreak days",
                const Color(0xFFFF9F6B))),
        const SizedBox(width: 12),
        Expanded(
            child: _statCard("✅", "Total Done", "$totalCompletions",
                const Color(0xFF6B8AFF))),
        const SizedBox(width: 12),
        Expanded(
            child: _statCard("📋", "Habits", "$totalHabits",
                const Color(0xFFFF4D8D))),
      ],
    );
  }

  Widget _statCard(String emoji, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 6),
          Text(value,
              style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w900, color: color)),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(fontSize: 10, color: Colors.black38),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildWeekChart() {
    final days = last7Days;
    final maxVal = days.map((d) => d.total).fold(0, (a, b) => a > b ? a : b);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Last 7 Days",
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1A1A2E))),
          const SizedBox(height: 4),
          const Text("Completed vs Active habits",
              style: TextStyle(fontSize: 12, color: Colors.black38)),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: days.map((d) {
              final rate = d.total == 0 ? 0.0 : d.done / d.total;
              final barH = maxVal == 0 ? 0.0 : (d.total / maxVal) * 90.0;
              final doneH = barH * rate;
              final isToday = _isSameDay(d.date, DateTime.now());

              return Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    "${d.done}/${d.total}",
                    style: const TextStyle(fontSize: 9, color: Colors.black38),
                  ),
                  const SizedBox(height: 4),
                  Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      // Total bar (background)
                      Container(
                        width: 28,
                        height: barH == 0 ? 8 : barH,
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      // Done bar (foreground)
                      if (doneH > 0)
                        Container(
                          width: 28,
                          height: doneH,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFF4D8D), Color(0xFFFF8CB3)],
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    DateFormat('EEE').format(d.date).substring(0, 1),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight:
                      isToday ? FontWeight.w800 : FontWeight.w500,
                      color: isToday
                          ? const Color(0xFFFF4D8D)
                          : Colors.black45,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _legendDot(const Color(0xFFFF4D8D), "Completed"),
              const SizedBox(width: 16),
              _legendDot(Colors.black12, "Active"),
            ],
          )
        ],
      ),
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      children: [
        Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.black45)),
      ],
    );
  }

  Widget _buildCategoryBreakdown() {
    final breakdown = categoryBreakdown;
    if (breakdown.isEmpty) return const SizedBox.shrink();

    final sorted = breakdown.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final maxVal = sorted.first.value;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("By Category",
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1A1A2E))),
          const SizedBox(height: 4),
          const Text("Total completions per category",
              style: TextStyle(fontSize: 12, color: Colors.black38)),
          const SizedBox(height: 16),
          ...sorted.map((e) {
            final color = Color(Habit.categoryColor[e.key] ?? 0xFFFF4D8D);
            final frac = maxVal == 0 ? 0.0 : e.value / maxVal;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                children: [
                  Row(
                    children: [
                      Text(Habit.categoryEmoji[e.key] ?? "📌",
                          style: const TextStyle(fontSize: 16)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(e.key,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 13)),
                      ),
                      Text("${e.value}",
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: color,
                              fontSize: 14)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: frac,
                      backgroundColor: Colors.black.withOpacity(0.06),
                      valueColor: AlwaysStoppedAnimation(color),
                      minHeight: 7,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildHabitStreaks() {
    final sorted = [...habits]..sort((a, b) => b.streak().compareTo(a.streak()));

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Current Streaks",
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1A1A2E))),
          const SizedBox(height: 4),
          const Text("Consecutive days completed",
              style: TextStyle(fontSize: 12, color: Colors.black38)),
          const SizedBox(height: 16),
          ...sorted.map((h) {
            final streak = h.streak();
            final color = Color(Habit.categoryColor[h.category] ?? 0xFFFF4D8D);
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        Habit.categoryEmoji[h.category] ?? "📌",
                        style: const TextStyle(fontSize: 18),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(h.name,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 14)),
                        Text(h.category,
                            style: const TextStyle(
                                fontSize: 12, color: Colors.black38)),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: streak > 0
                          ? Colors.orange.withOpacity(0.12)
                          : Colors.black.withOpacity(0.04),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      streak > 0 ? "🔥 $streak days" : "No streak",
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        color: streak > 0 ? Colors.orange : Colors.black38,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text("📊", style: TextStyle(fontSize: 56)),
          SizedBox(height: 12),
          Text("No data yet",
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1A2E))),
          SizedBox(height: 6),
          Text("Create habits to see your stats",
              style: TextStyle(fontSize: 14, color: Colors.black38)),
        ],
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class _DayStats {
  final DateTime date;
  final int done;
  final int total;
  const _DayStats(this.date, this.done, this.total);
}