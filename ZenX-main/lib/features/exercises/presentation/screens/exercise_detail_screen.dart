import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/presentation/base_screen.dart';
import '../../../../core/design/design_tokens.dart';
import '../../../../core/design/hevy_colors.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/share_service.dart';
import '../../domain/entities/exercise.dart';
import '../providers/exercise_providers.dart';

/// Exercise detail screen (Hevy style)
class ExerciseDetailScreen extends BaseScreen {
  final String exerciseId;

  const ExerciseDetailScreen({
    super.key,
    required this.exerciseId,
  });

  @override
  PreferredSizeWidget? buildAppBar(BuildContext context, WidgetRef ref) {
    return _ExerciseDetailAppBar(ref: ref, exerciseId: exerciseId);
  }

  @override
  Widget buildBody(BuildContext context, WidgetRef ref) {
    return _ExerciseDetailContent(ref: ref, exerciseId: exerciseId);
  }
}

class _ExerciseDetailAppBar extends ConsumerWidget implements PreferredSizeWidget {
  final WidgetRef ref;
  final String exerciseId;

  const _ExerciseDetailAppBar({
    required this.ref,
    required this.exerciseId,
  });

  Future<void> _handleShare(BuildContext context, Exercise exercise) async {
    final text = 'Check out ${exercise.name} on ZenX!';
    await ShareService.shareText(text);
  }

