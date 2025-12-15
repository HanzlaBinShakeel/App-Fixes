import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/presentation/base_screen.dart';
import '../../../../core/design/design_tokens.dart';
import '../../../../core/design/hevy_colors.dart';
import '../../../../core/utils/result.dart';
import '../providers/exercise_providers.dart';

/// Create custom exercise screen (Hevy style)
class CreateExerciseScreen extends BaseScreen {
  const CreateExerciseScreen({super.key});

  @override
  PreferredSizeWidget? buildAppBar(BuildContext context, WidgetRef ref) {
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => context.pop(),
      ),
      title: const Text('Create Exercise'),
      titleTextStyle: const TextStyle(
        fontSize: DesignTokens.titleLarge,
        fontWeight: FontWeight.w600,
        color: HevyColors.textPrimary,
      ),
      backgroundColor: HevyColors.background,
      elevation: 0,
    );
  }

  @override
  Widget buildBody(BuildContext context, WidgetRef ref) {
    return _CreateExerciseContent(ref: ref);
  }
}

class _CreateExerciseContent extends ConsumerStatefulWidget {
  final WidgetRef ref;

  const _CreateExerciseContent({required this.ref});

  @override
  ConsumerState<_CreateExerciseContent> createState() => _CreateExerciseContentState();
}

