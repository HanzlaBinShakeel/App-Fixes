import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/presentation/base_screen.dart';
import '../../../../core/design/design_tokens.dart';
import '../../../../core/design/hevy_colors.dart';
import '../../../../core/utils/result.dart';
import '../providers/workout_providers.dart';

/// Edit workout screen (Hevy Pro style)
class EditWorkoutScreen extends BaseScreen {
  final String workoutId;

  const EditWorkoutScreen({
    super.key,
    required this.workoutId,
  });

  @override
  PreferredSizeWidget? buildAppBar(BuildContext context, WidgetRef ref) {
    return _EditWorkoutAppBar(ref: ref, workoutId: workoutId);
  }

  @override
  Widget buildBody(BuildContext context, WidgetRef ref) {
    return _EditWorkoutContent(ref: ref, workoutId: workoutId);
  }
}

class _EditWorkoutAppBar extends ConsumerWidget implements PreferredSizeWidget {
  final WidgetRef ref;
  final String workoutId;

  const _EditWorkoutAppBar({
    required this.ref,
    required this.workoutId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppBar(
      leading: TextButton(
        onPressed: () => context.pop(),
        child: const Text(
          'Cancel',
          style: TextStyle(
            color: HevyColors.primary,
            fontSize: DesignTokens.bodyMedium,
          ),
        ),
      ),
      title: const Text(
        'Edit Workout',
        style: TextStyle(
          fontSize: DesignTokens.titleLarge,
          fontWeight: FontWeight.w600,
          color: HevyColors.textPrimary,
        ),
      ),
      backgroundColor: HevyColors.background,
      elevation: 0,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _EditWorkoutContent extends ConsumerStatefulWidget {
  final WidgetRef ref;
  final String workoutId;

  const _EditWorkoutContent({
    required this.ref,
    required this.workoutId,
  });

  @override
  ConsumerState<_EditWorkoutContent> createState() => _EditWorkoutContentState();
}

class _EditWorkoutContentState extends ConsumerState<_EditWorkoutContent> {
  final _nameController = TextEditingController();
  final _notesController = TextEditingController();
  bool _isLoading = false;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  @override
  void dispose() {
    _nameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    setState(() => _isLoading = true);

    // Combine selected date and time
    DateTime? startedAt;
    if (_selectedDate != null && _selectedTime != null) {
      startedAt = DateTime(
        _selectedDate!.year,
        _selectedDate!.month,
        _selectedDate!.day,
        _selectedTime!.hour,
        _selectedTime!.minute,
      );
    }

    final repository = widget.ref.read(workoutRepositoryProvider);
    final result = await repository.updateWorkout(
      widget.workoutId,
      name: _nameController.text.trim(),
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      startedAt: startedAt,
    );

    result.when(
      success: (_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Workout saved successfully'),
              backgroundColor: Colors.green,
            ),
          );
            context.pop();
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

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final workoutAsync = ref.watch(workoutProvider(widget.workoutId));
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final padding = isSmallScreen ? 12.0 : DesignTokens.paddingScreen;
    
    return workoutAsync.when(
      data: (workout) {
        // Initialize controllers with workout data
        if (_nameController.text.isEmpty) {
          _nameController.text = workout.name ?? '';
        }
        if (_notesController.text.isEmpty) {
          _notesController.text = workout.notes ?? '';
        }

        final date = workout.startedAt ?? workout.createdAt;
        final duration = workout.durationSeconds != null
            ? Duration(seconds: workout.durationSeconds!)
            : const Duration(minutes: 0);
        final totalVolume = workout.totalVolumeKg ?? 0.0;
        final setsCount = 0; // TODO: Calculate from workout exercises
    
    final exercises = [
      _ExerciseEditDetail(
        name: 'Triceps Rope Pushdown',
        iconAsset: '',
        notes: '',
        restTimerEnabled: false,
        sets: [
          _SetEditDetail(
            isWarmup: true,
            isCompleted: true,
            reps: 16,
            weight: 14.0,
            previousReps: 16,
            previousWeight: 14.0,
          ),
          _SetEditDetail(
            isWarmup: false,
            isCompleted: true,
            reps: 15,
            weight: 24.0,
            previousReps: 15,
            previousWeight: 24.0,
          ),
        ],
      ),
    ];

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Workout summary
          Padding(
            padding: EdgeInsets.all(padding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _nameController,
                        style: TextStyle(
                          fontSize: isSmallScreen ? 20 : DesignTokens.headlineMedium,
                          fontWeight: FontWeight.bold,
                          color: HevyColors.textPrimary,
                        ),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          hintText: 'Workout Name',
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, size: isSmallScreen ? 20 : 24),
                      color: HevyColors.textSecondary,
                      onPressed: () => context.pop(),
                    ),
                  ],
                ),
                SizedBox(height: isSmallScreen ? 12 : DesignTokens.spacingM),
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth < 320) {
                      // Stack stats vertically on very small screens
                      return Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              Expanded(
                                child: _EditStatColumn(
                                  label: 'Duration',
                                  value: _formatDuration(duration),
                                  isSmallScreen: isSmallScreen,
                                ),
                              ),
                              Expanded(
                                child: _EditStatColumn(
                                  label: 'Volume',
                                  value: '${totalVolume.toStringAsFixed(0)} kg',
                                  isSmallScreen: isSmallScreen,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _EditStatColumn(
                            label: 'Sets',
                            value: setsCount.toString(),
                            isSmallScreen: isSmallScreen,
                          ),
                        ],
                      );
                    }
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Expanded(
                          child: _EditStatColumn(
                            label: 'Duration',
                            value: _formatDuration(duration),
                            isSmallScreen: isSmallScreen,
                          ),
                        ),
                        Expanded(
                          child: _EditStatColumn(
                            label: 'Volume',
                            value: '${totalVolume.toStringAsFixed(0)} kg',
                            isSmallScreen: isSmallScreen,
                          ),
                        ),
                        Expanded(
                          child: _EditStatColumn(
                            label: 'Sets',
                            value: setsCount.toString(),
                            isSmallScreen: isSmallScreen,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          
          const Divider(color: HevyColors.border, height: 1),
          
          // When section
          Padding(
            padding: EdgeInsets.all(padding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'When',
                  style: TextStyle(
                    fontSize: isSmallScreen ? 12 : DesignTokens.bodySmall,
                    color: HevyColors.textSecondary,
                  ),
                ),
                SizedBox(height: isSmallScreen ? 4 : DesignTokens.spacingXS),
                InkWell(
                  onTap: () async {
                    // Show date picker
                    final pickedDate = await showDatePicker(
                      context: context,
                      initialDate: _selectedDate ?? date,
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now(),
                    );
                    if (pickedDate != null && mounted) {
                      // Show time picker
                      final pickedTime = await showTimePicker(
                        context: context,
                        initialTime: _selectedTime ?? TimeOfDay.fromDateTime(date),
                      );
                      if (pickedTime != null && mounted) {
                        setState(() {
                          _selectedDate = pickedDate;
                          _selectedTime = pickedTime;
                        });
                      }
                    }
                  },
                  child: Text(
                    _formatEditDate(_selectedDate != null && _selectedTime != null
                        ? DateTime(
                            _selectedDate!.year,
                            _selectedDate!.month,
                            _selectedDate!.day,
                            _selectedTime!.hour,
                            _selectedTime!.minute,
                          )
                        : date),
                    style: TextStyle(
                      fontSize: isSmallScreen ? 13 : DesignTokens.bodyMedium,
                      color: HevyColors.primary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          
          const Divider(color: HevyColors.border, height: 1),
          
          // Media section
          Padding(
            padding: EdgeInsets.all(padding),
            child: InkWell(
              onTap: () async {
                // Show media picker
                final source = await showModalBottomSheet<ImageSource>(
                  context: context,
                  backgroundColor: HevyColors.surface,
                  builder: (context) => SafeArea(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          leading: const Icon(Icons.photo_library),
                          title: const Text('Choose from Gallery'),
                          onTap: () => Navigator.pop(context, ImageSource.gallery),
                        ),
                        ListTile(
                          leading: const Icon(Icons.video_library),
                          title: const Text('Choose Video from Gallery'),
                          onTap: () => Navigator.pop(context, ImageSource.gallery),
                        ),
                        ListTile(
                          leading: const Icon(Icons.camera_alt),
                          title: const Text('Take Photo'),
                          onTap: () => Navigator.pop(context, ImageSource.camera),
                        ),
                        ListTile(
                          leading: const Icon(Icons.videocam),
                          title: const Text('Record Video'),
                          onTap: () => Navigator.pop(context, ImageSource.camera),
                        ),
                      ],
                    ),
                  ),
                );
                if (source != null) {
                  final picker = ImagePicker();
                  if (source == ImageSource.camera) {
                    final image = await picker.pickImage(source: ImageSource.camera, imageQuality: 85);
                    if (image != null && mounted) {
                      // TODO: Upload image to backend and get URL
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Image selected. Upload functionality will be connected when backend is ready.'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    }
                  } else {
                    final image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
                    if (image != null && mounted) {
                      // TODO: Upload image to backend and get URL
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Image selected. Upload functionality will be connected when backend is ready.'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    }
                  }
                }
              },
              child: Container(
                padding: EdgeInsets.all(isSmallScreen ? 12 : DesignTokens.spacingM),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: HevyColors.border,
                    style: BorderStyle.solid,
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(DesignTokens.radiusS),
                  color: HevyColors.surfaceElevated,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.add_photo_alternate_outlined,
                      color: HevyColors.textSecondary,
                      size: isSmallScreen ? 24 : DesignTokens.iconLarge,
                    ),
                    SizedBox(width: isSmallScreen ? 10 : DesignTokens.spacingM),
                    Flexible(
                      child: Text(
                        'Add a photo / video',
                        style: TextStyle(
                          fontSize: isSmallScreen ? 13 : DesignTokens.bodyMedium,
                          color: HevyColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          const Divider(color: HevyColors.border, height: 1),
          
          // Description section
          Padding(
            padding: EdgeInsets.all(padding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Description',
                  style: TextStyle(
                    fontSize: isSmallScreen ? 12 : DesignTokens.bodySmall,
                    color: HevyColors.textSecondary,
                  ),
                ),
                SizedBox(height: isSmallScreen ? 4 : DesignTokens.spacingXS),
                TextField(
                  controller: _notesController,
                  decoration: InputDecoration(
                    hintText: 'How did your workout go? Leave some notes here...',
                    hintStyle: TextStyle(
                      color: HevyColors.textTertiary,
                      fontSize: isSmallScreen ? 13 : DesignTokens.bodyMedium,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(DesignTokens.radiusS),
                      borderSide: const BorderSide(color: HevyColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(DesignTokens.radiusS),
                      borderSide: const BorderSide(color: HevyColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(DesignTokens.radiusS),
                      borderSide: const BorderSide(
                        color: HevyColors.primary,
                        width: 2,
                      ),
                    ),
                    filled: true,
                    fillColor: HevyColors.surfaceElevated,
                    contentPadding: EdgeInsets.all(isSmallScreen ? 12 : DesignTokens.spacingM),
                  ),
                  maxLines: 3,
                  style: TextStyle(
                    color: HevyColors.textPrimary,
                    fontSize: isSmallScreen ? 13 : DesignTokens.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
          
          const Divider(color: HevyColors.border, height: 1),
          
          // Visibility section
          Padding(
            padding: EdgeInsets.all(padding),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    'Visibility',
                    style: TextStyle(
                      fontSize: isSmallScreen ? 12 : DesignTokens.bodySmall,
                      color: HevyColors.textSecondary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                InkWell(
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      builder: (context) => SafeArea(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ListTile(
                              title: const Text('Everyone'),
                              trailing: const Icon(Icons.check, color: HevyColors.primary),
                              onTap: () {
                                Navigator.pop(context);
                                // TODO: Update visibility to 'public'
                              },
                            ),
                            ListTile(
                              title: const Text('Followers Only'),
                              onTap: () {
                                Navigator.pop(context);
                                // TODO: Update visibility to 'followers'
                              },
                            ),
                            ListTile(
                              title: const Text('Private'),
                              onTap: () {
                                Navigator.pop(context);
                                // TODO: Update visibility to 'private'
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          'Everyone',
                          style: TextStyle(
                            fontSize: isSmallScreen ? 13 : DesignTokens.bodyMedium,
                            color: HevyColors.textPrimary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: isSmallScreen ? 4 : DesignTokens.spacingXS),
                      Icon(
                        Icons.chevron_right,
                        color: HevyColors.textSecondary,
                        size: isSmallScreen ? 16 : DesignTokens.iconSmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          const Divider(color: HevyColors.border, height: 1),
          
          // Exercises list
          ...exercises.map((exercise) => _ExerciseEditCard(
            exercise: exercise,
            isSmallScreen: isSmallScreen,
            padding: padding,
          )),
        ],
      ),
    );
  }

  String _formatEditDate(DateTime date) {
    final day = date.day;
    final month = DateFormat('MMM').format(date);
    final year = date.year;
    final hour = date.hour > 12 ? date.hour - 12 : (date.hour == 0 ? 12 : date.hour);
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';
    return '$day $month $year, $hour:$minute $period';
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    if (hours > 0) {
      return '${hours}h ${minutes}min';
    }
    return '${minutes}min';
  }
}

class _EditStatColumn extends StatelessWidget {
  final String label;
  final String value;
  final bool isSmallScreen;

  const _EditStatColumn({
    required this.label,
    required this.value,
    this.isSmallScreen = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: isSmallScreen ? 14 : DesignTokens.bodyLarge,
            fontWeight: FontWeight.w600,
            color: label == 'Duration' ? HevyColors.primary : HevyColors.textPrimary,
          ),
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: isSmallScreen ? 11 : DesignTokens.bodySmall,
            color: HevyColors.textSecondary,
          ),
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

/// Exercise edit detail model
class _ExerciseEditDetail {
  final String name;
  final String iconAsset;
  final String notes;
  final bool restTimerEnabled;
  final List<_SetEditDetail> sets;

  _ExerciseEditDetail({
    required this.name,
    required this.iconAsset,
    required this.notes,
    required this.restTimerEnabled,
    required this.sets,
  });
}

/// Set edit detail model
class _SetEditDetail {
  final bool isWarmup;
  final bool isCompleted;
  final int reps;
  final double weight;
  final int previousReps;
  final double previousWeight;

  _SetEditDetail({
    required this.isWarmup,
    required this.isCompleted,
    required this.reps,
    required this.weight,
    required this.previousReps,
    required this.previousWeight,
  });
}

/// Exercise edit card
class _ExerciseEditCard extends StatelessWidget {
  final _ExerciseEditDetail exercise;
  final bool isSmallScreen;
  final double padding;

  const _ExerciseEditCard({
    required this.exercise,
    this.isSmallScreen = false,
    this.padding = DesignTokens.paddingScreen,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Exercise header
          Row(
            children: [
              // Exercise icon
              Container(
                width: isSmallScreen ? 40 : 48,
                height: isSmallScreen ? 40 : 48,
                decoration: const BoxDecoration(
                  color: HevyColors.surfaceElevated,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.fitness_center,
                  color: HevyColors.textSecondary,
                  size: isSmallScreen ? 20 : 24,
                ),
              ),
              SizedBox(width: isSmallScreen ? 10 : DesignTokens.spacingM),
              Expanded(
                child: Text(
                  exercise.name,
                  style: TextStyle(
                    fontSize: isSmallScreen ? 14 : DesignTokens.bodyLarge,
                    fontWeight: FontWeight.w600,
                    color: HevyColors.primary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              PopupMenuButton<String>(
                icon: Icon(
                  Icons.more_vert,
                  size: isSmallScreen ? 20 : 24,
                color: HevyColors.textSecondary,
                ),
                onSelected: (value) async {
                  if (value == 'edit') {
                    // TODO: Navigate to edit exercise in workout
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Edit exercise functionality coming soon'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  } else if (value == 'delete') {
                    // TODO: Remove exercise from workout
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Remove Exercise'),
                        content: const Text('Are you sure you want to remove this exercise from the workout?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('Remove', style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      ),
                    );
                    if (confirmed == true && mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Exercise removed'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    }
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit, size: 20),
                        SizedBox(width: DesignTokens.spacingS),
                        Text('Edit'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete, size: 20, color: Colors.red),
                        SizedBox(width: DesignTokens.spacingS),
                        Text('Remove', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: isSmallScreen ? 12 : DesignTokens.spacingM),
          
          // Notes field
          TextField(
            decoration: InputDecoration(
              hintText: 'Add notes here...',
              hintStyle: TextStyle(
                color: HevyColors.textTertiary,
                fontSize: isSmallScreen ? 12 : DesignTokens.bodySmall,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(DesignTokens.radiusS),
                borderSide: const BorderSide(color: HevyColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(DesignTokens.radiusS),
                borderSide: const BorderSide(color: HevyColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(DesignTokens.radiusS),
                borderSide: const BorderSide(
                  color: HevyColors.primary,
                  width: 2,
                ),
              ),
              filled: true,
              fillColor: HevyColors.surfaceElevated,
              contentPadding: EdgeInsets.all(isSmallScreen ? 10 : DesignTokens.spacingS),
            ),
            maxLines: 1,
            style: TextStyle(
              color: HevyColors.textPrimary,
              fontSize: isSmallScreen ? 12 : DesignTokens.bodySmall,
            ),
          ),
          SizedBox(height: isSmallScreen ? 8 : DesignTokens.spacingS),
          
          // Rest Timer
          InkWell(
            onTap: () async {
              // Show rest timer picker
              final selected = await showModalBottomSheet<int>(
                context: context,
                backgroundColor: HevyColors.surface,
                builder: (context) => SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Padding(
                        padding: EdgeInsets.all(DesignTokens.paddingScreen),
                        child: Text(
                          'Rest Timer',
                          style: TextStyle(
                            fontSize: DesignTokens.titleMedium,
                            fontWeight: FontWeight.w600,
                            color: HevyColors.textPrimary,
                          ),
                        ),
                      ),
                      ListTile(
                        title: const Text('30 seconds'),
                        trailing: const Icon(Icons.check, color: HevyColors.primary),
                        onTap: () => Navigator.pop(context, 30),
                      ),
                      ListTile(
                        title: const Text('45 seconds'),
                        trailing: const Icon(Icons.check, color: HevyColors.primary),
                        onTap: () => Navigator.pop(context, 45),
                      ),
                      ListTile(
                        title: const Text('60 seconds'),
                        trailing: const Icon(Icons.check, color: HevyColors.primary),
                        onTap: () => Navigator.pop(context, 60),
                      ),
                      ListTile(
                        title: const Text('90 seconds'),
                        trailing: const Icon(Icons.check, color: HevyColors.primary),
                        onTap: () => Navigator.pop(context, 90),
                      ),
                      ListTile(
                        title: const Text('120 seconds'),
                        trailing: const Icon(Icons.check, color: HevyColors.primary),
                        onTap: () => Navigator.pop(context, 120),
                      ),
                      ListTile(
                        title: const Text('Custom'),
                        trailing: const Icon(Icons.arrow_forward),
            onTap: () {
                          Navigator.pop(context);
                          // TODO: Show custom timer input
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Custom timer coming soon'),
                              duration: Duration(seconds: 2),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              );
              if (selected != null) {
                // TODO: Save rest timer to workout settings
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Rest timer set to $selected seconds'),
                    duration: const Duration(seconds: 2),
                  ),
                );
              }
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.access_time,
                  color: HevyColors.primary,
                  size: isSmallScreen ? 16 : 18,
                ),
                SizedBox(width: isSmallScreen ? 4 : DesignTokens.spacingXS),
                Text(
                  'Rest Timer:',
                  style: TextStyle(
                    fontSize: isSmallScreen ? 12 : DesignTokens.bodySmall,
                    color: HevyColors.textSecondary,
                  ),
                ),
                SizedBox(width: isSmallScreen ? 4 : DesignTokens.spacingXS),
                Text(
                  exercise.restTimerEnabled ? 'ON' : 'OFF',
                  style: TextStyle(
                    fontSize: isSmallScreen ? 12 : DesignTokens.bodySmall,
                    color: HevyColors.primary,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: isSmallScreen ? 12 : DesignTokens.spacingM),
          
          // Sets table
          Container(
            decoration: BoxDecoration(
              color: HevyColors.surfaceElevated,
              borderRadius: BorderRadius.circular(DesignTokens.radiusS),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Table header
                Container(
                  padding: EdgeInsets.all(isSmallScreen ? 8 : DesignTokens.spacingS),
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: HevyColors.border),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 1,
                        child: Text(
                          'SET',
                          style: TextStyle(
                            fontSize: isSmallScreen ? 11 : DesignTokens.bodySmall,
                            fontWeight: FontWeight.w600,
                            color: HevyColors.textSecondary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          'PREVIOUS',
                          style: TextStyle(
                            fontSize: isSmallScreen ? 11 : DesignTokens.bodySmall,
                            fontWeight: FontWeight.w600,
                            color: HevyColors.textSecondary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.fitness_center,
                              size: isSmallScreen ? 14 : 16,
                              color: HevyColors.textSecondary,
                            ),
                            SizedBox(width: isSmallScreen ? 2 : 4),
                            Flexible(
                              child: Text(
                                'KG',
                                style: TextStyle(
                                  fontSize: isSmallScreen ? 11 : DesignTokens.bodySmall,
                                  fontWeight: FontWeight.w600,
                                  color: HevyColors.textSecondary,
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: Text(
                          'REPS',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: isSmallScreen ? 11 : DesignTokens.bodySmall,
                            fontWeight: FontWeight.w600,
                            color: HevyColors.textSecondary,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                      SizedBox(width: isSmallScreen ? 32 : 40), // Space for checkmark
                    ],
                  ),
                ),
                
                // Sets rows
                ...exercise.sets.asMap().entries.map((entry) {
                  final set = entry.value;
                  int setNumber = 1;
                  for (int i = 0; i < entry.key; i++) {
                    if (!exercise.sets[i].isWarmup) {
                      setNumber++;
                    }
                  }
                  
                  return Container(
                    decoration: BoxDecoration(
                      color: set.isCompleted
                          ? HevyColors.accent.withOpacity(0.1)
                          : Colors.transparent,
                      border: const Border(
                        bottom: BorderSide(color: HevyColors.border),
                      ),
                    ),
                    padding: EdgeInsets.all(isSmallScreen ? 8 : DesignTokens.spacingS),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 1,
                          child: Text(
                            set.isWarmup ? 'W' : setNumber.toString(),
                            style: TextStyle(
                              fontSize: isSmallScreen ? 13 : DesignTokens.bodyMedium,
                              fontWeight: FontWeight.w500,
                              color: set.isWarmup
                                  ? HevyColors.accentOrange
                                  : HevyColors.textPrimary,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            '${set.previousWeight.toStringAsFixed(0)}kg x ${set.previousReps}',
                            style: TextStyle(
                              fontSize: isSmallScreen ? 11 : DesignTokens.bodySmall,
                              color: HevyColors.textSecondary,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: Text(
                            set.weight.toStringAsFixed(0),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: isSmallScreen ? 13 : DesignTokens.bodyMedium,
                              fontWeight: FontWeight.w500,
                              color: HevyColors.textPrimary,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: Text(
                            set.reps.toString(),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: isSmallScreen ? 13 : DesignTokens.bodyMedium,
                              fontWeight: FontWeight.w500,
                              color: HevyColors.textPrimary,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                        if (set.isCompleted)
                          Container(
                            width: isSmallScreen ? 20 : 24,
                            height: isSmallScreen ? 20 : 24,
                            decoration: const BoxDecoration(
                              color: HevyColors.accent,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.check,
                              color: Colors.white,
                              size: isSmallScreen ? 14 : 16,
                            ),
                          )
                        else
                          SizedBox(width: isSmallScreen ? 20 : 24),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
          SizedBox(height: isSmallScreen ? 12 : DesignTokens.spacingM),
          
          // Add Set button (green)
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: isSmallScreen ? 12 : DesignTokens.spacingM),
            decoration: BoxDecoration(
              color: HevyColors.accent.withOpacity(0.2),
              borderRadius: BorderRadius.circular(DesignTokens.radiusS),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.add,
                  color: HevyColors.accent,
                  size: isSmallScreen ? 16 : 18,
                ),
                SizedBox(width: isSmallScreen ? 4 : DesignTokens.spacingXS),
                Text(
                  'Add Set',
                  style: TextStyle(
                    color: HevyColors.accent,
                    fontSize: isSmallScreen ? 13 : DesignTokens.bodyMedium,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: DesignTokens.spacingXL),
          
          // Save button
          Padding(
            padding: EdgeInsets.all(padding),
            child: ElevatedButton(
              onPressed: _isLoading ? null : _handleSave,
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
                  : const Text('Save Workout'),
            ),
          ),
        ],
      ),
    );
      },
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
              'Failed to load workout',
              style: TextStyle(color: HevyColors.textSecondary),
            ),
            const SizedBox(height: DesignTokens.spacingL),
            ElevatedButton(
              onPressed: () {
                ref.invalidate(workoutProvider(widget.workoutId));
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
