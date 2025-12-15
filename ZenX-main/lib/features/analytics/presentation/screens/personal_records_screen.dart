import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/presentation/base_screen.dart';
import '../../../../core/design/design_tokens.dart';
import '../../../../core/design/hevy_colors.dart';
import '../providers/analytics_providers.dart';
import '../../domain/entities/personal_record.dart';
import '../../../exercises/presentation/providers/exercise_providers.dart';

/// Personal records screen (Hevy style)
class PersonalRecordsScreen extends BaseScreen {
  const PersonalRecordsScreen({super.key});

  @override
  PreferredSizeWidget? buildAppBar(BuildContext context, WidgetRef ref) {
    return AppBar(
      backgroundColor: HevyColors.background,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        color: HevyColors.textPrimary,
        onPressed: () => context.pop(),
      ),
      title: const Text(
        'Personal Records',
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
    final recordsAsync = ref.watch(personalRecordsProvider);

    return recordsAsync.when(
      data: (records) {
        if (records.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.emoji_events_outlined,
                  size: 64,
                  color: HevyColors.textSecondary,
                ),
                const SizedBox(height: DesignTokens.spacingM),
                Text(
                  'No personal records yet',
                  style: TextStyle(color: HevyColors.textSecondary),
                ),
                const SizedBox(height: DesignTokens.spacingS),
                Text(
                  'Complete workouts to see your PRs here',
                  style: TextStyle(
                    color: HevyColors.textTertiary,
                    fontSize: DesignTokens.bodySmall,
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(personalRecordsProvider);
          },
          child: ListView.builder(
      padding: const EdgeInsets.all(DesignTokens.paddingScreen),
      itemCount: records.length,
      itemBuilder: (context, index) {
        final record = records[index];
              return _PRRecordCard(
                record: record,
                ref: ref,
              );
            },
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: HevyColors.error,
            ),
            const SizedBox(height: DesignTokens.spacingM),
            Text(
              'Failed to load personal records',
              style: TextStyle(color: HevyColors.textSecondary),
            ),
            const SizedBox(height: DesignTokens.spacingL),
            ElevatedButton(
              onPressed: () => ref.invalidate(personalRecordsProvider),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

/// PR record card
class _PRRecordCard extends ConsumerWidget {
  final PersonalRecord record;
  final WidgetRef ref;

  const _PRRecordCard({
    required this.record,
    required this.ref,
  });

  String _formatValue(double value, PersonalRecordType type) {
    if (type == PersonalRecordType.oneRepMax || type == PersonalRecordType.maxVolume) {
      return '${value.toStringAsFixed(1)} kg';
    } else if (type == PersonalRecordType.maxWeight) {
      return '${value.toStringAsFixed(1)} kg';
    } else {
      return value.toStringAsFixed(0);
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _getTypeLabel(PersonalRecordType type) {
    switch (type) {
      case PersonalRecordType.oneRepMax:
        return '1RM';
      case PersonalRecordType.maxReps:
        return 'Max Reps';
      case PersonalRecordType.maxVolume:
        return 'Max Volume';
      case PersonalRecordType.maxWeight:
        return 'Max Weight';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Try to get exercise name from the record if available, otherwise fetch it
    String? exerciseName;
    try {
      // If the model has exerciseName, use it (would need to update the entity)
      // For now, fetch it
      final exerciseAsync = ref.watch(exerciseProvider(record.exerciseId));
      exerciseName = exerciseAsync.value?.name;
    } catch (_) {
      // Fallback to exerciseId if fetch fails
    }

    return Card(
      margin: const EdgeInsets.only(bottom: DesignTokens.spacingM),
      child: Padding(
        padding: const EdgeInsets.all(DesignTokens.paddingScreen),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(DesignTokens.spacingM),
              decoration: BoxDecoration(
                color: HevyColors.accentOrange.withOpacity(0.2),
                borderRadius: BorderRadius.circular(DesignTokens.radiusM),
              ),
              child: const Icon(
                Icons.emoji_events,
                color: HevyColors.accentOrange,
                size: DesignTokens.iconLarge, // 32dp
              ),
            ),
            const SizedBox(width: DesignTokens.spacingM),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Consumer(
                    builder: (context, ref, child) {
                      final exerciseAsync = ref.watch(exerciseProvider(record.exerciseId));
                      return exerciseAsync.when(
                        data: (exercise) => Text(
                          exercise.name,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        loading: () => Text(
                          'Loading...',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        error: (_, __) => Text(
                          'Exercise ${record.exerciseId}',
                    style: Theme.of(context).textTheme.titleLarge,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: DesignTokens.spacingXS),
                  Row(
                    children: [
                      Text(
                        _formatValue(record.value, record.recordType),
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              color: HevyColors.accentOrange,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(width: DesignTokens.spacingXS),
                      Chip(
                        label: Text(_getTypeLabel(record.recordType)),
                        backgroundColor: HevyColors.surfaceElevated,
                        padding: EdgeInsets.zero,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ],
                  ),
                  const SizedBox(height: DesignTokens.spacingXXS),
                  Text(
                    _formatDate(record.achievedAt),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
