import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/habit.dart';
import 'create_habit_screen.dart';
import 'stats_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime selectedDate = DateTime.now();
  String selectedCategory = "All";
  int _bottomIndex = 0;
  bool _loading = true;

  static const _storageKey = 'habits_v1';

  final List<String> categoryTabs = [
    "All", "Health", "Study", "Work", "Home",
    "Art", "Gym", "Outdoor", "Mindfulness", "Finance",
  ];

  List<Habit> habits = [];

  // ── Persistence ─────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    _loadHabits();
  }

  Future<void> _loadHabits() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    setState(() {
      habits = raw != null ? Habit.decodeList(raw) : [];
      _loading = false;
    });
  }

  Future<void> _saveHabits() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, Habit.encodeList(habits));
  }

  // ── Helpers ──────────────────────────────────────────────────────────────────

  List<DateTime> get weekDates {
    final today = DateTime.now();
    final monday = today.subtract(Duration(days: today.weekday - 1));
    return List.generate(30, (i) => monday.add(Duration(days: i)));
  }

  bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  List<Habit> get filteredHabits => habits.where((h) {
    final catOk = selectedCategory == "All" || h.category == selectedCategory;
    return catOk && h.isActiveOn(selectedDate);
  }).toList();

  int get todayDoneCount =>
      habits.where((h) => h.isActiveOn(DateTime.now()) && h.isDoneOn(DateTime.now())).length;

  int get todayTotalCount =>
      habits.where((h) => h.isActiveOn(DateTime.now())).length;

  double get todayProgress =>
      todayTotalCount == 0 ? 0 : todayDoneCount / todayTotalCount;

  Color categoryColor(String cat) =>
      Color(Habit.categoryColor[cat] ?? 0xFFFF4D8D);

  // ── Build ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    if (_bottomIndex == 1) {
      return StatsScreen(
        habits: habits,
        onBack: () => setState(() => _bottomIndex = 0),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF7F3FF),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFFF4D8D)))
          : SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildCalendar(),
            _buildProgressBanner(),
            _buildCategoryTabs(),
            Expanded(child: _buildHabitList()),
          ],
        ),
      ),
      floatingActionButton: _buildFAB(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  // ── Header ───────────────────────────────────────────────────────────────────

  Widget _buildHeader() {
    final isToday = isSameDay(selectedDate, DateTime.now());
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_greeting(),
                  style: const TextStyle(fontSize: 13, color: Colors.black45)),
              Text(
                isToday
                    ? "Today's Habits"
                    : DateFormat('EEEE, d MMM').format(selectedDate),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1A1A2E),
                ),
              ),
            ],
          ),
          GestureDetector(
            onTap: _pickDate,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 10,
                      offset: const Offset(0, 4))
                ],
              ),
              child: const Icon(Icons.calendar_month_rounded,
                  color: Color(0xFFFF4D8D), size: 22),
            ),
          ),
        ],
      ),
    );
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return "Good morning ☀️";
    if (h < 17) return "Good afternoon 🌤️";
    return "Good evening 🌙";
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2100),
    );
    if (d != null) setState(() => selectedDate = d);
  }

  // ── Calendar ─────────────────────────────────────────────────────────────────

  Widget _buildCalendar() {
    return SizedBox(
      height: 88,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        itemCount: weekDates.length,
        itemBuilder: (_, i) {
          final date = weekDates[i];
          final selected = isSameDay(date, selectedDate);
          final isToday = isSameDay(date, DateTime.now());
          final hasHabits = habits.any((h) => h.isActiveOn(date));

          return GestureDetector(
            onTap: () => setState(() => selectedDate = date),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 58,
              margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
              decoration: BoxDecoration(
                gradient: selected
                    ? const LinearGradient(
                  colors: [Color(0xFFFF4D8D), Color(0xFFFF8CB3)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
                    : null,
                color: selected ? null : Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: selected
                        ? const Color(0xFFFF4D8D).withOpacity(0.35)
                        : Colors.black.withOpacity(0.05),
                    blurRadius: selected ? 12 : 6,
                    offset: const Offset(0, 3),
                  )
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    DateFormat('EEE').format(date).toUpperCase(),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: selected ? Colors.white70 : Colors.black38,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    date.day.toString(),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: selected
                          ? Colors.white
                          : isToday
                          ? const Color(0xFFFF4D8D)
                          : const Color(0xFF1A1A2E),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: hasHabits
                          ? (selected ? Colors.white54 : const Color(0xFFFF4D8D))
                          : Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ── Progress Banner ───────────────────────────────────────────────────────────

  Widget _buildProgressBanner() {
    if (todayTotalCount == 0) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [Color(0xFF1A1A2E), Color(0xFF2D2D4E)]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "$todayDoneCount of $todayTotalCount completed today",
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 14),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: todayProgress,
                    backgroundColor: Colors.white24,
                    valueColor:
                    const AlwaysStoppedAnimation(Color(0xFFFF4D8D)),
                    minHeight: 7,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Text(
            "${(todayProgress * 100).toInt()}%",
            style: const TextStyle(
                color: Color(0xFFFF4D8D),
                fontWeight: FontWeight.w900,
                fontSize: 22),
          ),
        ],
      ),
    );
  }

  // ── Category Tabs ─────────────────────────────────────────────────────────────

  Widget _buildCategoryTabs() {
    return SizedBox(
      height: 44,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        itemCount: categoryTabs.length,
        itemBuilder: (_, i) {
          final cat = categoryTabs[i];
          final selected = selectedCategory == cat;
          return GestureDetector(
            onTap: () => setState(() => selectedCategory = cat),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.only(right: 8),
              padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: selected ? const Color(0xFFFF4D8D) : Colors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: selected
                        ? const Color(0xFFFF4D8D).withOpacity(0.3)
                        : Colors.black.withOpacity(0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  )
                ],
              ),
              child: Text(
                cat == "All"
                    ? "✨ All"
                    : "${Habit.categoryEmoji[cat] ?? ''} $cat",
                style: TextStyle(
                  color: selected ? Colors.white : const Color(0xFF555577),
                  fontWeight:
                  selected ? FontWeight.w700 : FontWeight.w500,
                  fontSize: 13,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ── Habit List ────────────────────────────────────────────────────────────────

  Widget _buildHabitList() {
    final list = filteredHabits;
    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("🌱", style: TextStyle(fontSize: 56)),
            const SizedBox(height: 12),
            const Text(
              "No habits here yet",
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1A2E)),
            ),
            const SizedBox(height: 6),
            const Text("Tap + to plant a new habit",
                style: TextStyle(color: Colors.black38, fontSize: 14)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
      itemCount: list.length,
      itemBuilder: (_, i) => _buildHabitCard(list[i]),
    );
  }

  // ── Habit Card ────────────────────────────────────────────────────────────────

  Widget _buildHabitCard(Habit h) {
    final isDone = h.isDoneOn(selectedDate);
    final catColor = categoryColor(h.category);
    final streak = h.streak();

    return GestureDetector(
      onTap: () => _showHabitDetail(h),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: isDone ? const Color(0xFF1A1A2E) : Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: isDone
                  ? Colors.black.withOpacity(0.18)
                  : Colors.black.withOpacity(0.06),
              blurRadius: 16,
              offset: const Offset(0, 5),
            )
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
          child: Row(
            children: [
              // Category emoji box
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: catColor.withOpacity(isDone ? 0.25 : 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(
                    Habit.categoryEmoji[h.category] ?? "📌",
                    style: const TextStyle(fontSize: 24),
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Name + meta
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      h.name,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: isDone ? Colors.white : const Color(0xFF1A1A2E),
                        decoration:
                        isDone ? TextDecoration.lineThrough : null,
                        decorationColor: Colors.white54,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.access_time_rounded,
                            size: 11,
                            color:
                            isDone ? Colors.white54 : Colors.black38),
                        const SizedBox(width: 3),
                        Text(
                          h.time,
                          style: TextStyle(
                            fontSize: 11,
                            color:
                            isDone ? Colors.white54 : Colors.black45,
                          ),
                        ),
                        if (streak > 0) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.orange.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              "🔥 $streak",
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Colors.orange,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),

              // ── Action buttons ──────────────────────────────────────────────
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // DELETE button
                  GestureDetector(
                    onTap: () => _confirmDelete(h),
                    child: Container(
                      width: 34,
                      height: 34,
                      margin: const EdgeInsets.only(right: 6),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(isDone ? 0.25 : 0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.delete_outline_rounded,
                        size: 18,
                        color: isDone
                            ? Colors.red.shade200
                            : Colors.red.shade400,
                      ),
                    ),
                  ),

                  // DONE toggle button
                  GestureDetector(
                    onTap: () {
                      setState(() => h.toggleDone(selectedDate));
                      _saveHabits();
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: isDone
                            ? const Color(0xFFFF4D8D)
                            : Colors.transparent,
                        border: Border.all(
                          color: isDone
                              ? const Color(0xFFFF4D8D)
                              : Colors.black26,
                          width: 2,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: isDone
                          ? const Icon(Icons.check_rounded,
                          color: Colors.white, size: 18)
                          : null,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Delete confirm ────────────────────────────────────────────────────────────

  Future<void> _confirmDelete(Habit h) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Delete habit?"),
        content: Text("\"${h.name}\" will be removed permanently."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Delete",
                style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      setState(() => habits.remove(h));
      _saveHabits();
    }
  }

  // ── Detail Sheet ──────────────────────────────────────────────────────────────

  void _showHabitDetail(Habit h) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _HabitDetailSheet(
        habit: h,
        onEdit: () async {
          Navigator.pop(context);
          final updated = await Navigator.push<Habit>(
            context,
            MaterialPageRoute(
                builder: (_) => CreateHabitScreen(existingHabit: h)),
          );
          if (updated != null) {
            setState(() {
              final idx = habits.indexWhere((x) => x.id == updated.id);
              if (idx != -1) habits[idx] = updated;
            });
            _saveHabits();
          }
        },
        onDelete: () {
          Navigator.pop(context);
          _confirmDelete(h);
        },
      ),
    );
  }

  // ── FAB ───────────────────────────────────────────────────────────────────────

  Widget _buildFAB() {
    return FloatingActionButton.extended(
      backgroundColor: const Color(0xFFFF4D8D),
      elevation: 6,
      onPressed: () async {
        final newHabit = await Navigator.push<Habit>(
          context,
          MaterialPageRoute(builder: (_) => const CreateHabitScreen()),
        );
        if (newHabit != null) {
          setState(() => habits.add(newHabit));
          _saveHabits();
        }
      },
      icon: const Icon(Icons.add_rounded, color: Colors.white),
      label: const Text(
        "New Habit",
        style: TextStyle(
            color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14),
      ),
    );
  }

  // ── Bottom Bar ────────────────────────────────────────────────────────────────

  Widget _buildBottomBar() {
    return BottomAppBar(
      shape: const CircularNotchedRectangle(),
      notchMargin: 8,
      elevation: 12,
      shadowColor: Colors.black26,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _bottomItem(Icons.home_rounded, "Home", 0),
          const SizedBox(width: 60),
          _bottomItem(Icons.bar_chart_rounded, "Stats", 1),
        ],
      ),
    );
  }

  Widget _bottomItem(IconData icon, String label, int index) {
    final selected = _bottomIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _bottomIndex = index),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon,
              color: selected ? const Color(0xFFFF4D8D) : Colors.black38,
              size: 24),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: selected ? const Color(0xFFFF4D8D) : Colors.black38,
              fontWeight:
              selected ? FontWeight.w700 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Detail Sheet ──────────────────────────────────────────────────────────────

class _HabitDetailSheet extends StatelessWidget {
  final Habit habit;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _HabitDetailSheet({
    required this.habit,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final catColor =
    Color(Habit.categoryColor[habit.category] ?? 0xFFFF4D8D);
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // drag handle
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
                color: Colors.black12,
                borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(height: 20),

          // header row
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: catColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(
                    Habit.categoryEmoji[habit.category] ?? "📌",
                    style: const TextStyle(fontSize: 28),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(habit.name,
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w800)),
                    Text("${habit.category} · ${habit.time}",
                        style: const TextStyle(
                            color: Colors.black45, fontSize: 13)),
                  ],
                ),
              ),
              // Edit
              IconButton(
                icon: const Icon(Icons.edit_rounded,
                    color: Color(0xFFFF4D8D)),
                onPressed: onEdit,
              ),
              // Delete
              IconButton(
                icon: Icon(Icons.delete_outline_rounded,
                    color: Colors.red.shade400),
                onPressed: onDelete,
              ),
            ],
          ),
          const SizedBox(height: 16),

          // stats row
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F3FF),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _statBox("🔥", "${habit.streak()}", "Streak"),
                _statBox(
                    "📅", "${habit.completedDates.length}", "Done"),
                _statBox(
                    "🗓️",
                    "${habit.endDate.difference(habit.startDate).inDays + 1}",
                    "Duration"),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // description
          if (habit.description.isNotEmpty)
            Align(
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Notes",
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: Colors.black54)),
                  const SizedBox(height: 6),
                  Text(habit.description,
                      style:
                      const TextStyle(fontSize: 14, height: 1.5)),
                ],
              ),
            ),
          const SizedBox(height: 10),

          // date range
          Row(
            children: [
              const Icon(Icons.date_range_rounded,
                  size: 15, color: Colors.black38),
              const SizedBox(width: 6),
              Text(
                "${DateFormat('d MMM y').format(habit.startDate)} → ${DateFormat('d MMM y').format(habit.endDate)}",
                style: const TextStyle(
                    fontSize: 13, color: Colors.black45),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statBox(String emoji, String value, String label) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 20)),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(
                fontSize: 18, fontWeight: FontWeight.w800)),
        Text(label,
            style:
            const TextStyle(fontSize: 11, color: Colors.black45)),
      ],
    );
  }
}