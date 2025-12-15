import 'package:flutter/material.dart';

/// Workout template definitions
class WorkoutTemplate {
  final String name;
  final String description;
  final List<String> exerciseNames;
  final IconData icon;

  const WorkoutTemplate({
    required this.name,
    required this.description,
    required this.exerciseNames,
    required this.icon,
  });
}

/// Predefined workout templates
class WorkoutTemplates {
  WorkoutTemplates._();

  static const push = WorkoutTemplate(
    name: 'Push',
    description: 'Chest, Shoulders, Triceps',
    icon: Icons.trending_up,
    exerciseNames: [
      'Barbell Bench Press',
      'Incline Dumbbell Press',
      'Dumbbell Shoulder Press',
      'Lateral Raises',
      'Triceps Pushdown',
      'Overhead Dumbbell Extension',
    ],
  );

  static const pull = WorkoutTemplate(
    name: 'Pull',
    description: 'Back, Biceps',
    icon: Icons.trending_down,
    exerciseNames: [
      'Deadlift',
      'Barbell Row',
      'Pull-ups',
      'Lat Pulldown',
      'Seated Cable Row',
      'Dumbbell Bicep Curl',
      'Hammer Curl',
    ],
  );

  static const legs = WorkoutTemplate(
    name: 'Legs',
    description: 'Quadriceps, Hamstrings, Glutes, Calves',
    icon: Icons.directions_walk,
    exerciseNames: [
      'Barbell Squat',
      'Leg Press',
      'Romanian Deadlift (RDL)',
      'Leg Extension',
      'Leg Curl',
      'Calf Raises',
    ],
  );

  static const fullBody = WorkoutTemplate(
    name: 'Full Body',
    description: 'Complete body workout',
    icon: Icons.accessibility_new,
    exerciseNames: [
      'Barbell Squat',
      'Barbell Bench Press',
      'Deadlift',
      'Overhead Press (OHP)',
      'Barbell Row',
      'Pull-ups',
    ],
  );

  static const all = [push, pull, legs, fullBody];
}