  void _showOptionsMenu(BuildContext context, Exercise exercise) {
    showModalBottomSheet(
      context: context,
      backgroundColor: HevyColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(DesignTokens.radiusL)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(DesignTokens.paddingScreen),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (exercise.isCustom) ...[
              ListTile(
                leading: const Icon(Icons.edit, color: HevyColors.textPrimary),
                title: const Text('Edit Exercise', style: TextStyle(color: HevyColors.textPrimary)),
                onTap: () {
                  context.pop();
                  context.push('/exercises/${exercise.id}/edit');
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Delete Exercise', style: TextStyle(color: Colors.red)),
                onTap: () async {
                  context.pop();
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Delete Exercise'),
                      content: const Text('Are you sure you want to delete this exercise?'),
                      actions: [
                        TextButton(
                          onPressed: () => context.pop(false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => context.pop(true),
                          child: const Text('Delete', style: TextStyle(color: Colors.red)),
                        ),
                      ],
                    ),
                  );

                  if (confirmed == true && context.mounted) {
                    final repository = ref.read(exerciseRepositoryProvider);
                    final result = await repository.deleteExercise(exercise.id);
                    result.when(
                      success: (_) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Exercise deleted successfully'),
                              backgroundColor: Colors.green,
                            ),
                          );
                          context.pop();
                        }
                      },
                      failure: (failure) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(failure.message ?? 'Failed to delete exercise'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      },
                    );
                  }
                },
              ),
            ],
            ListTile(
              leading: const Icon(Icons.share, color: HevyColors.textPrimary),
              title: const Text('Share Exercise', style: TextStyle(color: HevyColors.textPrimary)),
              onTap: () {
                context.pop();
                _handleShare(context, exercise);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exerciseAsync = ref.watch(exerciseProvider(exerciseId));

    return AppBar(
      backgroundColor: HevyColors.background,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        color: HevyColors.textPrimary,
        onPressed: () => context.pop(),
      ),
      title: exerciseAsync.when(
        data: (exercise) => Text(
          exercise.name,
          style: const TextStyle(
            fontSize: DesignTokens.titleLarge,
            fontWeight: FontWeight.w600,
            color: HevyColors.textPrimary,
          ),
        ),
        loading: () => const Text(
          'Loading...',
          style: TextStyle(
            fontSize: DesignTokens.titleLarge,
            fontWeight: FontWeight.w600,
            color: HevyColors.textPrimary,
          ),
        ),
        error: (_, __) => const Text(
          'Exercise',
          style: TextStyle(
            fontSize: DesignTokens.titleLarge,
            fontWeight: FontWeight.w600,
            color: HevyColors.textPrimary,
          ),
        ),
      ),
      actions: [
        exerciseAsync.when(
          data: (exercise) => [
            IconButton(
              icon: const Icon(Icons.ios_share_rounded),
              color: HevyColors.textPrimary,
              onPressed: () => _handleShare(context, exercise),
            ),
            IconButton(
              icon: const Icon(Icons.more_vert),
              color: HevyColors.textPrimary,
              onPressed: () => _showOptionsMenu(context, exercise),
            ),
          ],
          loading: () => const [],
          error: (_, __) => const [],
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _ExerciseDetailContent extends ConsumerWidget {
  final WidgetRef ref;
  final String exerciseId;

  const _ExerciseDetailContent({
    required this.ref,
    required this.exerciseId,
  });

  String _formatEquipment(String? equipment) {
    if (equipment == null) return 'Unknown';
    switch (equipment.toUpperCase()) {
      case 'BARBELL':
        return 'Barbell';
      case 'DUMBBELL':
        return 'Dumbbell';
      case 'MACHINE':
        return 'Machine';
      case 'CABLE':
        return 'Cable';
      case 'BODYWEIGHT':
        return 'Bodyweight';
      case 'KETTLEBELL':
        return 'Kettlebell';
      case 'RESISTANCE_BAND':
        return 'Resistance Band';
      default:
        return equipment;
    }
  }

  String _formatCategory(String? category) {
    if (category == null) return 'Unknown';
    switch (category.toUpperCase()) {
      case 'CHEST':
        return 'Chest';
      case 'BACK':
        return 'Back';
      case 'LEGS':
        return 'Legs';
      case 'SHOULDERS':
        return 'Shoulders';
      case 'ARMS':
        return 'Arms';
      case 'CORE':
        return 'Core';
      case 'CARDIO':
        return 'Cardio';
      default:
        return category;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exerciseAsync = ref.watch(exerciseProvider(exerciseId));

    return exerciseAsync.when(
      data: (exercise) => CustomScrollView(
        slivers: [
          // Exercise info
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(DesignTokens.paddingScreen),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    exercise.name,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: DesignTokens.spacingM),
                  Wrap(
                    spacing: DesignTokens.spacingS,
                    runSpacing: DesignTokens.spacingS,
                    children: [
                      if (exercise.primaryMuscleGroup != null)
                        _InfoChip(
                          icon: Icons.fitness_center,
                          label: exercise.primaryMuscleGroup!,
                        ),
                      if (exercise.secondaryMuscleGroups.isNotEmpty)
                        _InfoChip(
                          icon: Icons.fitness_center_outlined,
                          label: exercise.secondaryMuscleGroups.join(', '),
                        ),
                      if (exercise.equipmentRequired != null)
                        _InfoChip(
                          icon: Icons.sports_gymnastics,
                          label: _formatEquipment(exercise.equipmentRequired),
                        ),
                      if (exercise.category != null)
                        _InfoChip(
                          icon: Icons.category,
                          label: _formatCategory(exercise.category),
                        ),
                    ],
                  ),
                  if (exercise.description != null) ...[
                    const SizedBox(height: DesignTokens.spacingL),
                    Text(
                      'Description',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: DesignTokens.spacingS),
                    Text(
                      exercise.description!,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Personal records section (placeholder - will be connected to analytics later)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: DesignTokens.paddingScreen,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Personal Records',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: DesignTokens.spacingM),
                  const Text(
                    'No records yet. Complete workouts with this exercise to see your PRs.',
                    style: TextStyle(color: HevyColors.textSecondary),
                  ),
                ],
              ),
            ),
          ),

          // Recent workouts section (placeholder - will be connected to workouts later)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(DesignTokens.paddingScreen),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Recent Workouts',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: DesignTokens.spacingM),
                  const Text(
                    'No recent workouts. Add this exercise to a workout to see history.',
                    style: TextStyle(color: HevyColors.textSecondary),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      loading: () => const Center(
        child: CircularProgressIndicator(),
      ),
      error: (error, stack) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: HevyColors.textSecondary,
            ),
            const SizedBox(height: DesignTokens.spacingM),
            Text(
              'Failed to load exercise',
              style: TextStyle(color: HevyColors.textSecondary),
            ),
            const SizedBox(height: DesignTokens.spacingL),
            ElevatedButton(
              onPressed: () {
                ref.invalidate(exerciseProvider(exerciseId));
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Provider for fetching a single exercise
final exerciseProvider = FutureProvider.family<Exercise, String>((ref, exerciseId) async {
  final repository = ref.read(exerciseRepositoryProvider);
  final result = await repository.getExercise(exerciseId);
  return result.when(
    success: (exercise) => exercise,
    failure: (failure) => throw Exception(failure.message ?? 'Failed to load exercise'),
  );
});

/// Info chip widget
class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(
        icon,
        size: DesignTokens.iconSmall,
      ),
      label: Text(label),
      backgroundColor: HevyColors.surfaceElevated,
    );
  }
}
        category: 'Legs',
        primaryMuscle: 'Quadriceps',
        secondaryMuscles: ['Glutes', 'Hamstrings'],
        equipment: 'Machine',
        description: 'A compound leg exercise performed on a leg press machine, targeting the quadriceps, glutes, and hamstrings.',
        oneRM: 200.0,
        maxReps: 12,
        maxVolume: 2400.0,
        recentWorkouts: [
          _RecentWorkout(date: DateTime.now().subtract(const Duration(days: 2)), sets: 4, volume: 3200),
          _RecentWorkout(date: DateTime.now().subtract(const Duration(days: 9)), sets: 4, volume: 3000),
        ],
      ),
      'bench_press_barbell': _ExerciseData(
        name: 'Bench Press (Barbell)',
        category: 'Chest',
        primaryMuscle: 'Chest',
        secondaryMuscles: const ['Shoulders', 'Triceps'],
        equipment: 'Barbell',
        description: 'A compound exercise targeting the chest, shoulders, and triceps.',
        oneRM: 120.0,
        maxReps: 10,
        maxVolume: 1440.0,
        recentWorkouts: [
          _RecentWorkout(date: DateTime.now().subtract(const Duration(days: 1)), sets: 4, volume: 480),
          _RecentWorkout(date: DateTime.now().subtract(const Duration(days: 5)), sets: 4, volume: 460),
        ], // Not const due to DateTime.now()
      ),
      'squat_barbell': _ExerciseData(
        name: 'Squat (Barbell)',
        category: 'Legs',
        primaryMuscle: 'Quadriceps',
        secondaryMuscles: ['Glutes', 'Hamstrings'],
        equipment: 'Barbell',
        description: 'A fundamental compound exercise targeting the entire lower body.',
        oneRM: 180.0,
        maxReps: 8,
        maxVolume: 2160.0,
        recentWorkouts: [
          _RecentWorkout(date: DateTime.now().subtract(const Duration(days: 3)), sets: 5, volume: 2700),
        ],
      ),
      'deadlift_barbell': _ExerciseData(
        name: 'Deadlift (Barbell)',
        category: 'Back',
        primaryMuscle: 'Upper Back',
        secondaryMuscles: ['Hamstrings', 'Glutes'],
        equipment: 'Barbell',
        description: 'A compound exercise targeting the posterior chain including back, glutes, and hamstrings.',
        oneRM: 220.0,
        maxReps: 6,
        maxVolume: 2640.0,
        recentWorkouts: [
          _RecentWorkout(date: DateTime.now().subtract(const Duration(days: 4)), sets: 3, volume: 1980),
        ],
      ),
      'lat_pulldown_cable': _ExerciseData(
        name: 'Lat Pulldown (Cable)',
        category: 'Back',
        primaryMuscle: 'Lats',
        secondaryMuscles: ['Biceps', 'Upper Back'],
        equipment: 'Cable',
        description: 'A pulling exercise targeting the latissimus dorsi and biceps.',
        oneRM: 90.0,
        maxReps: 12,
        maxVolume: 1080.0,
        recentWorkouts: [
          _RecentWorkout(date: DateTime.now().subtract(const Duration(days: 2)), sets: 4, volume: 1440),
        ],
      ),
      'shoulder_press_dumbbell': _ExerciseData(
        name: 'Shoulder Press (Dumbbell)',
        category: 'Shoulders',
        primaryMuscle: 'Shoulders',
        secondaryMuscles: ['Triceps'],
        equipment: 'Dumbbell',
        description: 'An overhead pressing movement targeting the shoulders and triceps.',
        oneRM: 45.0,
        maxReps: 10,
        maxVolume: 540.0,
        recentWorkouts: [
          _RecentWorkout(date: DateTime.now().subtract(const Duration(days: 5)), sets: 4, volume: 720),
        ],
      ),
      'triceps_rope_pushdown': _ExerciseData(
        name: 'Triceps Rope Pushdown',
        category: 'Arms',
        primaryMuscle: 'Triceps',
        secondaryMuscles: [],
        equipment: 'Cable',
        description: 'An isolation exercise targeting the triceps muscles.',
        oneRM: 50.0,
        maxReps: 15,
        maxVolume: 750.0,
        recentWorkouts: [
          _RecentWorkout(date: DateTime.now().subtract(const Duration(days: 1)), sets: 4, volume: 1000),
        ],
      ),
      'bicep_curl_dumbbell': _ExerciseData(
        name: 'Bicep Curl (Dumbbell)',
        category: 'Arms',
        primaryMuscle: 'Biceps',
        secondaryMuscles: [],
        equipment: 'Dumbbell',
        description: 'An isolation exercise targeting the biceps muscles.',
        oneRM: 25.0,
        maxReps: 12,
        maxVolume: 360.0,
        recentWorkouts: [
          _RecentWorkout(date: DateTime.now().subtract(const Duration(days: 2)), sets: 4, volume: 480),
        ],
      ),
      'row_cable': _ExerciseData(
        name: 'Seated Cable Row',
        category: 'Back',
        primaryMuscle: 'Upper Back',
        secondaryMuscles: ['Biceps', 'Lats'],
        equipment: 'Cable',
        description: 'A horizontal pulling exercise targeting the upper back and biceps.',
        oneRM: 80.0,
        maxReps: 10,
        maxVolume: 960.0,
        recentWorkouts: [
          _RecentWorkout(date: DateTime.now().subtract(const Duration(days: 3)), sets: 4, volume: 1280),
        ],
      ),
      'leg_extension_machine': _ExerciseData(
        name: 'Leg Extension (Machine)',
        category: 'Legs',
        primaryMuscle: 'Quadriceps',
        secondaryMuscles: [],
        equipment: 'Machine',
        description: 'An isolation exercise targeting the quadriceps muscles.',
        oneRM: 100.0,
        maxReps: 15,
        maxVolume: 1500.0,
        recentWorkouts: [
          _RecentWorkout(date: DateTime.now().subtract(const Duration(days: 6)), sets: 3, volume: 900),
        ],
      ),
    };

    // Return exercise data or default to Bench Press
    return exercisesMap[exerciseId] ?? _ExerciseData(
      name: 'Bench Press',
      category: 'Chest',
      primaryMuscle: 'Chest',
      secondaryMuscles: ['Shoulders', 'Triceps'],
      equipment: 'Barbell',
      description: 'A compound exercise targeting the chest, shoulders, and triceps.',
      oneRM: 100.0,
      maxReps: 12,
      maxVolume: 1200.0,
      recentWorkouts: [
        _RecentWorkout(date: DateTime.now().subtract(const Duration(days: 2)), sets: 3, volume: 630),
        _RecentWorkout(date: DateTime.now().subtract(const Duration(days: 5)), sets: 3, volume: 600),
      ],
    );
  }

  @override
  PreferredSizeWidget? buildAppBar(BuildContext context, WidgetRef ref) {
    final exerciseData = _getExerciseData(exerciseId);
    
    return AppBar(
      backgroundColor: HevyColors.background,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        color: HevyColors.textPrimary,
        onPressed: () => context.pop(),
      ),
      title: Text(
        exerciseData.name,
        style: const TextStyle(
          fontSize: DesignTokens.titleLarge,
          fontWeight: FontWeight.w600,
          color: HevyColors.textPrimary,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.ios_share_rounded),
          color: HevyColors.textPrimary,
          onPressed: () async {
            final shareService = ShareService();
            await shareService.shareExercise(
              exerciseName: exerciseData.name,
              exerciseUrl: 'https://zenx.app/exercises/$exerciseId',
            );
          },
        ),
        IconButton(
          icon: const Icon(Icons.more_vert),
          color: HevyColors.textPrimary,
          onPressed: () {
            showModalBottomSheet(
              context: context,
              builder: (context) => SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      leading: const Icon(Icons.edit),
                      title: const Text('Edit Exercise'),
                      onTap: () {
                        Navigator.pop(context);
                        context.push('/exercises/$exerciseId/edit');
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.delete, color: HevyColors.error),
                      title: const Text('Delete Exercise', style: TextStyle(color: HevyColors.error)),
                      onTap: () {
                        Navigator.pop(context);
                        // TODO: Show delete confirmation and call delete API
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Delete functionality coming soon'),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  @override
  Widget buildBody(BuildContext context, WidgetRef ref) {
    final exerciseData = _getExerciseData(exerciseId);

    return CustomScrollView(
      slivers: [
        // Exercise info
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(DesignTokens.paddingScreen),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exerciseData.name,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: DesignTokens.spacingM),
                Wrap(
                  spacing: DesignTokens.spacingS,
                  runSpacing: DesignTokens.spacingS,
                  children: [
                    _InfoChip(
                      icon: Icons.fitness_center,
                      label: exerciseData.primaryMuscle,
                    ),
                    if (exerciseData.secondaryMuscles.isNotEmpty)
                      _InfoChip(
                        icon: Icons.fitness_center_outlined,
                        label: exerciseData.secondaryMuscles.join(', '),
                      ),
                    _InfoChip(
                      icon: Icons.sports_gymnastics,
                      label: exerciseData.equipment,
                    ),
                    _InfoChip(
                      icon: Icons.category,
                      label: exerciseData.category,
                    ),
                  ],
                ),
                const SizedBox(height: DesignTokens.spacingL),
                Text(
                  'Description',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: DesignTokens.spacingS),
                Text(
                  exerciseData.description,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),

        // Personal records
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: DesignTokens.paddingScreen,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Personal Records',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: DesignTokens.spacingM),
                _PRRow(label: '1RM', value: '${exerciseData.oneRM.toInt()} kg'),
                const SizedBox(height: DesignTokens.spacingS),
                _PRRow(label: 'Max Reps', value: exerciseData.maxReps.toString()),
                const SizedBox(height: DesignTokens.spacingS),
                _PRRow(label: 'Max Volume', value: '${exerciseData.maxVolume.toInt()} kg'),
              ],
            ),
          ),
        ),

        // Recent workouts
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(DesignTokens.paddingScreen),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Recent Workouts',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: DesignTokens.spacingM),
                ...exerciseData.recentWorkouts.map((workout) => Padding(
                  padding: const EdgeInsets.only(bottom: DesignTokens.spacingS),
                  child: _RecentWorkoutRow(
                    date: workout.date,
                    sets: '${workout.sets} sets',
                    volume: '${workout.volume.toInt()} kg',
                  ),
                )),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Info chip widget
class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(
        icon,
        size: DesignTokens.iconSmall, // 16dp
      ),
      label: Text(label),
      backgroundColor: HevyColors.surfaceElevated,
    );
  }
}

/// PR row widget
class _PRRow extends StatelessWidget {
  final String label;
  final String value;

  const _PRRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(DesignTokens.paddingScreen),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.emoji_events,
                  color: HevyColors.accentOrange,
                  size: DesignTokens.iconSmall, // 16dp (small inline icon)
                ),
                const SizedBox(width: DesignTokens.spacingS),
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
            Text(
              value,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: HevyColors.accentOrange,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Recent workout row
class _RecentWorkoutRow extends StatelessWidget {
  final DateTime date;
  final String sets;
  final String volume;

  const _RecentWorkoutRow({
    required this.date,
    required this.sets,
    required this.volume,
  });

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: () {
          // TODO: Navigate to workout detail
        },
        borderRadius: BorderRadius.circular(DesignTokens.radiusL),
        child: Padding(
          padding: const EdgeInsets.all(DesignTokens.paddingScreen),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatDate(date),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              Row(
                children: [
                  Text(
                    sets,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(width: DesignTokens.spacingM),
                  Text(
                    volume,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(width: DesignTokens.spacingS),
                  const Icon(
                    Icons.chevron_right,
                    size: DesignTokens.iconSmall, // 16dp
                    color: HevyColors.textTertiary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Exercise data model
class _ExerciseData {
  final String name;
  final String category;
  final String primaryMuscle;
  final List<String> secondaryMuscles;
  final String equipment;
  final String description;
  final double oneRM;
  final int maxReps;
  final double maxVolume;
  final List<_RecentWorkout> recentWorkouts;

  _ExerciseData({
    required this.name,
    required this.category,
    required this.primaryMuscle,
    required this.secondaryMuscles,
    required this.equipment,
    required this.description,
    required this.oneRM,
    required this.maxReps,
    required this.maxVolume,
    required this.recentWorkouts,
  });
}

/// Recent workout data model
class _RecentWorkout {
  final DateTime date;
  final int sets;
  final double volume;

  _RecentWorkout({
    required this.date,
    required this.sets,
    required this.volume,
  });
}
