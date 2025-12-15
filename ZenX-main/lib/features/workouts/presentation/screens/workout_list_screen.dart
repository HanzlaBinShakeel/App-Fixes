import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/presentation/base_screen.dart';
import '../../../../core/design/design_tokens.dart';
import '../../../../core/design/hevy_colors.dart';
import '../../../../core/utils/result.dart';
import '../../data/workout_progress_storage.dart';
import '../providers/workout_providers.dart';

/// Workout list screen - Matches screenshot exactly
class WorkoutListScreen extends ConsumerStatefulWidget {
  const WorkoutListScreen({super.key});

  @override
  ConsumerState<WorkoutListScreen> createState() => _WorkoutListScreenState();
}

class _WorkoutListScreenState extends ConsumerState<WorkoutListScreen> {
  bool _hasActiveWorkout = false;

  @override
  void initState() {
    super.initState();
    _checkActiveWorkout();
  }

  Future<void> _checkActiveWorkout() async {
    final hasActive = await WorkoutProgressStorage.hasActiveWorkout();
    if (mounted) {
      setState(() {
        _hasActiveWorkout = hasActive;
      });
    }
  }

  Future<void> _startWorkout() async {
    // Create a new workout first
    final repository = ref.read(workoutRepositoryProvider);
    final createResult = await repository.createWorkout(
      name: 'Workout ${DateTime.now().toString().split(' ')[0]}',
      visibility: 'PRIVATE',
    );

    createResult.when(
      success: (workout) async {
        // Start the workout
        final startResult = await repository.startWorkout(workout.id);
        startResult.when(
          success: (startedWorkout) async {
            await WorkoutProgressStorage.setActiveWorkout(true, workoutId: startedWorkout.id);
            if (mounted) {
              final result = await context.push('/workouts/${startedWorkout.id}/active');
              if (result == true) {
                // Workout was finished or discarded
                await WorkoutProgressStorage.setActiveWorkout(false);
              }
              _checkActiveWorkout();
              // Refresh workouts list
              ref.invalidate(workoutsProvider);
              ref.invalidate(workoutHistoryProvider);
            }
          },
          failure: (failure) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(failure.message ?? 'Failed to start workout'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
        );
      },
      failure: (failure) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(failure.message ?? 'Failed to create workout'),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
    );
  }

  Future<void> _resumeWorkout() async {
    // Get the active workout ID from storage
    final activeWorkoutId = await WorkoutProgressStorage.getActiveWorkoutId();
    if (activeWorkoutId != null && mounted) {
      // Navigate to active workout with the saved workout ID
      context.push('/workouts/$activeWorkoutId/active');
    } else if (mounted) {
      // No active workout, start a new one
      await _startWorkout();
    }
  }

  Future<void> _discardWorkout() async {
    await WorkoutProgressStorage.setActiveWorkout(false);
    _checkActiveWorkout();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar(context, ref),
      body: buildBody(context, ref),
    );
  }

  PreferredSizeWidget? buildAppBar(BuildContext context, WidgetRef ref) {
    return AppBar(
      backgroundColor: HevyColors.background,
      elevation: 0,
      centerTitle: true,
      title: const Text(
        'Workout',
        style: TextStyle(
          fontSize: DesignTokens.titleLarge,
          fontWeight: FontWeight.w600,
          color: HevyColors.textPrimary,
        ),
      ),
    );
  }

