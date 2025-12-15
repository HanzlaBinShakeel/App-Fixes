import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/presentation/base_screen.dart';
import '../../../../core/design/design_tokens.dart';
import '../../../../core/design/hevy_colors.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/exercise.dart';
import '../providers/exercise_providers.dart';

/// Exercise library screen with search and categories (Hevy style)
class ExerciseLibraryScreen extends BaseScreen {
  const ExerciseLibraryScreen({super.key});

  @override
  PreferredSizeWidget? buildAppBar(BuildContext context, WidgetRef ref) {
    return AppBar(
      backgroundColor: HevyColors.background,
      elevation: 0,
      title: const Text(
        'Exercise Library',
        style: TextStyle(
          fontSize: DesignTokens.titleLarge,
          fontWeight: FontWeight.w600,
          color: HevyColors.textPrimary,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.add),
          color: HevyColors.textPrimary,
          onPressed: () {
            context.push('/exercises/create');
          },
          tooltip: 'Create Custom Exercise',
        ),
      ],
    );
  }

  @override
  Widget buildBody(BuildContext context, WidgetRef ref) {
    return _ExerciseLibraryContent(ref: ref);
  }
}

class _ExerciseLibraryContent extends ConsumerStatefulWidget {
  final WidgetRef ref;

  const _ExerciseLibraryContent({required this.ref});

  @override
  ConsumerState<_ExerciseLibraryContent> createState() => _ExerciseLibraryContentState();
}

class _ExerciseLibraryContentState extends ConsumerState<_ExerciseLibraryContent> {
  final _searchController = TextEditingController();
  String? _selectedCategory;
  String? _selectedMuscleGroup;
  String? _selectedEquipment;
  String? _searchTerm;
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _handleSearch(String value) {
    setState(() {
      _searchTerm = value.isEmpty ? null : value;
      _isSearching = value.isNotEmpty;
    });
  }

  void _handleCategorySelect(String? category) {
    setState(() {
      _selectedCategory = category == 'All' ? null : category;
      _searchTerm = null;
      _searchController.clear();
      _isSearching = false;
    });
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _FilterDialog(
        selectedMuscleGroup: _selectedMuscleGroup,
        selectedEquipment: _selectedEquipment,
        onApply: (muscleGroup, equipment) {
          setState(() {
            _selectedMuscleGroup = muscleGroup;
            _selectedEquipment = equipment;
            // Clear search when applying filters
            _searchTerm = null;
            _searchController.clear();
            _isSearching = false;
          });
        },
        onClear: () {
          setState(() {
            _selectedMuscleGroup = null;
            _selectedEquipment = null;
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Search bar
        Padding(
          padding: const EdgeInsets.all(DesignTokens.paddingScreen),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search exercises...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                onPressed: () {
                        _searchController.clear();
                        _handleSearch('');
                      },
                    )
                  : IconButton(
                icon: Stack(
                  children: [
                    const Icon(Icons.filter_list),
                    if (_selectedMuscleGroup != null || _selectedEquipment != null)
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: HevyColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
                onPressed: _showFilterDialog,
                tooltip: 'Filter exercises',
              ),
            ),
            onChanged: _handleSearch,
          ),
        ),

        // Category chips
        SizedBox(
          height: 50,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: DesignTokens.paddingScreen),
            children: [
              _CategoryChip(
                label: 'All',
                isSelected: _selectedCategory == null,
                onSelected: () => _handleCategorySelect('All'),
              ),
              const SizedBox(width: DesignTokens.spacingXS),
              _CategoryChip(
                label: 'Chest',
                isSelected: _selectedCategory == 'CHEST',
                onSelected: () => _handleCategorySelect('CHEST'),
              ),
              const SizedBox(width: DesignTokens.spacingXS),
              _CategoryChip(
                label: 'Back',
                isSelected: _selectedCategory == 'BACK',
                onSelected: () => _handleCategorySelect('BACK'),
              ),
              const SizedBox(width: DesignTokens.spacingXS),
              _CategoryChip(
                label: 'Legs',
                isSelected: _selectedCategory == 'LEGS',
                onSelected: () => _handleCategorySelect('LEGS'),
              ),
              const SizedBox(width: DesignTokens.spacingXS),
              _CategoryChip(
                label: 'Shoulders',
                isSelected: _selectedCategory == 'SHOULDERS',
                onSelected: () => _handleCategorySelect('SHOULDERS'),
              ),
              const SizedBox(width: DesignTokens.spacingXS),
              _CategoryChip(
                label: 'Arms',
                isSelected: _selectedCategory == 'ARMS',
                onSelected: () => _handleCategorySelect('ARMS'),
              ),
              const SizedBox(width: DesignTokens.spacingXS),
              _CategoryChip(
                label: 'Core',
                isSelected: _selectedCategory == 'CORE',
                onSelected: () => _handleCategorySelect('CORE'),
              ),
              const SizedBox(width: DesignTokens.spacingXS),
              _CategoryChip(
                label: 'Cardio',
                isSelected: _selectedCategory == 'CARDIO',
                onSelected: () => _handleCategorySelect('CARDIO'),
              ),
            ],
          ),
        ),

        const Divider(height: 1),

        // Exercise list
        Expanded(
          child: _ExerciseList(
            ref: widget.ref,
            category: _selectedCategory,
            muscleGroup: _selectedMuscleGroup,
            equipment: _selectedEquipment,
            searchTerm: _searchTerm,
            isSearching: _isSearching,
          ),
        ),
      ],
    );
  }
}

