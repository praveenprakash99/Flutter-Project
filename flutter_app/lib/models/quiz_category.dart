import 'package:flutter/material.dart';

/// Represents a quiz subject area supported by the application.
class QuizCategory {
  const QuizCategory({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.accentColor,
    required this.openTdbCategoryId,
    required this.apiLabel,
  });

  final String id;
  final String name;
  final String description;
  final IconData icon;
  final Color accentColor;

  /// Category ID in Open Trivia Database (opentdb.com).
  /// Technical software categories map to Science: Computers (18) when
  /// fetching live questions alongside local user-created questions.
  final int openTdbCategoryId;
  final String apiLabel;

  /// Predefined catalog of categories displayed across Home, Category, and Add screens.
  static const List<QuizCategory> catalog = [
    QuizCategory(
      id: 'flutter',
      name: 'Flutter',
      description: 'Widgets, state management, Dart & mobile UI',
      icon: Icons.flutter_dash_rounded,
      accentColor: Color(0xFF38BDF8),
      openTdbCategoryId: 18,
      apiLabel: 'OpenTDB Computers + Local',
    ),
    QuizCategory(
      id: 'java',
      name: 'Java',
      description: 'OOP, JVM internals, collections & concurrency',
      icon: Icons.coffee_rounded,
      accentColor: Color(0xFFF59E0B),
      openTdbCategoryId: 18,
      apiLabel: 'OpenTDB Computers + Local',
    ),
    QuizCategory(
      id: 'python',
      name: 'Python',
      description: 'Syntax, data structures, decorators & stdlib',
      icon: Icons.terminal_rounded,
      accentColor: Color(0xFF10B981),
      openTdbCategoryId: 18,
      apiLabel: 'OpenTDB Computers + Local',
    ),
    QuizCategory(
      id: 'c_programming',
      name: 'C Programming',
      description: 'Pointers, memory allocation & systems basics',
      icon: Icons.memory_rounded,
      accentColor: Color(0xFFEC4899),
      openTdbCategoryId: 18,
      apiLabel: 'OpenTDB Computers + Local',
    ),
    QuizCategory(
      id: 'computer_networks',
      name: 'Computer Networks',
      description: 'OSI layers, TCP/IP, routing & DNS protocols',
      icon: Icons.hub_rounded,
      accentColor: Color(0xFF8B5CF6),
      openTdbCategoryId: 18,
      apiLabel: 'OpenTDB Computers + Local',
    ),
    QuizCategory(
      id: 'dbms',
      name: 'DBMS',
      description: 'SQL, normalization, ACID & indexing',
      icon: Icons.storage_rounded,
      accentColor: Color(0xFF06B6D4),
      openTdbCategoryId: 18,
      apiLabel: 'OpenTDB Computers + Local',
    ),
    QuizCategory(
      id: 'general_knowledge',
      name: 'General Knowledge',
      description: 'Science, history, world facts & tech trivia',
      icon: Icons.public_rounded,
      accentColor: Color(0xFFA855F7),
      openTdbCategoryId: 9,
      apiLabel: 'OpenTDB General Knowledge',
    ),
  ];

  static QuizCategory findById(String id) {
    return catalog.firstWhere(
      (category) => category.id == id,
      orElse: () => catalog.last,
    );
  }
}
