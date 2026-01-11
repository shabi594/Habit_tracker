import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'category.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  DateTime selectedDate = DateTime.now();
  late List<DateTime> weekDates;

  int _currentIndex = 0;
  String selectedCategory = "All";

  final List<String> categoryTabs = [
    "All",
    "Health",
    "Study",
    "Work",
    "Home",
    "Art",
    "Gym",
    "Outdoor",
  ];

  List<Map<String, dynamic>> habits = [];

  @override
  void initState() {
    super.initState();
    weekDates = getCurrentWeek();
  }

  List<DateTime> getCurrentWeek() {
    DateTime today = DateTime.now();
    int weekday = today.weekday;
    DateTime firstDay = today.subtract(Duration(days: weekday - 1));
    return List.generate(30, (i) => firstDay.add(Duration(days: i)));
  }

  bool isSameDay(DateTime d1, DateTime d2) {
    return d1.year == d2.year && d1.month == d2.month && d1.day == d2.day;
  }

  List<Map<String, dynamic>> getFilteredHabits() {
    if (selectedCategory == "All") return habits;
    return habits
        .where((h) => h["category"] == selectedCategory)
        .toList();
  }

  Widget calendarItem(DateTime date, bool selected) {
    return GestureDetector(
      onTap: () => setState(() => selectedDate = date),
      child: Container(
        width: 60,
        margin: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: selected ? Colors.pink : Colors.white,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(DateFormat('EEE').format(date),
                style: TextStyle(
                    color: selected ? Colors.white : Colors.black)),
            const SizedBox(height: 6),
            CircleAvatar(
              radius: 14,
              backgroundColor:
              selected ? Colors.white : Colors.grey.shade200,
              child: Text(
                date.day.toString(),
                style: TextStyle(
                    color: selected ? Colors.pink : Colors.black),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredHabits = getFilteredHabits();

    return Scaffold(
      backgroundColor: const Color(0xFFFFF1F4),
      body: SafeArea(
        child: Column(
          children: [
            // TOP BAR
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Icon(Icons.menu),
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.pink,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      isSameDay(selectedDate, DateTime.now())
                          ? "Today"
                          : DateFormat('dd MMM').format(selectedDate),
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                  const Icon(Icons.calendar_month),
                ],
              ),
            ),

            // CALENDAR
            SizedBox(
              height: 90,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: weekDates.length,
                itemBuilder: (c, i) =>
                    calendarItem(weekDates[i],
                        isSameDay(weekDates[i], selectedDate)),
              ),
            ),

            const SizedBox(height: 10),

            // CATEGORY FILTER TABS
            SizedBox(
              height: 45,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: categoryTabs.length,
                itemBuilder: (c, i) {
                  final cat = categoryTabs[i];
                  return GestureDetector(
                    onTap: () =>
                        setState(() => selectedCategory = cat),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: selectedCategory == cat
                            ? Colors.pink
                            : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        cat,
                        style: TextStyle(
                          color: selectedCategory == cat
                              ? Colors.white
                              : Colors.black,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 10),

            // HABITS / SCHEDULE LIST
            Expanded(
              child: filteredHabits.isEmpty
                  ? const Center(child: Text("No schedules created"))
                  : ListView.builder(
                itemCount: filteredHabits.length,
                itemBuilder: (c, i) {
                  final h = filteredHabits[i];
                  return Container(
                    margin: const EdgeInsets.all(12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: h["done"]
                          ? Colors.green
                          : Colors.pink.shade300,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(h["name"],
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold)),
                        Text(h["category"],
                            style: const TextStyle(
                                color: Colors.white70)),
                        const SizedBox(height: 4),
                        Text(
                          "${h["startDate"]} → ${h["endDate"]}",
                          style: const TextStyle(color: Colors.white),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // INFO BUTTON
                            IconButton(
                              icon: const Icon(Icons.info, color: Colors.white),
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (_) => AlertDialog(
                                    title: Text(h["name"]),
                                    content: Text(h["description"]),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        child: const Text("Close"),
                                      )
                                    ],
                                  ),
                                );
                              },
                            ),

                            Row(
                              children: [
                                // COMPLETE BUTTON
                                IconButton(
                                  icon: const Icon(Icons.check_circle, color: Colors.white),
                                  onPressed: () => setState(() => h["done"] = true),
                                ),

                                // DELETE BUTTON
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.white),
                                  onPressed: () {
                                    showDialog(
                                      context: context,
                                      builder: (_) => AlertDialog(
                                        title: const Text("Delete Schedule"),
                                        content: const Text(
                                            "Are you sure you want to delete this schedule?"),
                                        actions: [
                                          TextButton(
                                            onPressed: () => Navigator.pop(context),
                                            child: const Text("Cancel"),
                                          ),
                                          TextButton(
                                            onPressed: () {
                                              setState(() {
                                                habits.remove(h);
                                              });
                                              Navigator.pop(context);
                                            },
                                            child: const Text("Delete",
                                                style: TextStyle(color: Colors.red)),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),

      // FAB
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.pink,
        child: const Icon(Icons.add),
        onPressed: () async {
          final habit = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const Category()),
          );
          if (habit != null) {
            setState(() => habits.add(habit));
          }
        },
      ),
      floatingActionButtonLocation:
      FloatingActionButtonLocation.centerDocked,

      // BOTTOM NAV
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: const [
              Icon(Icons.home),
              SizedBox(width: 40),
              Icon(Icons.person),
            ],
          ),
        ),
      ),
    );
  }
}
