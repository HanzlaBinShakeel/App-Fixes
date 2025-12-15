import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/design/design_tokens.dart';
import '../../../../core/design/hevy_colors.dart';
import '../../../../core/utils/result.dart';
import '../../data/workout_progress_storage.dart';
import '../providers/workout_providers.dart';

/// Active workout screen - Log Workout (matches screenshot exactly)
class ActiveWorkoutScreen extends ConsumerStatefulWidget {
  final String workoutId;
  final List<String>? initialExercises;

  const ActiveWorkoutScreen({
    super.key,
    required this.workoutId,
    this.initialExercises,
  });

  @override
  ConsumerState<ActiveWorkoutScreen> createState() => _ActiveWorkoutScreenState();
}

class _ActiveWorkoutScreenState extends ConsumerState<ActiveWorkoutScreen> {
  Timer? _timer;
  Timer? _clockTimer;
  Duration _elapsed = Duration.zero;
  DateTime? _startTime;
  bool _isPaused = false;
  bool _isTimerMode = true; // true = Timer, false = Stopwatch
  Duration _timerDuration = const Duration(minutes: 1); // Default 1 minute
  Duration _timerRemaining = const Duration(minutes: 1); // Remaining time for countdown
  bool _isTimerRunning = false;
  DateTime? _timerStartTime;
  DateTime? _stopwatchStartTime;
  bool _showTimerPanel = false;
  
  // Mock data - TODO: Replace with actual data from database
  final List<WorkoutExercise> _exercises = [];
  bool _isLoadingWorkout = true;

  @override
  void initState() {
    super.initState();
    // Set active workout
    WorkoutProgressStorage.setActiveWorkout(true, workoutId: widget.workoutId);
    
    // Load workout from backend
    _loadWorkout();
    
    // Start timer
        _startTime = DateTime.now();
        _startTimer();
    _startClockUpdateTimer();
  }

  Future<void> _loadWorkout() async {
    try {
      final repository = ref.read(workoutRepositoryProvider);
      final result = await repository.getWorkout(widget.workoutId);
      
      result.when(
        success: (workout) {
          if (mounted) {
            setState(() {
              _isLoadingWorkout = false;
              // TODO: Load exercises from workout.workoutExercises if available
              // For now, we'll add exercises manually via the exercise selector
            });
          }
        },
        failure: (failure) {
          if (mounted) {
            setState(() {
              _isLoadingWorkout = false;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(failure.message ?? 'Failed to load workout'),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingWorkout = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _clockTimer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_isPaused) {
        setState(() {
          _elapsed = DateTime.now().difference(_startTime!);
        });
      }
    });
  }

  void _startClockUpdateTimer() {
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_isTimerMode && _isTimerRunning && _timerStartTime != null) {
        setState(() {
          final elapsed = DateTime.now().difference(_timerStartTime!);
          _timerRemaining = Duration(
            seconds: (_timerDuration.inSeconds - elapsed.inSeconds).clamp(0, 3600),
          );
          if (_timerRemaining.inSeconds <= 0) {
            _isTimerRunning = false;
            _timerStartTime = null;
            // Optionally show notification or sound
          }
        });
      } else if (!_isTimerMode && _isTimerRunning) {
        // Update stopwatch - trigger rebuild to show updated elapsed time
        setState(() {});
      }
    });
  }

  void _togglePause() {
    setState(() {
      _isPaused = !_isPaused;
      if (_isPaused) {
        _timer?.cancel();
      } else {
        _startTimer();
      }
    });
  }

  void _startClockTimer() {
    setState(() {
      if (_isTimerMode) {
        _isTimerRunning = true;
        _timerStartTime = DateTime.now();
        _timerRemaining = _timerDuration;
      } else {
        // Stopwatch mode
        _isTimerRunning = true;
        _stopwatchStartTime = DateTime.now();
      }
    });
  }