class _CreateExerciseContentState extends ConsumerState<_CreateExerciseContent> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  String? _selectedEquipment;
  String? _selectedPrimaryMuscle;
  List<String> _selectedSecondaryMuscles = [];
  String? _selectedExerciseType;
  String? _imageUrl;
  String? _videoUrl;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedEquipment == null || _selectedPrimaryMuscle == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select equipment and primary muscle group'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final repository = widget.ref.read(exerciseRepositoryProvider);
    
    // Determine category from primary muscle group
    String category = _getCategoryFromMuscleGroup(_selectedPrimaryMuscle!);
    
    final result = await repository.createExercise(
      name: _nameController.text.trim(),
      category: category,
      primaryMuscleGroup: _selectedPrimaryMuscle!,
      secondaryMuscleGroups: _selectedSecondaryMuscles.isNotEmpty ? _selectedSecondaryMuscles : null,
      equipmentRequired: _selectedEquipment!,
      exerciseType: _selectedExerciseType,
      imageUrl: _imageUrl,
      videoUrl: _videoUrl,
    );

    setState(() => _isLoading = false);

    result.when(
      success: (exercise) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Exercise created successfully'),
              backgroundColor: Colors.green,
            ),
          );
          context.pop(exercise);
        }
      },
      failure: (failure) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(failure.message ?? 'Failed to create exercise'),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
    );
  }

  String _getCategoryFromMuscleGroup(String muscleGroup) {
    final lower = muscleGroup.toLowerCase();
    if (lower.contains('chest') || lower.contains('pec')) return 'CHEST';
    if (lower.contains('back') || lower.contains('lat') || lower.contains('rhomboid') || lower.contains('trap')) return 'BACK';
    if (lower.contains('leg') || lower.contains('quad') || lower.contains('hamstring') || lower.contains('calf') || lower.contains('glute')) return 'LEGS';
    if (lower.contains('shoulder') || lower.contains('delt')) return 'SHOULDERS';
    if (lower.contains('bicep') || lower.contains('tricep') || lower.contains('forearm')) return 'ARMS';
    if (lower.contains('core') || lower.contains('ab') || lower.contains('oblique')) return 'CORE';
    return 'OTHER';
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
          // Add Asset section
          Center(
            child: Column(
              children: [
                GestureDetector(
                  onTap: () {
                    _showAddAssetModal(context);
                  },
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: HevyColors.border,
                        width: 2,
                      ),
                      color: HevyColors.surfaceElevated,
                    ),
                      child: _imageUrl != null || _videoUrl != null
                          ? const Icon(
                              Icons.check_circle,
                              size: 48,
                              color: HevyColors.primary,
                            )
                          : const Icon(
                      Icons.camera_alt_outlined,
                      size: 48,
                      color: HevyColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: DesignTokens.spacingS),
                GestureDetector(
                  onTap: () {
                    _showAddAssetModal(context);
                  },
                  child: const Text(
                    'Add Asset',
                    style: TextStyle(
                      color: HevyColors.primary,
                      fontSize: DesignTokens.bodyMedium,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: DesignTokens.spacingXL),

          // Exercise Name
          const Text(
            'Exercise Name',
            style: TextStyle(
              fontSize: DesignTokens.bodySmall,
              color: HevyColors.textSecondary,
            ),
          ),
          const SizedBox(height: DesignTokens.spacingXS),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
              hintText: 'Enter exercise name',
              hintStyle: TextStyle(color: HevyColors.textTertiary),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: HevyColors.border),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: HevyColors.primary),
              ),
            ),
              style: const TextStyle(color: HevyColors.textPrimary),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter exercise name';
                }
                return null;
              },
          ),

          const SizedBox(height: DesignTokens.spacingXL),

          // Equipment
          const Text(
            'Equipment',
            style: TextStyle(
              fontSize: DesignTokens.bodySmall,
              color: HevyColors.textSecondary,
            ),
          ),
          const SizedBox(height: DesignTokens.spacingXS),
          InkWell(
            onTap: () async {
              final result = await context.push('/exercises/select-equipment');
                if (result != null && mounted) {
                  setState(() {
                    _selectedEquipment = result as String;
                  });
              }
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                    _selectedEquipment ?? 'Select',
                  style: TextStyle(
                      color: _selectedEquipment != null ? HevyColors.primary : HevyColors.textSecondary,
                    fontSize: DesignTokens.bodyLarge,
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  color: HevyColors.textSecondary,
                ),
              ],
            ),
          ),
          const Divider(color: HevyColors.border, height: 32),

          // Primary Muscle Group
          const Text(
            'Primary Muscle Group',
            style: TextStyle(
              fontSize: DesignTokens.bodySmall,
              color: HevyColors.textSecondary,
            ),
          ),
          const SizedBox(height: DesignTokens.spacingXS),
          InkWell(
            onTap: () async {
              final result = await context.push('/exercises/select-muscle');
                if (result != null && mounted) {
                  setState(() {
                    _selectedPrimaryMuscle = result as String;
                  });
              }
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                    _selectedPrimaryMuscle ?? 'Select',
                  style: TextStyle(
                      color: _selectedPrimaryMuscle != null ? HevyColors.primary : HevyColors.textSecondary,
                    fontSize: DesignTokens.bodyLarge,
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  color: HevyColors.textSecondary,
                ),
              ],
            ),
          ),
          const Divider(color: HevyColors.border, height: 32),

          // Other Muscles
          const Text(
            'Other Muscles',
            style: TextStyle(
              fontSize: DesignTokens.bodySmall,
              color: HevyColors.textSecondary,
            ),
          ),
          const SizedBox(height: DesignTokens.spacingXS),
          InkWell(
            onTap: () async {
                final result = await context.push('/exercises/select-secondary-muscles');
                if (result != null && mounted) {
                  setState(() {
                    _selectedSecondaryMuscles = result is List<String> ? result : [result as String];
                  });
                }
              },
              child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                    _selectedSecondaryMuscles.isEmpty
                        ? 'Select (optional)'
                        : _selectedSecondaryMuscles.join(', '),
                  style: TextStyle(
                      color: _selectedSecondaryMuscles.isNotEmpty ? HevyColors.primary : HevyColors.textSecondary,
                    fontSize: DesignTokens.bodyLarge,
                  ),
                ),
                  const Icon(
                  Icons.chevron_right,
                  color: HevyColors.textSecondary,
                ),
              ],
            ),
          ),
          const Divider(color: HevyColors.border, height: 32),

          // Exercise Type
          const Text(
            'Exercise Type',
            style: TextStyle(
              fontSize: DesignTokens.bodySmall,
              color: HevyColors.textSecondary,
            ),
          ),
          const SizedBox(height: DesignTokens.spacingXS),
          InkWell(
            onTap: () async {
              final result = await context.push('/exercises/select-exercise-type');
                if (result != null && mounted) {
                  setState(() {
                    _selectedExerciseType = result as String;
                  });
              }
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                    _selectedExerciseType ?? 'Select (optional)',
                  style: TextStyle(
                      color: _selectedExerciseType != null ? HevyColors.primary : HevyColors.textSecondary,
                    fontSize: DesignTokens.bodyLarge,
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  color: HevyColors.textSecondary,
                ),
              ],
            ),
          ),
          const Divider(color: HevyColors.border, height: 32),

            const SizedBox(height: DesignTokens.spacingXL),

            // Save button
            ElevatedButton(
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
                  : const Text('Save Exercise'),
            ),

          const SizedBox(height: DesignTokens.spacingXL),
        ],
        ),
      ),
    );
  }

  void _showAddAssetModal(BuildContext context) {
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: DesignTokens.spacingM),
                decoration: BoxDecoration(
                  color: HevyColors.textTertiary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const Text(
              'Add Asset',
              style: TextStyle(
                fontSize: DesignTokens.titleLarge,
                fontWeight: FontWeight.bold,
                color: HevyColors.textPrimary,
              ),
            ),
            const SizedBox(height: DesignTokens.spacingXS),
            const Text(
              'Select an image, video, or GIF',
              style: TextStyle(
                fontSize: DesignTokens.bodyMedium,
                color: HevyColors.textSecondary,
              ),
            ),
            const SizedBox(height: DesignTokens.spacingL),
            ListTile(
              leading: const Icon(
                Icons.camera_alt,
                color: HevyColors.textPrimary,
              ),
              title: const Text(
                'Take Photo',
                style: TextStyle(color: HevyColors.textPrimary),
              ),
              onTap: () async {
                final picker = ImagePicker();
                final image = await picker.pickImage(source: ImageSource.camera, imageQuality: 85);
                if (image != null && mounted) {
                  // TODO: Upload image to backend and get URL
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Image captured. Upload functionality will be connected when backend is ready.'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                }
                if (mounted) context.pop();
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.photo_library,
                color: HevyColors.textPrimary,
              ),
              title: const Text(
                'Select Library Photo, Video or GIF',
                style: TextStyle(color: HevyColors.textPrimary),
              ),
              onTap: () async {
                final picker = ImagePicker();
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
                if (mounted) context.pop();
              },
            ),
            const SizedBox(height: DesignTokens.spacingM),
          ],
        ),
      ),
    );
  }
}
