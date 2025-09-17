import 'package:flutter/material.dart';

class AssessmentTest {
  final String id;
  final IconData icon;
  final String title;
  final String category;
  final String backgroundImageUrl;
  final int duration; // Duration in minutes
  final Duration cooldown;
  DateTime? lastTaken;

  AssessmentTest({
    required this.id,
    required this.icon,
    required this.title,
    required this.category,
    required this.backgroundImageUrl,
    required this.duration,
    this.cooldown = const Duration(days: 7),
    this.lastTaken,
  });
}
