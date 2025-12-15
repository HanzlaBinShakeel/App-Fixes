import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/presentation/base_screen.dart';
import '../../../../core/design/design_tokens.dart';
import '../../../../core/design/hevy_colors.dart';
import '../providers/profile_providers.dart';
import '../../domain/entities/body_measurement.dart';

/// Body measurements screen (Hevy style)
class BodyMeasurementsScreen extends BaseScreen {
  const BodyMeasurementsScreen({super.key});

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
        'Body Measurements',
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
            context.push('/profile/measurements/add');
          },
        ),
      ],
    );
  }

  @override
  Widget buildBody(BuildContext context, WidgetRef ref) {
    final measurementsAsync = ref.watch(bodyMeasurementsProvider);

    return measurementsAsync.when(
      data: (measurements) {
        if (measurements.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.monitor_weight_outlined,
                  size: 64,
                  color: HevyColors.textSecondary,
                ),
                const SizedBox(height: DesignTokens.spacingM),
                Text(
                  'No measurements yet',
                  style: TextStyle(color: HevyColors.textSecondary),
                ),
                const SizedBox(height: DesignTokens.spacingL),
                ElevatedButton(
                  onPressed: () => context.push('/profile/measurements/add'),
                  child: const Text('Add Measurement'),
                ),
              ],
            ),
          );
        }

        final currentMeasurement = measurements.first;
    return ListView(
      padding: const EdgeInsets.all(DesignTokens.paddingScreen),
      children: [
        // Current stats
        Card(
          child: Padding(
            padding: const EdgeInsets.all(DesignTokens.paddingScreen),
            child: Column(
              children: [
                Text(
                  'Current',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: DesignTokens.spacingM),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    if (currentMeasurement.weightKg != null)
                    _StatItem(
                      label: 'Weight',
                        value: '${currentMeasurement.weightKg!.toStringAsFixed(1)} kg',
                      icon: Icons.monitor_weight,
                    ),
                    if (currentMeasurement.bodyFatPercentage != null)
                    _StatItem(
                      label: 'Body Fat',
                        value: '${currentMeasurement.bodyFatPercentage!.toStringAsFixed(1)}%',
                      icon: Icons.percent,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: DesignTokens.spacingXL),

        // History
        Text(
          'History',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: DesignTokens.spacingM),
        ...measurements.map((measurement) {
          return Card(
            margin: const EdgeInsets.only(bottom: DesignTokens.spacingM),
            child: ListTile(
              title: Text(_formatDate(measurement.measurementDate)),
              subtitle: Row(
                children: [
                  if (measurement.weightKg != null)
                    Text('Weight: ${measurement.weightKg!.toStringAsFixed(1)} kg'),
                  if (measurement.weightKg != null && measurement.bodyFatPercentage != null)
                  const SizedBox(width: DesignTokens.spacingM),
                  if (measurement.bodyFatPercentage != null)
                    Text('Body Fat: ${measurement.bodyFatPercentage!.toStringAsFixed(1)}%'),
                ],
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                // TODO: View/edit measurement
              },
            ),
          );
        }),
      ],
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
              'Failed to load measurements',
              style: TextStyle(color: HevyColors.textSecondary),
            ),
            const SizedBox(height: DesignTokens.spacingL),
            ElevatedButton(
              onPressed: () => ref.invalidate(bodyMeasurementsProvider),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

/// Stat item widget
class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatItem({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(
          icon,
          color: HevyColors.primary,
          size: DesignTokens.iconLarge, // 32dp
        ),
        const SizedBox(height: DesignTokens.spacingS),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: HevyColors.primary,
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: DesignTokens.spacingXXS),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
