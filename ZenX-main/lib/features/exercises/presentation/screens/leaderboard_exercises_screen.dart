import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/presentation/base_screen.dart';
import '../../../../core/design/design_tokens.dart';
import '../../../../core/design/hevy_colors.dart';
import '../../../../core/utils/help_dialog_helper.dart';
import '../../domain/entities/exercise.dart';
import '../providers/exercise_providers.dart';

/// Leaderboard Exercises screen - Shows list of barbell exercises
class LeaderboardExercisesScreen extends ConsumerWidget {
  const LeaderboardExercisesScreen({super.key});

  PreferredSizeWidget? buildAppBar(BuildContext context, WidgetRef ref) {
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => context.pop(),
      ),
      title: const Text('Leaderboard Exercises'),
      titleTextStyle: const TextStyle(
        fontSize: DesignTokens.titleLarge,
        fontWeight: FontWeight.w600,
        color: HevyColors.textPrimary,
      ),
      backgroundColor: HevyColors.background,
      elevation: 0,
      actions: [
        IconButton(
          icon: const Icon(Icons.help_outline),
          color: HevyColors.textPrimary,
          onPressed: () {
            HelpDialogHelper.showLeaderboardExercisesHelp(context);
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Fetch barbell exercises (equipment = 'Barbell')
    final exercisesAsync = ref.watch(exercisesProvider);

    return exercisesAsync.when(
      data: (allExercises) {
        // Filter for barbell exercises
        final barbellExercises = allExercises
            .where((e) => e.equipmentRequired?.toLowerCase() == 'barbell')
            .toList();

        if (barbellExercises.isEmpty) {
          return const Center(
            child: Text(
              'No barbell exercises found',
              style: TextStyle(color: HevyColors.textSecondary),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: DesignTokens.spacingS),
          itemCount: barbellExercises.length,
          itemBuilder: (context, index) {
            final exercise = barbellExercises[index];
            return _ExerciseListItem(
              exercise: exercise,
              onTap: () => context.push('/exercises/${exercise.id}'),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Text(
          'Error loading exercises: ${error.toString()}',
          style: const TextStyle(color: HevyColors.error),
        ),
      ),
    );
  }
}

class _ExerciseListItem extends StatelessWidget {
  final Exercise exercise;
  final VoidCallback onTap;

  const _ExerciseListItem({
    required this.exercise,
    required this.onTap,
  });

  IconData _getExerciseIcon() {
    final muscle = exercise.primaryMuscleGroup?.toLowerCase() ?? '';
    if (muscle.contains('chest')) return Icons.fitness_center;
    if (muscle.contains('back') || muscle.contains('lat')) return Icons.fitness_center;
    if (muscle.contains('shoulder')) return Icons.fitness_center;
    if (muscle.contains('bicep') || muscle.contains('tricep') || muscle.contains('arm')) return Icons.fitness_center;
    if (muscle.contains('leg') || muscle.contains('quad') || muscle.contains('hamstring')) return Icons.fitness_center;
    return Icons.fitness_center;
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: DesignTokens.paddingScreen,
          vertical: DesignTokens.spacingM,
        ),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(color: HevyColors.border, width: 0.5),
          ),
        ),
        child: Row(
          children: [
            // Exercise icon with category-based styling
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: HevyColors.surfaceElevated,
                shape: BoxShape.circle,
              ),
              child: Icon(
                _getExerciseIcon(),
                color: HevyColors.primary,
                size: 24,
              ),
            ),
            const SizedBox(width: DesignTokens.spacingM),
            // Exercise details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    exercise.name,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: HevyColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    exercise.primaryMuscleGroup ?? 'Unknown',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: HevyColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: HevyColors.textSecondary,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}
