import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/presentation/base_screen.dart';
import '../../../../core/design/design_tokens.dart';
import '../../../../core/design/hevy_colors.dart';
import '../providers/exercise_providers.dart';

/// Exercise categories screen (Hevy style)
class ExerciseCategoriesScreen extends BaseScreen {
  const ExerciseCategoriesScreen({super.key});

  @override
  PreferredSizeWidget? buildAppBar(BuildContext context, WidgetRef ref) {
    return AppBar(
      backgroundColor: HevyColors.background,
      elevation: 0,
      title: const Text(
        'Exercise Categories',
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
    final categories = [
      _Category(
        name: 'Chest',
        category: 'CHEST',
        icon: Icons.fitness_center,
        color: HevyColors.categoryChest,
      ),
      _Category(
        name: 'Back',
        category: 'BACK',
        icon: Icons.fitness_center,
        color: HevyColors.categoryBack,
      ),
      _Category(
        name: 'Legs',
        category: 'LEGS',
        icon: Icons.directions_walk,
        color: HevyColors.categoryLegs,
      ),
      _Category(
        name: 'Shoulders',
        category: 'SHOULDERS',
        icon: Icons.fitness_center,
        color: HevyColors.categoryShoulders,
      ),
      _Category(
        name: 'Arms',
        category: 'ARMS',
        icon: Icons.fitness_center,
        color: HevyColors.categoryArms,
      ),
      _Category(
        name: 'Core',
        category: 'CORE',
        icon: Icons.fitness_center,
        color: HevyColors.categoryCore,
      ),
      _Category(
        name: 'Cardio',
        category: 'CARDIO',
        icon: Icons.directions_run,
        color: HevyColors.primary,
      ),
    ];

    return GridView.builder(
      padding: const EdgeInsets.all(DesignTokens.paddingScreen),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: DesignTokens.spacingM,
        mainAxisSpacing: DesignTokens.spacingM,
        childAspectRatio: 1.2,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        return _CategoryCard(
          category: category,
          ref: ref,
          onTap: () async {
            // Fetch exercises for this category to get count
            final repository = ref.read(exerciseRepositoryProvider);
            final result = await repository.getExercises(
              category: category.category,
              limit: 100,
            );
            
            int count = 0;
            result.when(
              success: (exercises) => count = exercises.length,
              failure: (_) => count = 0,
            );
            
            // Return selected category
            if (context.mounted) {
              context.pop({'category': category.category, 'name': category.name, 'count': count});
            }
          },
        );
      },
    );
  }
}

/// Category model
class _Category {
  final String name;
  final String category;
  final IconData icon;
  final Color color;

  _Category({
    required this.name,
    required this.category,
    required this.icon,
    required this.color,
  });
}

/// Category card widget
class _CategoryCard extends ConsumerWidget {
  final _Category category;
  final WidgetRef ref;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.category,
    required this.ref,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Fetch exercise count for this category
    final exercisesAsync = ref.watch(
      FutureProvider.autoDispose<List<dynamic>>((ref) async {
        final repository = ref.read(exerciseRepositoryProvider);
        final result = await repository.getExercises(
          category: category.category,
          limit: 100,
        );
        return result.when(
          success: (exercises) => exercises,
          failure: (_) => <dynamic>[],
        );
      }),
    );

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(DesignTokens.radiusL),
        child: Padding(
          padding: const EdgeInsets.all(DesignTokens.paddingScreen),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(DesignTokens.spacingM),
                decoration: BoxDecoration(
                  color: category.color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(DesignTokens.radiusM),
                ),
                child: Icon(
                  category.icon,
                  color: category.color,
                  size: DesignTokens.iconLarge, // 32dp
                ),
              ),
              const SizedBox(height: DesignTokens.spacingM),
              Text(
                category.name,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: DesignTokens.spacingXXS),
              exercisesAsync.when(
                data: (exercises) => Text(
                  '${exercises.length} exercises',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                loading: () => const SizedBox(
                  height: 12,
                  width: 12,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                error: (_, __) => Text(
                  '0 exercises',
                style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
