import 'package:flutter/material.dart';

class Category extends StatefulWidget {
  const Category({super.key});

  @override
  State<Category> createState() => _CategoryState();
}

class _CategoryState extends State<Category> {
  final name = TextEditingController();
  final desc = TextEditingController();
  final start = TextEditingController();
  final end = TextEditingController();

  String selectedCategory = "Health";

  final List<String> categories = [
    "Health",
    "Study",
    "Work",
    "Home",
    "Art",
    "Gym",
    "Outdoor",
  ];

  Future<void> pickDate(TextEditingController c) async {
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2100),
    );
    if (d != null) {
      c.text = "${d.day}/${d.month}/${d.year}";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.pink,
        title:
        const Text("Create Schedule", style: TextStyle(color: Colors.white)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: name,
              decoration: const InputDecoration(
                  labelText: "Habit Name",
                  border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),

            DropdownButtonFormField(
              value: selectedCategory,
              items: categories
                  .map((c) =>
                  DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => selectedCategory = v!),
              decoration: const InputDecoration(
                  labelText: "Category",
                  border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: start,
              readOnly: true,
              onTap: () => pickDate(start),
              decoration: const InputDecoration(
                  labelText: "Start Date",
                  suffixIcon: Icon(Icons.calendar_today),
                  border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: end,
              readOnly: true,
              onTap: () => pickDate(end),
              decoration: const InputDecoration(
                  labelText: "End Date",
                  suffixIcon: Icon(Icons.calendar_today),
                  border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: desc,
              maxLines: 3,
              decoration: const InputDecoration(
                  labelText: "Description",
                  border: OutlineInputBorder()),
            ),
            const SizedBox(height: 24),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pink,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 40, vertical: 14)),
              onPressed: () {
                if (name.text.isEmpty ||
                    start.text.isEmpty ||
                    end.text.isEmpty) return;

                Navigator.pop(context, {
                  "name": name.text,
                  "category": selectedCategory,
                  "startDate": start.text,
                  "endDate": end.text,
                  "description": desc.text,
                  "done": false,
                });
              },
              child: const Text("Create",
                  style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