  Widget buildBody(BuildContext context, WidgetRef ref) {
    final routines = _generateMockRoutines();
    
    return SafeArea(
      top: false,
      child: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    DesignTokens.paddingScreen,
                    DesignTokens.spacingXL,
                    DesignTokens.paddingScreen,
                    _hasActiveWorkout ? 120 : DesignTokens.spacingM,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Quick Start',
                        style: TextStyle(
                          fontSize: DesignTokens.titleLarge,
                          fontWeight: FontWeight.w600,
                          color: HevyColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: DesignTokens.spacingM),
                      _QuickStartButton(
                        onTap: _startWorkout,
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: DesignTokens.paddingScreen,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Text(
                            'Routines',
                            style: TextStyle(
                              fontSize: DesignTokens.titleLarge,
                              fontWeight: FontWeight.w600,
                              color: HevyColors.textPrimary,
                            ),
                          ),
                          _IconSquareButton(
                            icon: Icons.add,
                            onTap: () => context.push('/workouts/routines/create'),
                          ),
                        ],
                      ),
                      const SizedBox(height: DesignTokens.spacingM),
                      Row(
                        children: [
                          Expanded(
                            child: _RoutineActionButton(
                              icon: Icons.assignment_outlined,
                              label: 'New Routine',
                              onTap: () => context.push('/workouts/routines/create'),
                            ),
                          ),
                          const SizedBox(width: DesignTokens.spacingM),
                          Expanded(
                            child: _RoutineActionButton(
                              icon: Icons.search_rounded,
                              label: 'Explore',
                              onTap: () => context.push('/workouts/routines/explore'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: DesignTokens.spacingL),
                      _MyRoutinesSection(routines: routines),
                    ],
                  ),
                ),
              ),
              // Recent Workouts Section
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: DesignTokens.paddingScreen,
                    vertical: DesignTokens.spacingL,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Recent Workouts',
                        style: TextStyle(
                          fontSize: DesignTokens.titleLarge,
                          fontWeight: FontWeight.w600,
                          color: HevyColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: DesignTokens.spacingM),
                      _RecentWorkoutsList(),
                    ],
                  ),
                ),
              ),
            ],
          ),
          // Floating workout progress banner at bottom
          if (_hasActiveWorkout)
            Positioned(
              bottom: DesignTokens.spacingM,
              left: DesignTokens.paddingScreen,
              right: DesignTokens.paddingScreen,
              child: _WorkoutProgressBanner(
                onResume: _resumeWorkout,
                onDiscard: _discardWorkout,
              ),
            ),
        ],
      ),
    );
  }

  List<_Routine> _generateMockRoutines() {
    return [
      _Routine(
        name: 'Arms',
        exercises: [
          'Triceps Rope Pushdown',
          'Reverse Bar Grip Triceps',
          'Overhead Triceps Extension (Cable)',
          'Bicep Curl (Dumbbell)',
          'Hammer Curl (Dumbbell)',
        ],
      ),
      _Routine(
        name: 'Back workout',
        exercises: [
          'Pull Up',
          'Seated Cable Row - V Grip (Cable)',
          'Lat Pulldown (Cable)',
          'Iso-Lateral Row (Machine)',
          'Bent Over Row (Barbell)',
        ],
      ),
      _Routine(
        name: 'Push',
        exercises: [
          'Bench Press (Barbell)',
          'Shoulder Press (Dumbbell)',
          'Incline Bench Press (Barbell)',
          'Lateral Raise (Dumbbell)',
        ],
      ),
    ];
  }
}

class _QuickStartButton extends StatelessWidget {
  final VoidCallback onTap;

