import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/presentation/base_screen.dart';
import '../../../../core/design/design_tokens.dart';
import '../../../../core/design/hevy_colors.dart';

/// Explore routines screen
class ExploreRoutinesScreen extends BaseScreen {
  const ExploreRoutinesScreen({super.key});

  @override
  PreferredSizeWidget? buildAppBar(BuildContext context, WidgetRef ref) {
    return AppBar(
      backgroundColor: HevyColors.background,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        color: HevyColors.textPrimary,
        onPressed: () => context.pop(),
      ),
      title: const Text(
        'Explore Routines',
        style: TextStyle(
          fontSize: DesignTokens.titleLarge,
          fontWeight: FontWeight.w600,
          color: HevyColors.textPrimary,
        ),
      ),
    );
  }

  @override
  Widget buildBody(BuildContext context, WidgetRef ref) {
    // Mock popular routines
    final popularRoutines = [
      _RoutineItem(
        name: 'Push Day',
        exercises: ['Bench Press', 'Shoulder Press', 'Triceps'],
        difficulty: 'Intermediate',
        duration: '45 min',
      ),
      _RoutineItem(
        name: 'Pull Day',
        exercises: ['Deadlift', 'Rows', 'Biceps'],
        difficulty: 'Intermediate',
        duration: '50 min',
      ),
      _RoutineItem(
        name: 'Leg Day',
        exercises: ['Squat', 'Leg Press', 'Leg Curl'],
        difficulty: 'Advanced',
        duration: '60 min',
      ),
      _RoutineItem(
        name: 'Full Body',
        exercises: ['Squat', 'Bench Press', 'Rows'],
        difficulty: 'Beginner',
        duration: '40 min',
      ),
      _RoutineItem(
        name: 'Upper Body',
        exercises: ['Bench Press', 'Rows', 'Shoulder Press'],
        difficulty: 'Intermediate',
        duration: '50 min',
      ),
      _RoutineItem(
        name: 'Lower Body',
        exercises: ['Squat', 'Deadlift', 'Leg Press'],
        difficulty: 'Advanced',
        duration: '55 min',
      ),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(DesignTokens.paddingScreen),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search bar
          TextField(
            decoration: InputDecoration(
              hintText: 'Search routines...',
              hintStyle: const TextStyle(color: HevyColors.textSecondary),
              prefixIcon: const Icon(
                Icons.search,
                color: HevyColors.textSecondary,
              ),
              filled: true,
              fillColor: HevyColors.surfaceElevated,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(DesignTokens.radiusM),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: DesignTokens.spacingM,
                vertical: DesignTokens.spacingS,
              ),
            ),
            style: const TextStyle(color: HevyColors.textPrimary),
          ),
          const SizedBox(height: DesignTokens.spacingXL),
          
          // Popular routines
          const Text(
            'Popular Routines',
            style: TextStyle(
              fontSize: DesignTokens.titleLarge,
              fontWeight: FontWeight.w600,
              color: HevyColors.textPrimary,
            ),
          ),
          const SizedBox(height: DesignTokens.spacingM),
          
          // Routine list
          ...popularRoutines.map((routine) => Padding(
                padding: const EdgeInsets.only(bottom: DesignTokens.spacingM),
                child: _RoutineCard(
                  routine: routine,
                  onTap: () {
                    // Start routine with exercises
                    context.push('/workouts/active', extra: {
                      'exercises': routine.exercises,
                    });
                  },
                ),
              )),
        ],
      ),
    );
  }
}

class _RoutineItem {
  final String name;
  final List<String> exercises;
  final String difficulty;
  final String duration;

  _RoutineItem({
    required this.name,
    required this.exercises,
    required this.difficulty,
    required this.duration,
  });
}

class _RoutineCard extends StatelessWidget {
  final _RoutineItem routine;
  final VoidCallback onTap;

  const _RoutineCard({
    required this.routine,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: HevyColors.surface,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(DesignTokens.radiusL),
        child: Padding(
          padding: const EdgeInsets.all(DesignTokens.paddingScreen),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      routine.name,
                      style: const TextStyle(
                        fontSize: DesignTokens.titleMedium,
                        fontWeight: FontWeight.w600,
                        color: HevyColors.textPrimary,
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: DesignTokens.spacingS,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: HevyColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(DesignTokens.radiusS),
                        ),
                        child: Text(
                          routine.difficulty,
                          style: const TextStyle(
                            fontSize: DesignTokens.bodySmall,
                            color: HevyColors.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(width: DesignTokens.spacingS),
                      Row(
                        children: [
                          const Icon(
                            Icons.access_time,
                            size: 16,
                            color: HevyColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            routine.duration,
                            style: const TextStyle(
                              fontSize: DesignTokens.bodySmall,
                              color: HevyColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: DesignTokens.spacingS),
              Text(
                routine.exercises.join(' • '),
                style: const TextStyle(
                  fontSize: DesignTokens.bodyMedium,
                  color: HevyColors.textSecondary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}





