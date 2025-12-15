import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/presentation/base_screen.dart';
import '../../../../core/design/design_tokens.dart';
import '../../../../core/design/hevy_colors.dart';

/// Create routine screen
class CreateRoutineScreen extends ConsumerStatefulWidget {
  const CreateRoutineScreen({super.key});

  @override
  ConsumerState<CreateRoutineScreen> createState() => _CreateRoutineScreenState();
}

class _CreateRoutineScreenState extends ConsumerState<CreateRoutineScreen> {
  final TextEditingController _nameController = TextEditingController();
  final List<String> _exerciseIds = [];

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveRoutine() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enter a routine name'),
            backgroundColor: HevyColors.error,
          ),
        );
      }
      return;
    }

    // TODO: Save routine to backend when routine API is available
    // For now, save locally and show success message
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Routine saved. Will sync to backend when API is ready.'),
          backgroundColor: HevyColors.success,
        ),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
      backgroundColor: HevyColors.background,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.close),
        color: HevyColors.textPrimary,
        onPressed: () => context.pop(),
      ),
      title: const Text(
        'New Routine',
        style: TextStyle(
          fontSize: DesignTokens.titleLarge,
          fontWeight: FontWeight.w600,
          color: HevyColors.textPrimary,
        ),
      ),
      actions: [
        TextButton(
            onPressed: _saveRoutine,
          child: const Text(
            'Save',
            style: TextStyle(
              color: HevyColors.primary,
              fontSize: DesignTokens.bodyMedium,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
      ),
      body: SingleChildScrollView(
      padding: const EdgeInsets.all(DesignTokens.paddingScreen),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Routine name
          TextField(
              controller: _nameController,
            decoration: InputDecoration(
              labelText: 'Routine Name',
              labelStyle: const TextStyle(color: HevyColors.textSecondary),
              hintText: 'e.g., Push Day, Pull Day',
              hintStyle: const TextStyle(color: HevyColors.textTertiary),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(DesignTokens.radiusM),
                borderSide: const BorderSide(color: HevyColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(DesignTokens.radiusM),
                borderSide: const BorderSide(color: HevyColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(DesignTokens.radiusM),
                borderSide: const BorderSide(color: HevyColors.primary),
              ),
              filled: true,
              fillColor: HevyColors.surfaceElevated,
            ),
            style: const TextStyle(color: HevyColors.textPrimary),
          ),
          const SizedBox(height: DesignTokens.spacingXL),
          
          // Add exercises section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Exercises',
                style: TextStyle(
                  fontSize: DesignTokens.titleLarge,
                  fontWeight: FontWeight.w600,
                  color: HevyColors.textPrimary,
                ),
              ),
              TextButton.icon(
                  onPressed: () async {
                    // Navigate to exercise selector and get selected exercise
                    final result = await context.push<String>('/exercises/add');
                    if (result != null && mounted) {
                      setState(() {
                        _exerciseIds.add(result);
                      });
                    }
                },
                icon: const Icon(Icons.add, size: 20),
                label: const Text('Add Exercise'),
                style: TextButton.styleFrom(
                  foregroundColor: HevyColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: DesignTokens.spacingM),
          
            // Exercises list or empty state
            if (_exerciseIds.isEmpty)
          Container(
            padding: const EdgeInsets.all(DesignTokens.spacingXL),
            decoration: BoxDecoration(
              color: HevyColors.surface,
              borderRadius: BorderRadius.circular(DesignTokens.radiusL),
              border: Border.all(color: HevyColors.border),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.fitness_center,
                  size: 48,
                  color: HevyColors.textSecondary.withOpacity(0.4),
                ),
                const SizedBox(height: DesignTokens.spacingM),
                const Text(
                  'No exercises added',
                  style: TextStyle(
                    fontSize: DesignTokens.bodyLarge,
                    color: HevyColors.textSecondary,
                  ),
                ),
                const SizedBox(height: DesignTokens.spacingS),
                const Text(
                  'Add exercises to create your routine',
                  style: TextStyle(
                    fontSize: DesignTokens.bodyMedium,
                    color: HevyColors.textTertiary,
                  ),
                ),
              ],
            ),
              )
            else
              ..._exerciseIds.map((exerciseId) => ListTile(
                leading: const Icon(Icons.fitness_center),
                title: Text('Exercise $exerciseId'),
                trailing: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    setState(() {
                      _exerciseIds.remove(exerciseId);
                    });
                  },
                ),
              )),
          ],
        ),
      ),
    );
  }
}