  const _QuickStartButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(DesignTokens.radiusL),
      onTap: onTap,
      child: Ink(
        padding: const EdgeInsets.symmetric(
          horizontal: DesignTokens.paddingScreen,
          vertical: DesignTokens.spacingL,
        ),
        decoration: BoxDecoration(
          color: HevyColors.surface,
          borderRadius: BorderRadius.circular(DesignTokens.radiusL),
          border: Border.all(color: HevyColors.border),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(DesignTokens.spacingS),
              decoration: BoxDecoration(
                color: HevyColors.surfaceElevated,
                borderRadius: BorderRadius.circular(DesignTokens.radiusFull),
              ),
              child: const Icon(
                Icons.add,
                color: HevyColors.textPrimary,
                size: 20,
              ),
            ),
            const SizedBox(width: DesignTokens.spacingM),
            const Expanded(
              child: Text(
                'Start Empty Workout',
                style: TextStyle(
                  fontSize: DesignTokens.titleLarge,
                  fontWeight: FontWeight.w600,
                  color: HevyColors.textPrimary,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: HevyColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

class _RoutineActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _RoutineActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(DesignTokens.radiusL),
      onTap: onTap,
      child: Ink(
        decoration: BoxDecoration(
          color: HevyColors.surface,
          borderRadius: BorderRadius.circular(DesignTokens.radiusL),
          border: Border.all(color: HevyColors.border),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: DesignTokens.spacingL,
          vertical: DesignTokens.spacingL,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(DesignTokens.spacingXS),
              decoration: BoxDecoration(
                color: HevyColors.surfaceElevated,
                borderRadius: BorderRadius.circular(DesignTokens.radiusM),
              ),
              child: Icon(
                icon,
                color: HevyColors.textPrimary,
                size: 18,
              ),
            ),
            const SizedBox(width: DesignTokens.spacingS),
            Text(
              label,
              style: const TextStyle(
                fontSize: DesignTokens.bodyLarge,
                fontWeight: FontWeight.w600,
                color: HevyColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MyRoutinesSection extends StatefulWidget {
  final List<_Routine> routines;

  const _MyRoutinesSection({required this.routines});

  @override
  State<_MyRoutinesSection> createState() => _MyRoutinesSectionState();
}

class _MyRoutinesSectionState extends State<_MyRoutinesSection> {
  bool _isExpanded = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () {
            setState(() {
              _isExpanded = !_isExpanded;
            });
          },
          child: Row(
            children: [
              Icon(
                _isExpanded ? Icons.keyboard_arrow_down : Icons.keyboard_arrow_right,
                color: HevyColors.textPrimary,
                size: 20,
              ),
              const SizedBox(width: DesignTokens.spacingXS),
              Text(
                'My Routines (${widget.routines.length})',
                style: const TextStyle(
                  fontSize: DesignTokens.bodyLarge,
                  fontWeight: FontWeight.w500,
                  color: HevyColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        if (_isExpanded) ...[
          const SizedBox(height: DesignTokens.spacingM),
          ...widget.routines.map((routine) => Padding(
                padding: const EdgeInsets.only(bottom: DesignTokens.spacingM),
                child: _RoutineCard(routine: routine),
              )),
        ],
      ],
    );
  }
}

class _RoutineCard extends StatelessWidget {
  final _Routine routine;

  const _RoutineCard({required this.routine});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: HevyColors.surface,
        borderRadius: BorderRadius.circular(DesignTokens.radiusL),
        border: Border.all(color: HevyColors.border),
      ),
      padding: const EdgeInsets.all(DesignTokens.paddingScreen),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  routine.name,
                  style: const TextStyle(
                    fontSize: DesignTokens.titleLarge,
                    fontWeight: FontWeight.w600,
                    color: HevyColors.textPrimary,
                  ),
                ),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.more_horiz),
                color: HevyColors.textSecondary,
                iconSize: 20,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
              ),
            ],
          ),
          const SizedBox(height: DesignTokens.spacingS),
          Text(
            routine.exercises.join(', '),
            style: const TextStyle(
              fontSize: DesignTokens.bodyMedium,
              color: HevyColors.textSecondary,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: DesignTokens.spacingL),
          SizedBox(
            width: double.infinity,
              child: ElevatedButton(
              onPressed: () {
                context.push('/workouts/active', extra: {
                  'exercises': routine.exercises,
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: HevyColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: DesignTokens.spacingM),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(DesignTokens.radiusM),
                ),
              ),
              child: const Text(
                'Start Routine',
                style: TextStyle(
                  fontSize: DesignTokens.bodyLarge,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IconSquareButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _IconSquareButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: HevyColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: HevyColors.border),
          ),
          child: Icon(icon, size: 18, color: HevyColors.textPrimary),
        ),
      ),
    );
  }
}

class _WorkoutProgressBanner extends StatelessWidget {
  final VoidCallback onResume;
  final VoidCallback onDiscard;

  const _WorkoutProgressBanner({
    required this.onResume,
    required this.onDiscard,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(DesignTokens.spacingL),
      decoration: BoxDecoration(
        color: HevyColors.surface,
        borderRadius: BorderRadius.circular(DesignTokens.radiusL),
        border: Border.all(color: HevyColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Workout in Progress',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: DesignTokens.spacingM),
          Row(
            children: [
              Expanded(
                child: TextButton.icon(
                  onPressed: onResume,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: DesignTokens.spacingM),
                    backgroundColor: HevyColors.surfaceElevated,
                    foregroundColor: HevyColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(DesignTokens.radiusM),
                    ),
                  ),
                  icon: const Icon(Icons.play_arrow),
                  label: const Text(
                    'Resume',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(width: DesignTokens.spacingM),
              Expanded(
                child: TextButton.icon(
                  onPressed: onDiscard,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: DesignTokens.spacingM),
                    backgroundColor: HevyColors.surfaceElevated,
                    foregroundColor: HevyColors.error,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(DesignTokens.radiusM),
                    ),
                  ),
                  icon: const Icon(Icons.close),
                  label: const Text(
                    'Discard',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Routine {
  final String name;
  final List<String> exercises;

  _Routine({
    required this.name,
    required this.exercises,
  });
}

/// Recent workouts list widget
class _RecentWorkoutsList extends ConsumerWidget {
  const _RecentWorkoutsList();

  String _formatDate(DateTime? date) {
    if (date == null) return 'N/A';
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  String _formatDuration(int? durationSeconds) {
    if (durationSeconds == null) return 'N/A';
    final duration = Duration(seconds: durationSeconds);
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '${minutes}m';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workoutsAsync = ref.watch(workoutHistoryProvider);

    return workoutsAsync.when(
      data: (workouts) {
        if (workouts.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(DesignTokens.spacingL),
            child: Center(
              child: Text(
                'No workouts yet. Start your first workout!',
                style: TextStyle(
                  color: HevyColors.textSecondary,
                  fontSize: DesignTokens.bodyMedium,
                ),
              ),
            ),
          );
        }

        return Column(
          children: workouts.take(5).map((workout) {
            return Card(
              margin: const EdgeInsets.only(bottom: DesignTokens.spacingM),
              child: InkWell(
                onTap: () {
                  context.push('/workouts/${workout.id}/edit');
                },
                borderRadius: BorderRadius.circular(DesignTokens.radiusL),
                child: Padding(
                  padding: const EdgeInsets.all(DesignTokens.paddingScreen),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              workout.name ?? 'Untitled Workout',
                              style: const TextStyle(
                                fontSize: DesignTokens.titleMedium,
                                fontWeight: FontWeight.w600,
                                color: HevyColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: DesignTokens.spacingXS),
                            Row(
                              children: [
                                const Icon(
                                  Icons.calendar_today,
                                  size: 14,
                                  color: HevyColors.textSecondary,
                                ),
                                const SizedBox(width: DesignTokens.spacingXXS),
                                Text(
                                  _formatDate(workout.completedAt ?? workout.startedAt),
                                  style: const TextStyle(
                                    fontSize: DesignTokens.bodySmall,
                                    color: HevyColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(width: DesignTokens.spacingS),
                                const Icon(
                                  Icons.timer_outlined,
                                  size: 14,
                                  color: HevyColors.textSecondary,
                                ),
                                const SizedBox(width: DesignTokens.spacingXXS),
                                Text(
                                  _formatDuration(workout.durationSeconds),
                                  style: const TextStyle(
                                    fontSize: DesignTokens.bodySmall,
                                    color: HevyColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right,
                        color: HevyColors.textTertiary,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(DesignTokens.spacingL),
          child: CircularProgressIndicator(),
        ),
      ),
      error: (error, stack) => Padding(
        padding: const EdgeInsets.all(DesignTokens.spacingL),
        child: Center(
          child: Column(
            children: [
              const Icon(
                Icons.error_outline,
                size: 48,
                color: HevyColors.textSecondary,
              ),
              const SizedBox(height: DesignTokens.spacingM),
              const Text(
                'Failed to load workouts',
                style: TextStyle(color: HevyColors.textSecondary),
              ),
              const SizedBox(height: DesignTokens.spacingL),
              ElevatedButton(
                onPressed: () {
                  ref.invalidate(workoutHistoryProvider);
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