/// Category chip widget
class _CategoryChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onSelected;

  const _CategoryChip({
    required this.label,
    this.isSelected = false,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onSelected(),
      selectedColor: HevyColors.primary.withOpacity( 0.2),
      checkmarkColor: HevyColors.primary,
    );
  }
}

/// Exercise list widget
class _ExerciseList extends ConsumerStatefulWidget {
  final WidgetRef ref;
  final String? category;
  final String? muscleGroup;
  final String? equipment;
  final String? searchTerm;
  final bool isSearching;

  const _ExerciseList({
    required this.ref,
    this.category,
    this.muscleGroup,
    this.equipment,
    this.searchTerm,
    this.isSearching = false,
  });

  @override
  ConsumerState<_ExerciseList> createState() => _ExerciseListState();
}

class _ExerciseListState extends ConsumerState<_ExerciseList> {
  List<Exercise> _exercises = [];
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadExercises();
  }

  @override
  void didUpdateWidget(_ExerciseList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.category != widget.category || 
        oldWidget.muscleGroup != widget.muscleGroup ||
        oldWidget.equipment != widget.equipment ||
        oldWidget.searchTerm != widget.searchTerm ||
        oldWidget.isSearching != widget.isSearching) {
      _loadExercises();
    }
  }

  Future<void> _loadExercises() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final repository = widget.ref.read(exerciseRepositoryProvider);
    final result = widget.isSearching && widget.searchTerm != null
        ? await repository.searchExercises(widget.searchTerm!, limit: 50)
        : await repository.getExercises(
            category: widget.category,
            muscleGroup: widget.muscleGroup,
            equipment: widget.equipment,
            limit: 100,
          );

    result.when(
      success: (exercises) {
        setState(() {
          _exercises = exercises;
          _isLoading = false;
        });
      },
      failure: (failure) {
        setState(() {
          _errorMessage = failure.message ?? 'Failed to load exercises';
          _isLoading = false;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_errorMessage != null) {
      return Center(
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
              _errorMessage!,
              style: TextStyle(color: HevyColors.textSecondary),
            ),
            const SizedBox(height: DesignTokens.spacingL),
            ElevatedButton(
              onPressed: _loadExercises,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_exercises.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.fitness_center_outlined,
              size: 48,
              color: HevyColors.textSecondary,
            ),
            const SizedBox(height: DesignTokens.spacingM),
            Text(
              widget.isSearching
                  ? 'No exercises found'
                  : 'No exercises available',
              style: TextStyle(color: HevyColors.textSecondary),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadExercises,
      child: ListView.builder(
      padding: const EdgeInsets.all(DesignTokens.paddingScreen),
      itemCount: _exercises.length,
      itemBuilder: (context, index) {
        final exercise = _exercises[index];
        return _ExerciseCard(
          exercise: exercise,
          onTap: () {
            context.push('/exercises/${exercise.id}');
          },
        );
      },
      ),
    );
  }
}

/// Exercise card widget
class _ExerciseCard extends StatelessWidget {
  final Exercise exercise;
  final VoidCallback onTap;

  const _ExerciseCard({
    required this.exercise,
    required this.onTap,
  });

  Color _getCategoryColor(String? category) {
    if (category == null) return HevyColors.textTertiary;
    switch (category.toUpperCase()) {
      case 'CHEST':
        return HevyColors.categoryChest;
      case 'BACK':
        return HevyColors.categoryBack;
      case 'LEGS':
        return HevyColors.categoryLegs;
      case 'SHOULDERS':
        return HevyColors.categoryShoulders;
      case 'ARMS':
        return HevyColors.categoryArms;
      case 'CORE':
        return HevyColors.categoryCore;
      case 'CARDIO':
        return HevyColors.primary;
      default:
        return HevyColors.textTertiary;
    }
  }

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

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: DesignTokens.spacingM),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(DesignTokens.radiusL),
        child: Padding(
          padding: const EdgeInsets.all(DesignTokens.paddingScreen),
          child: Row(
            children: [
              // Category indicator
              Container(
                width: 4,
                height: 50,
                decoration: BoxDecoration(
                  color: _getCategoryColor(exercise.category),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: DesignTokens.spacingM),
              // Exercise info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercise.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    if (exercise.description != null) ...[
                      const SizedBox(height: DesignTokens.spacingXXS),
                      Text(
                        exercise.description!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: HevyColors.textSecondary,
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: DesignTokens.spacingXXS),
                    Row(
                      children: [
                        if (exercise.primaryMuscleGroup != null) ...[
                        const Icon(
                          Icons.fitness_center,
                            size: DesignTokens.iconSmall,
                          color: HevyColors.textSecondary,
                        ),
                        const SizedBox(width: DesignTokens.spacingXXS),
                        Text(
                            exercise.primaryMuscleGroup!,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        ],
                        if (exercise.equipmentRequired != null) ...[
                        const SizedBox(width: DesignTokens.spacingS),
                        const Icon(
                          Icons.sports_gymnastics,
                            size: DesignTokens.iconSmall,
                          color: HevyColors.textSecondary,
                        ),
                        const SizedBox(width: DesignTokens.spacingXXS),
                        Text(
                            _formatEquipment(exercise.equipmentRequired),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              // Arrow
              const Icon(
                Icons.chevron_right,
                color: HevyColors.textTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Filter dialog widget
class _FilterDialog extends StatefulWidget {
  final String? selectedMuscleGroup;
  final String? selectedEquipment;
  final Function(String?, String?) onApply;
  final VoidCallback onClear;

  const _FilterDialog({
    required this.selectedMuscleGroup,
    required this.selectedEquipment,
    required this.onApply,
    required this.onClear,
  });

  @override
  State<_FilterDialog> createState() => _FilterDialogState();
}

class _FilterDialogState extends State<_FilterDialog> {
  late String? _selectedMuscleGroup;
  late String? _selectedEquipment;

  @override
  void initState() {
    super.initState();
    _selectedMuscleGroup = widget.selectedMuscleGroup;
    _selectedEquipment = widget.selectedEquipment;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: BoxDecoration(
        color: HevyColors.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(DesignTokens.radiusXL),
        ),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: HevyColors.textSecondary.withOpacity(0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: DesignTokens.paddingScreen,
              vertical: DesignTokens.spacingM,
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Filter Exercises',
                    style: TextStyle(
                      fontSize: DesignTokens.titleLarge,
                      fontWeight: FontWeight.w600,
                      color: HevyColors.textPrimary,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _selectedMuscleGroup = null;
                      _selectedEquipment = null;
                    });
                    widget.onClear();
                    Navigator.pop(context);
                  },
                  child: const Text('Clear'),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: HevyColors.textSecondary),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(color: HevyColors.border),
          // Filter options
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(DesignTokens.paddingScreen),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Muscle Group filter
                  const Text(
                    'Muscle Group',
                    style: TextStyle(
                      fontSize: DesignTokens.titleMedium,
                      fontWeight: FontWeight.w600,
                      color: HevyColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: DesignTokens.spacingM),
                  Wrap(
                    spacing: DesignTokens.spacingS,
                    runSpacing: DesignTokens.spacingS,
                    children: [
                      'Chest',
                      'Back',
                      'Legs',
                      'Shoulders',
                      'Arms',
                      'Core',
                      'Full Body',
                      'Cardio',
                    ].map((muscle) {
                      // Backend uses ILIKE, so we can use display names directly
                      final isSelected = _selectedMuscleGroup == muscle;
                      return FilterChip(
                        label: Text(muscle),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            _selectedMuscleGroup = selected ? muscle : null;
                          });
                        },
                        selectedColor: HevyColors.primary.withOpacity( 0.2),
                        checkmarkColor: HevyColors.primary,
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: DesignTokens.spacingXL),
                  // Equipment filter
                  const Text(
                    'Equipment',
                    style: TextStyle(
                      fontSize: DesignTokens.titleMedium,
                      fontWeight: FontWeight.w600,
                      color: HevyColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: DesignTokens.spacingM),
                  Wrap(
                    spacing: DesignTokens.spacingS,
                    runSpacing: DesignTokens.spacingS,
                    children: [
                      MapEntry('None', 'BODYWEIGHT'),
                      MapEntry('Barbell', 'BARBELL'),
                      MapEntry('Dumbbell', 'DUMBBELL'),
                      MapEntry('Machine', 'MACHINE'),
                      MapEntry('Cable', 'CABLE'),
                      MapEntry('Kettlebell', 'KETTLEBELL'),
                      MapEntry('Band', 'RESISTANCE_BAND'),
                      MapEntry('Other', 'OTHER'),
                    ].map((entry) {
                      final displayName = entry.key;
                      final enumValue = entry.value;
                      final isSelected = _selectedEquipment == enumValue;
                      return FilterChip(
                        label: Text(displayName),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            _selectedEquipment = selected ? enumValue : null;
                          });
                        },
                        selectedColor: HevyColors.primary.withOpacity( 0.2),
                        checkmarkColor: HevyColors.primary,
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          // Apply button
          Padding(
            padding: const EdgeInsets.all(DesignTokens.paddingScreen),
            child: ElevatedButton(
              onPressed: () {
                widget.onApply(_selectedMuscleGroup, _selectedEquipment);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  vertical: DesignTokens.paddingButtonVertical,
                ),
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('Apply Filters'),
            ),
          ),
        ],
      ),
    );
  }
}