  void _pauseClockTimer() {
    setState(() {
      _isTimerRunning = false;
      if (_isTimerMode && _timerStartTime != null) {
        final elapsed = DateTime.now().difference(_timerStartTime!);
        _timerRemaining = Duration(
          seconds: (_timerDuration.inSeconds - elapsed.inSeconds).clamp(0, 3600),
        );
        _timerStartTime = null;
      } else if (!_isTimerMode) {
        // Stopwatch mode - pause by clearing start time
        _stopwatchStartTime = null;
      }
    });
  }

  void _resetClockTimer() {
    setState(() {
      _isTimerRunning = false;
      _timerStartTime = null;
      _stopwatchStartTime = null;
      _timerRemaining = _timerDuration;
    });
  }

  String formatDuration(Duration duration) {
    final seconds = duration.inSeconds;
    if (seconds < 60) {
      return '${seconds}s';
    }
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    if (minutes < 60) {
      return '${minutes}min';
    }
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;
    return '${hours}h ${remainingMinutes}min';
  }

  String _formatTimer(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  Duration _getStopwatchElapsed() {
    if (_stopwatchStartTime != null && _isTimerRunning) {
      return DateTime.now().difference(_stopwatchStartTime!);
    }
    return Duration.zero;
  }

  void _adjustTimer(int seconds) {
    setState(() {
      _timerDuration = Duration(
        seconds: (_timerDuration.inSeconds + seconds).clamp(0, 3600),
      );
      if (!_isTimerRunning) {
        _timerRemaining = _timerDuration;
      }
    });
  }

  void _addExercise() {
    _showExerciseSelector();
  }

  Future<void> _showExerciseSelector() async {
    // Navigate to exercise library
    // TODO: Create a proper exercise picker that returns exercise data
    // For now, show a simple bottom sheet with option to browse exercises
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: HevyColors.surface,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(DesignTokens.radiusXL),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: HevyColors.textSecondary.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.search, color: HevyColors.primary),
              title: const Text('Browse Exercise Library'),
              onTap: () async {
                      Navigator.pop(context);
                // Navigate to exercise library
                // TODO: Implement exercise selection that returns exercise data
                context.push('/exercises');
                },
              ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.close, color: HevyColors.textSecondary),
              title: const Text('Cancel'),
              onTap: () => Navigator.pop(context),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _finishWorkout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Finish Workout'),
        content: Text('Duration: ${formatDuration(_elapsed)}\n\nSave this workout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    try {
      final repository = ref.read(workoutRepositoryProvider);
      
      // Prepare workout exercises and sets for backend
      final workoutExercises = <Map<String, dynamic>>[];
      for (int i = 0; i < _exercises.length; i++) {
        final exercise = _exercises[i];
        final sets = <Map<String, dynamic>>[];
        
        for (int j = 0; j < exercise.sets.length; j++) {
          final set = exercise.sets[j];
          if (set.completed && set.reps != null && set.weight > 0) {
            sets.add({
              'setNumber': j + 1,
              'reps': set.reps,
              'weight': set.weight,
              'isWarmup': false, // TODO: Add warmup detection
            });
          }
        }

        if (sets.isNotEmpty) {
          // Check if exercise.id is a valid UUID (from backend) or a temporary ID
          // If it's a temporary ID, we'll need to search for the exercise by name
          // For now, we'll skip exercises without proper IDs
          // TODO: Implement exercise lookup by name or require proper IDs
          try {
            // Try to use the ID as-is (if it's a UUID from backend)
            workoutExercises.add({
              'exerciseId': exercise.id,
              'order': i + 1,
              'sets': sets,
            });
          } catch (e) {
            // Skip exercises without valid IDs
            // TODO: Implement proper exercise ID resolution
          }
        }
      }

      // Update workout with exercises and sets
      if (workoutExercises.isNotEmpty) {
        await repository.updateWorkout(
          widget.workoutId,
          workoutExercises: workoutExercises,
        );
      }

      // Complete the workout with duration
      final durationSeconds = _elapsed.inSeconds;
      final completeResult = await repository.completeWorkout(
        widget.workoutId,
        durationSeconds: durationSeconds,
      );

      if (mounted) {
        Navigator.pop(context); // Close loading dialog

        completeResult.when(
          success: (_) {
              // Clear workout progress
            WorkoutProgressStorage.setActiveWorkout(false);
              if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Workout saved successfully'),
                  backgroundColor: Colors.green,
                ),
              );
              context.pop(true);
            }
          },
          failure: (failure) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(failure.message ?? 'Failed to save workout'),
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
            content: Text('Error saving workout: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _discardWorkout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard Workout'),
        content: const Text('Are you sure you want to discard this workout? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              // Clear workout progress
              await WorkoutProgressStorage.setActiveWorkout(false);
              if (mounted) {
                context.pop(true); // Return true to indicate workout discarded
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: HevyColors.error,
            ),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalVolume = _exercises.fold<double>(
      0.0,
      (sum, exercise) => sum + exercise.sets.fold<double>(
        0.0,
        (setSum, set) => setSum + (set.weight * (set.reps ?? 0)),
      ),
    );
    final totalSets = _exercises.fold<int>(
      0,
      (sum, exercise) => sum + exercise.sets.length,
    );

    return Scaffold(
      backgroundColor: HevyColors.background,
      appBar: AppBar(
        backgroundColor: HevyColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.keyboard_arrow_down),
          color: HevyColors.textPrimary,
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Log Workout',
          style: TextStyle(
            fontSize: DesignTokens.titleLarge,
            fontWeight: FontWeight.w600,
            color: HevyColors.textPrimary,
          ),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: DesignTokens.spacingS),
            child: Container(
              decoration: BoxDecoration(
                color: HevyColors.surface,
                borderRadius: BorderRadius.circular(DesignTokens.radiusM),
                border: Border.all(color: HevyColors.border),
              ),
              child: IconButton(
                icon: const Icon(Icons.timer_outlined),
                color: HevyColors.textPrimary,
                tooltip: 'Timer',
                onPressed: () {
                  setState(() {
                    _showTimerPanel = !_showTimerPanel;
                  });
                },
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(
              right: DesignTokens.paddingScreen,
              left: DesignTokens.spacingS,
              top: DesignTokens.spacingS,
              bottom: DesignTokens.spacingS,
            ),
            child: ElevatedButton(
              onPressed: _finishWorkout,
              style: ElevatedButton.styleFrom(
                backgroundColor: HevyColors.primary,
                foregroundColor: HevyColors.textPrimary,
                padding: const EdgeInsets.symmetric(
                  horizontal: DesignTokens.spacingL,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(DesignTokens.radiusM),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Finish',
                style: TextStyle(
                  fontSize: DesignTokens.bodyLarge,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
      body: _exercises.isEmpty
          ? _EmptyWorkoutState(
              onAddExercise: _addExercise,
              onDiscard: _discardWorkout,
              duration: _elapsed,
              volume: totalVolume,
              sets: totalSets,
              showTimerPanel: _showTimerPanel,
              isTimerMode: _isTimerMode,
              timerDuration: _timerDuration,
              timerRemaining: _timerRemaining,
              isTimerRunning: _isTimerRunning,
              stopwatchElapsed: _getStopwatchElapsed(),
              onToggleMode: () {
                setState(() {
                  _isTimerMode = !_isTimerMode;
                  if (_isTimerMode) {
                    _resetClockTimer();
                  } else {
                    _isTimerRunning = false;
                    _timerStartTime = null;
                  }
                });
              },
              onAdjustTimer: _adjustTimer,
              onStartTimer: _startClockTimer,
              onPauseTimer: _pauseClockTimer,
              onResetTimer: _resetClockTimer,
            )
          : ListView(
              padding: const EdgeInsets.all(DesignTokens.paddingScreen),
              children: [
                // Metrics
                _WorkoutMetrics(
                  duration: _elapsed,
                  volume: totalVolume,
                  sets: totalSets,
                ),
                if (_showTimerPanel) ...[
                  const SizedBox(height: DesignTokens.spacingXL),
                  // Clock section
                  _ClockSection(
                    isTimerMode: _isTimerMode,
                    timerDuration: _timerDuration,
                    timerRemaining: _timerRemaining,
                    elapsed: _isTimerMode ? _elapsed : _getStopwatchElapsed(),
                    isTimerRunning: _isTimerRunning,
                    onToggleMode: () {
                      setState(() {
                        _isTimerMode = !_isTimerMode;
                        if (_isTimerMode) {
                          _resetClockTimer();
                        } else {
                          // Reset stopwatch when switching to stopwatch mode
                          _isTimerRunning = false;
                          _timerStartTime = null;
                        }
                      });
                    },
                    onAdjustTimer: _adjustTimer,
                    onStartTimer: _startClockTimer,
                    onPauseTimer: _pauseClockTimer,
                    onResetTimer: _resetClockTimer,
                  ),
                  const SizedBox(height: DesignTokens.spacingXL),
                ],
                // Exercise list
                ..._exercises.asMap().entries.map((entry) {
                  final index = entry.key;
                  final exercise = entry.value;
                  return _ExerciseCard(
                    exercise: exercise,
                    exerciseIndex: index,
                    onAddSet: () => _addSet(index),
                    onUpdateSet: (setIndex, reps, weight) =>
                        _updateSet(index, setIndex, reps, weight),
                    onToggleComplete: (setIndex) =>
                        _toggleSetComplete(index, setIndex),
                  );
                }),
                const SizedBox(height: DesignTokens.spacingM),
                OutlinedButton.icon(
                  onPressed: _addExercise,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Exercise'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                  ),
                ),
                const SizedBox(height: DesignTokens.spacingXL),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: _discardWorkout,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: DesignTokens.spacingM),
                          backgroundColor: HevyColors.surface,
                          foregroundColor: HevyColors.error,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(DesignTokens.radiusM),
                            side: const BorderSide(color: HevyColors.border),
                          ),
                        ),
                        child: const Text(
                          'Discard Workout',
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

  void _addSet(int exerciseIndex) {
    setState(() {
      final exercise = _exercises[exerciseIndex];
      final lastSet = exercise.sets.isNotEmpty ? exercise.sets.last : null;
      exercise.sets.add(WorkoutSet(
        reps: lastSet?.reps ?? 10,
        weight: lastSet?.weight ?? 0.0,
        completed: false,
      ));
    });
  }

  void _updateSet(int exerciseIndex, int setIndex, int? reps, double? weight) {
    setState(() {
      final set = _exercises[exerciseIndex].sets[setIndex];
      set.reps = reps ?? set.reps;
      set.weight = weight ?? set.weight;
    });
  }

  void _toggleSetComplete(int exerciseIndex, int setIndex) {
    setState(() {
      _exercises[exerciseIndex].sets[setIndex].completed =
          !_exercises[exerciseIndex].sets[setIndex].completed;
    });
  }
}

class _WorkoutMetrics extends StatelessWidget {
  final Duration duration;
  final double volume;
  final int sets;

  const _WorkoutMetrics({
    required this.duration,
    required this.volume,
    required this.sets,
  });

  String formatDuration(Duration duration) {
    final seconds = duration.inSeconds;
    if (seconds < 60) {
      return '${seconds}s';
    }
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    if (minutes < 60) {
      return '${minutes}min';
    }
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;
    return '${hours}h ${remainingMinutes}min';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: DesignTokens.spacingL),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: HevyColors.border),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _MetricItem(
              label: 'Duration',
              value: formatDuration(duration),
              valueColor: HevyColors.primary,
              alignStart: true,
            ),
          ),
          Container(
            width: 1,
            height: 32,
            color: HevyColors.border,
          ),
          Expanded(
            child: _MetricItem(
              label: 'Volume',
              value: '${volume.toStringAsFixed(0)} kg',
              alignStart: true,
            ),
          ),
          Container(
            width: 1,
            height: 32,
            color: HevyColors.border,
          ),
          Expanded(
            child: _MetricItem(
              label: 'Sets',
              value: sets.toString(),
              alignStart: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricItem extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool alignStart;

  const _MetricItem({
    required this.label,
    required this.value,
    this.valueColor,
    this.alignStart = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          alignStart ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: DesignTokens.bodySmall,
            color: HevyColors.textSecondary,
          ),
        ),
        const SizedBox(height: DesignTokens.spacingXXS),
        Text(
          value,
          style: TextStyle(
            fontSize: DesignTokens.titleMedium,
            fontWeight: FontWeight.w600,
            color: valueColor ?? HevyColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _ClockSection extends StatelessWidget {
  final bool isTimerMode;
  final Duration timerDuration;
  final Duration timerRemaining;
  final Duration elapsed;
  final bool isTimerRunning;
  final VoidCallback onToggleMode;
  final Function(int) onAdjustTimer;
  final VoidCallback onStartTimer;
  final VoidCallback onPauseTimer;
  final VoidCallback onResetTimer;

  const _ClockSection({
    required this.isTimerMode,
    required this.timerDuration,
    required this.timerRemaining,
    required this.elapsed,
    required this.isTimerRunning,
    required this.onToggleMode,
    required this.onAdjustTimer,
    required this.onStartTimer,
    required this.onPauseTimer,
    required this.onResetTimer,
  });

  String _formatTimer(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;
    
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final displayDuration = isTimerMode ? timerRemaining : elapsed;
    
    return Card(
      color: HevyColors.surfaceElevated,
      child: Padding(
        padding: const EdgeInsets.all(DesignTokens.paddingScreen),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                const Icon(
                  Icons.settings,
                  size: 18,
                  color: HevyColors.textSecondary,
                ),
                const SizedBox(width: DesignTokens.spacingS),
                Text(
                  'Clock',
                  style: TextStyle(
                    fontSize: DesignTokens.titleMedium,
                    fontWeight: FontWeight.w600,
                    color: HevyColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: DesignTokens.spacingM),
            // Timer/Stopwatch toggle
            Row(
              children: [
                Expanded(
                  child: _ModeToggle(
                    label: 'Timer',
                    isSelected: isTimerMode,
                    onTap: () {
                      if (!isTimerMode) onToggleMode();
                    },
                  ),
                ),
                const SizedBox(width: DesignTokens.spacingS),
                Expanded(
                  child: _ModeToggle(
                    label: 'Stopwatch',
                    isSelected: !isTimerMode,
                    onTap: () {
                      if (isTimerMode) onToggleMode();
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: DesignTokens.spacingXL),
            // Circular timer
            Center(
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: HevyColors.primary,
                    width: 3,
                  ),
                ),
                child: Center(
                  child: Text(
                    _formatTimer(displayDuration),
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.w300,
                      color: HevyColors.textPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
            const SizedBox(height: DesignTokens.spacingXL),
            // Adjust buttons and Start/Pause/Reset
            if (isTimerMode) ...[
              // Adjust timer buttons (only in timer mode)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: isTimerRunning ? null : () => onAdjustTimer(-15),
                    child: Text(
                      '-15s',
                      style: TextStyle(
                        fontSize: DesignTokens.bodyLarge,
                        color: isTimerRunning ? HevyColors.textSecondary : HevyColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: DesignTokens.spacingM),
                  TextButton(
                    onPressed: isTimerRunning ? null : () => onAdjustTimer(15),
                    child: Text(
                      '+15s',
                      style: TextStyle(
                        fontSize: DesignTokens.bodyLarge,
                        color: isTimerRunning ? HevyColors.textSecondary : HevyColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: DesignTokens.spacingM),
            ],
            // Start/Pause/Reset button
            Center(
              child: SizedBox(
                width: 200,
                child: ElevatedButton(
                  onPressed: () {
                    if (isTimerMode) {
                      if (isTimerRunning) {
                        onPauseTimer();
                      } else if (timerRemaining.inSeconds > 0) {
                        onStartTimer();
                      } else {
                        onResetTimer();
                      }
                    } else {
                      // Stopwatch mode
                      if (isTimerRunning) {
                        onPauseTimer();
                      } else {
                        onStartTimer();
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: HevyColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: DesignTokens.spacingM),
                  ),
                  child: Text(
                    isTimerMode
                        ? (isTimerRunning
                            ? 'Pause'
                            : (timerRemaining.inSeconds > 0 ? 'Start' : 'Reset'))
                        : (isTimerRunning ? 'Pause' : 'Start'),
                    style: const TextStyle(
                      fontSize: DesignTokens.bodyLarge,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            if (isTimerMode && isTimerRunning) ...[
              const SizedBox(height: DesignTokens.spacingS),
              Center(
                child: TextButton(
                  onPressed: onResetTimer,
                  child: const Text(
                    'Reset',
                    style: TextStyle(
                      fontSize: DesignTokens.bodyMedium,
                      color: HevyColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ModeToggle extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ModeToggle({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(DesignTokens.radiusM),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: DesignTokens.spacingS),
        decoration: BoxDecoration(
          color: isSelected ? HevyColors.primary : HevyColors.surface,
          borderRadius: BorderRadius.circular(DesignTokens.radiusM),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: DesignTokens.bodyMedium,
              fontWeight: FontWeight.w500,
              color: isSelected ? Colors.white : HevyColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

/// Empty workout state - matches screenshot exactly
class _EmptyWorkoutState extends StatelessWidget {
  final VoidCallback onAddExercise;
  final VoidCallback onDiscard;
  final Duration duration;
  final double volume;
  final int sets;
  final bool showTimerPanel;
  final bool isTimerMode;
  final Duration timerDuration;
  final Duration timerRemaining;
  final bool isTimerRunning;
  final Duration stopwatchElapsed;
  final VoidCallback onToggleMode;
  final Function(int) onAdjustTimer;
  final VoidCallback onStartTimer;
  final VoidCallback onPauseTimer;
  final VoidCallback onResetTimer;

  const _EmptyWorkoutState({
    required this.onAddExercise,
    required this.onDiscard,
    required this.duration,
    required this.volume,
    required this.sets,
    required this.showTimerPanel,
    required this.isTimerMode,
    required this.timerDuration,
    required this.timerRemaining,
    required this.isTimerRunning,
    required this.stopwatchElapsed,
    required this.onToggleMode,
    required this.onAdjustTimer,
    required this.onStartTimer,
    required this.onPauseTimer,
    required this.onResetTimer,
  });

  String formatDuration(Duration duration) {
    final seconds = duration.inSeconds;
    if (seconds < 60) {
      return '${seconds}s';
    }
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    if (minutes < 60) {
      return '${minutes}min';
    }
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;
    return '${hours}h ${remainingMinutes}min';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: DesignTokens.paddingScreen),
      child: Column(
        children: [
          _WorkoutMetrics(
            duration: duration,
            volume: volume,
            sets: sets,
          ),
          if (showTimerPanel) ...[
            const SizedBox(height: DesignTokens.spacingXL),
            // Clock section
            _ClockSection(
              isTimerMode: isTimerMode,
              timerDuration: timerDuration,
              timerRemaining: timerRemaining,
              elapsed: isTimerMode ? duration : stopwatchElapsed,
              isTimerRunning: isTimerRunning,
              onToggleMode: onToggleMode,
              onAdjustTimer: onAdjustTimer,
              onStartTimer: onStartTimer,
              onPauseTimer: onPauseTimer,
              onResetTimer: onResetTimer,
            ),
            const SizedBox(height: DesignTokens.spacingXL),
          ],
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.fitness_center,
                  size: 72,
                  color: HevyColors.textSecondary.withOpacity(0.4),
                ),
                const SizedBox(height: DesignTokens.spacingL),
                const Text(
                  'Get started',
                  style: TextStyle(
                    fontSize: DesignTokens.titleLarge,
                    fontWeight: FontWeight.w600,
                    color: HevyColors.textPrimary,
                  ),
                ),
                const SizedBox(height: DesignTokens.spacingS),
                const Text(
                  'Add an exercise to start your workout',
                  style: TextStyle(
                    fontSize: DesignTokens.bodyMedium,
                    color: HevyColors.textSecondary,
                  ),
                ),
                const SizedBox(height: DesignTokens.spacingXL),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onAddExercise,
                    icon: const Icon(Icons.add),
                    label: const Text(
                      'Add Exercise',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: HevyColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        vertical: DesignTokens.spacingM,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(DesignTokens.radiusM),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: DesignTokens.spacingXL),
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () {},
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: DesignTokens.spacingM),
                    backgroundColor: HevyColors.surface,
                    foregroundColor: HevyColors.textPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(DesignTokens.radiusM),
                      side: const BorderSide(color: HevyColors.border),
                    ),
                  ),
                  child: const Text(
                    'Settings',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(width: DesignTokens.spacingM),
              Expanded(
                child: TextButton(
                  onPressed: onDiscard,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: DesignTokens.spacingM),
                    backgroundColor: HevyColors.surface,
                    foregroundColor: HevyColors.error,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(DesignTokens.radiusM),
                      side: const BorderSide(color: HevyColors.border),
                    ),
                  ),
                  child: const Text(
                    'Discard Workout',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: DesignTokens.spacingXL),
        ],
      ),
    );
  }
}

/// Exercise card widget
class _ExerciseCard extends StatelessWidget {
  final WorkoutExercise exercise;
  final int exerciseIndex;
  final VoidCallback onAddSet;
  final Function(int, int?, double?) onUpdateSet;
  final Function(int) onToggleComplete;

  const _ExerciseCard({
    required this.exercise,
    required this.exerciseIndex,
    required this.onAddSet,
    required this.onUpdateSet,
    required this.onToggleComplete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: HevyColors.surfaceElevated,
      margin: const EdgeInsets.only(bottom: DesignTokens.spacingM),
      child: Padding(
        padding: const EdgeInsets.all(DesignTokens.paddingScreen),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              exercise.name,
              style: const TextStyle(
                fontSize: DesignTokens.titleMedium,
                fontWeight: FontWeight.w600,
                color: HevyColors.textPrimary,
              ),
            ),
            const SizedBox(height: DesignTokens.spacingM),
            ...exercise.sets.asMap().entries.map((entry) {
              final index = entry.key;
              final set = entry.value;
              return _SetRow(
                set: set,
                setIndex: index,
                onUpdate: (reps, weight) => onUpdateSet(index, reps, weight),
                onToggleComplete: () => onToggleComplete(index),
              );
            }),
            const SizedBox(height: DesignTokens.spacingS),
            OutlinedButton.icon(
              onPressed: onAddSet,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Set'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 40),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SetRow extends StatefulWidget {
  final WorkoutSet set;
  final int setIndex;
  final Function(int?, double?) onUpdate;
  final VoidCallback onToggleComplete;

  const _SetRow({
    required this.set,
    required this.setIndex,
    required this.onUpdate,
    required this.onToggleComplete,
  });

  @override
  State<_SetRow> createState() => _SetRowState();
}

class _SetRowState extends State<_SetRow> {
  late TextEditingController _repsController;
  late TextEditingController _weightController;

  @override
  void initState() {
    super.initState();
    _repsController = TextEditingController(
      text: widget.set.reps?.toString() ?? '',
    );
    _weightController = TextEditingController(
      text: widget.set.weight.toStringAsFixed(
        widget.set.weight == widget.set.weight.roundToDouble() ? 0 : 1,
      ),
    );
  }

  @override
  void didUpdateWidget(_SetRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.set.reps != widget.set.reps) {
      _repsController.text = widget.set.reps?.toString() ?? '';
    }
    if (oldWidget.set.weight != widget.set.weight) {
      _weightController.text = widget.set.weight.toStringAsFixed(
        widget.set.weight == widget.set.weight.roundToDouble() ? 0 : 1,
      );
    }
  }

  @override
  void dispose() {
    _repsController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = widget.set.completed;
    
    return Padding(
      padding: const EdgeInsets.only(bottom: DesignTokens.spacingS),
      child: Container(
        decoration: BoxDecoration(
          color: isCompleted ? HevyColors.success.withOpacity(0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(DesignTokens.radiusS),
          border: isCompleted 
              ? Border.all(color: HevyColors.success, width: 2)
              : null,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: DesignTokens.spacingM,
          vertical: DesignTokens.spacingS,
        ),
        child: Row(
          children: [
            SizedBox(
              width: 40,
              child: Text(
                '${widget.setIndex + 1}',
                style: TextStyle(
                  fontSize: DesignTokens.bodyMedium,
                  color: isCompleted ? HevyColors.success : HevyColors.textSecondary,
                  fontWeight: isCompleted ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
            Expanded(
              child: TextField(
                controller: _repsController,
                style: TextStyle(
                  color: isCompleted ? HevyColors.success : HevyColors.textPrimary,
                  fontWeight: isCompleted ? FontWeight.w600 : FontWeight.normal,
                ),
                decoration: InputDecoration(
                  hintText: 'Reps',
                  hintStyle: TextStyle(
                    color: isCompleted 
                        ? HevyColors.success.withOpacity(0.6)
                        : HevyColors.textSecondary,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(DesignTokens.radiusS),
                    borderSide: BorderSide(
                      color: isCompleted ? HevyColors.success : HevyColors.border,
                      width: isCompleted ? 2 : 1,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(DesignTokens.radiusS),
                    borderSide: BorderSide(
                      color: isCompleted ? HevyColors.success : HevyColors.border,
                      width: isCompleted ? 2 : 1,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(DesignTokens.radiusS),
                    borderSide: BorderSide(
                      color: isCompleted ? HevyColors.success : HevyColors.primary,
                      width: 2,
                    ),
                  ),
                  filled: isCompleted,
                  fillColor: isCompleted 
                      ? HevyColors.success.withOpacity(0.1)
                      : Colors.transparent,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  final reps = int.tryParse(value);
                  widget.onUpdate(reps, widget.set.weight);
                },
              ),
            ),
            const SizedBox(width: DesignTokens.spacingS),
            Expanded(
              child: TextField(
                controller: _weightController,
                style: TextStyle(
                  color: isCompleted ? HevyColors.success : HevyColors.textPrimary,
                  fontWeight: isCompleted ? FontWeight.w600 : FontWeight.normal,
                ),
                decoration: InputDecoration(
                  hintText: 'Weight',
                  hintStyle: TextStyle(
                    color: isCompleted 
                        ? HevyColors.success.withOpacity(0.6)
                        : HevyColors.textSecondary,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(DesignTokens.radiusS),
                    borderSide: BorderSide(
                      color: isCompleted ? HevyColors.success : HevyColors.border,
                      width: isCompleted ? 2 : 1,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(DesignTokens.radiusS),
                    borderSide: BorderSide(
                      color: isCompleted ? HevyColors.success : HevyColors.border,
                      width: isCompleted ? 2 : 1,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(DesignTokens.radiusS),
                    borderSide: BorderSide(
                      color: isCompleted ? HevyColors.success : HevyColors.primary,
                      width: 2,
                    ),
                  ),
                  filled: isCompleted,
                  fillColor: isCompleted 
                      ? HevyColors.success.withOpacity(0.1)
                      : Colors.transparent,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  final weight = double.tryParse(value);
                  widget.onUpdate(widget.set.reps, weight);
                },
              ),
            ),
            const SizedBox(width: DesignTokens.spacingS),
            SizedBox(
              width: 40,
              child: Checkbox(
                value: widget.set.completed,
                onChanged: (_) => widget.onToggleComplete(),
                fillColor: WidgetStateProperty.resolveWith<Color>((Set<WidgetState> states) {
                  if (states.contains(WidgetState.selected)) {
                    return HevyColors.success; // Green instead of blue
                  }
                  return Colors.transparent;
                }),
                checkColor: Colors.white,
                side: BorderSide(
                  color: isCompleted ? HevyColors.success : HevyColors.border,
                  width: 2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Data models (temporary - will be replaced with actual entities)
class WorkoutExercise {
  final String id;
  final String name;
  final List<WorkoutSet> sets;

  WorkoutExercise({
    required this.id,
    required this.name,
    required this.sets,
  });
}

class WorkoutSet {
  int? reps;
  double weight;
  bool completed;

  WorkoutSet({
    this.reps,
    required this.weight,
    required this.completed,
  });
}
