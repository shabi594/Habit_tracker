import 'package:flutter/material.dart';
import 'package:habit_tracker/Category.dart';
import 'Home.dart';
import 'Category.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
      ),
      home: Home(),
    );
  }
}

