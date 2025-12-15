import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/presentation/base_screen.dart';
import '../../../../core/design/design_tokens.dart';
import '../../../../core/design/hevy_colors.dart';
import '../../../../core/utils/result.dart';
import '../providers/workout_providers.dart';
import '../../data/workout_templates.dart';
import '../../exercises/presentation/providers/exercise_providers.dart';

/// Create workout screen (Hevy style)
class CreateWorkoutScreen extends BaseScreen {
  const CreateWorkoutScreen({super.key});

  @override
  PreferredSizeWidget? buildAppBar(BuildContext context, WidgetRef ref) {
    return _CreateWorkoutAppBar(ref: ref);
  }

  @override
  Widget buildBody(BuildContext context, WidgetRef ref) {
    return _CreateWorkoutContent(ref: ref);
  }
}

class _CreateWorkoutAppBar extends ConsumerWidget implements PreferredSizeWidget {
  final WidgetRef ref;

  const _CreateWorkoutAppBar({required this.ref});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppBar(
      backgroundColor: HevyColors.background,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.close),
        color: HevyColors.textPrimary,
        onPressed: () => context.pop(),
      ),
      title: const Text(
        'New Workout',
        style: TextStyle(
          fontSize: DesignTokens.titleLarge,
          fontWeight: FontWeight.w600,
          color: HevyColors.textPrimary,
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _CreateWorkoutContent extends ConsumerStatefulWidget {
  final WidgetRef ref;

  const _CreateWorkoutContent({required this.ref});

  @override
  ConsumerState<_CreateWorkoutContent> createState() => _CreateWorkoutContentState();
}

class _CreateWorkoutContentState extends ConsumerState<_CreateWorkoutContent> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _loadTemplate(BuildContext context, WidgetRef ref, WorkoutTemplate template) async {
    // Set workout name
    _nameController.text = template.name;

    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    try {
      final exerciseRepository = ref.read(exerciseRepositoryProvider);
      final workoutRepository = ref.read(workoutRepositoryProvider);

      // Search for exercises by name
      final workoutExercises = <Map<String, dynamic>>[];
      int order = 1;

      for (final exerciseName in template.exerciseNames) {
        final searchResult = await exerciseRepository.getExercises(query: exerciseName, limit: 1);
        searchResult.when(
          success: (exercises) {
            if (exercises.isNotEmpty) {
              workoutExercises.add({
                'exerciseId': exercises.first.id,
                'order': order++,
                'sets': [], // Empty sets, user will add during workout
              });
            }
          },
          failure: (_) {
            // Exercise not found, skip it
          },
        );
      }

      // Create workout with template exercises
      final createResult = await workoutRepository.createWorkout(
        name: template.name,
        visibility: 'PRIVATE',
        workoutExercises: workoutExercises.isNotEmpty ? workoutExercises : null,
      );

      if (mounted) {
        Navigator.pop(context); // Close loading dialog

        createResult.when(
          success: (workout) async {
            // Start the workout
            final startResult = await workoutRepository.startWorkout(workout.id);
            startResult.when(
              success: (startedWorkout) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${template.name} workout started with ${workoutExercises.length} exercises'),
                      backgroundColor: Colors.green,
                    ),
                  );
                  context.push('/workouts/${startedWorkout.id}/active');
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
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading template: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _handleStartWorkout() async {
    if (!_formKey.currentState!.validate()) return;

    final workoutName = _nameController.text.trim();
    if (workoutName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a workout name'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final repository = widget.ref.read(workoutRepositoryProvider);
    
    // Create the workout
    final createResult = await repository.createWorkout(
      name: workoutName,
      visibility: 'PRIVATE',
    );

    createResult.when(
      success: (workout) async {
        // Start the workout
        final startResult = await repository.startWorkout(workout.id);
        
        startResult.when(
          success: (startedWorkout) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Workout started'),
                  backgroundColor: Colors.green,
                ),
              );
              context.push('/workouts/active', extra: startedWorkout.id);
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

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(DesignTokens.paddingScreen),
      child: Form(
        key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Workout name input
            TextFormField(
              controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Workout Name',
              hintText: 'e.g., Push Day, Leg Day',
              prefixIcon: Icon(Icons.fitness_center),
            ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a workout name';
                }
                return null;
            },
          ),
          const SizedBox(height: DesignTokens.spacingL),

          // Quick templates section
          Text(
            'Quick Start',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: DesignTokens.spacingM),
          Wrap(
            spacing: DesignTokens.spacingS,
            runSpacing: DesignTokens.spacingS,
            children: WorkoutTemplates.all.map((template) {
              return _TemplateChip(
                label: template.name,
                icon: template.icon,
                description: template.description,
                onTap: () => _loadTemplate(context, ref, template),
              );
            }).toList(),
          ),
          const SizedBox(height: DesignTokens.spacingXL),

            // Add exercise button (will be available in active workout screen)
          OutlinedButton.icon(
            onPressed: () {
              context.push('/exercises');
            },
            icon: const Icon(Icons.add),
              label: const Text('Browse Exercises'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 50),
            ),
          ),
          const SizedBox(height: DesignTokens.spacingL),

            // Start workout button
            ElevatedButton(
              onPressed: _isLoading ? null : _handleStartWorkout,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  vertical: DesignTokens.paddingButtonVertical,
                ),
                minimumSize: const Size(double.infinity, 50),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Start Workout'),
            ),
            const SizedBox(height: DesignTokens.spacingL),

            // Recent workouts section (placeholder - will be connected later)
          Text(
            'Recent Workouts',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: DesignTokens.spacingM),
            const Text(
              'Your recent workouts will appear here',
              style: TextStyle(color: HevyColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

/// Template chip widget
class _TemplateChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final String? description;
  final VoidCallback onTap;

  const _TemplateChip({
    required this.label,
    required this.icon,
    this.description,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(DesignTokens.radiusM),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: DesignTokens.paddingM,
          vertical: DesignTokens.spacingS,
        ),
        decoration: BoxDecoration(
          color: HevyColors.surfaceElevated,
          borderRadius: BorderRadius.circular(DesignTokens.radiusM),
          border: Border.all(color: HevyColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: DesignTokens.iconSmall, // 16dp (closest to 18)
              color: HevyColors.primary,
            ),
            const SizedBox(width: DesignTokens.spacingXS),
            Text(label),
          ],
        ),
      ),
    );
  }
}

/// Recent workout card
class _RecentWorkoutCard extends StatelessWidget {
  final String name;
  final DateTime date;
  final List<String> exercises;
  final VoidCallback onTap;

  const _RecentWorkoutCard({
    required this.name,
    required this.date,
    required this.exercises,
    required this.onTap,
  });

  String _getTimeAgo(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else {
      return 'Just now';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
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
                  Text(
                    name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    _getTimeAgo(date),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: DesignTokens.spacingS),
              Wrap(
                spacing: DesignTokens.spacingXS,
                runSpacing: DesignTokens.spacingXS,
                children: exercises.map((exercise) {
                  return Chip(
                    label: Text(
                      exercise,
                      style: const TextStyle(fontSize: 12),
                    ),
                    backgroundColor: HevyColors.surfaceElevated,
                    padding: EdgeInsets.zero,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
