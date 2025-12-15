import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/presentation/base_screen.dart';
import '../../../../core/design/design_tokens.dart';
import '../../../../core/design/hevy_colors.dart';
import '../providers/analytics_providers.dart';
import '../../../exercises/presentation/providers/exercise_providers.dart';

/// Progress dashboard screen (Hevy style)
class ProgressDashboardScreen extends BaseScreen {
  const ProgressDashboardScreen({super.key});

  @override
  PreferredSizeWidget? buildAppBar(BuildContext context, WidgetRef ref) {
    return AppBar(
      backgroundColor: HevyColors.background,
      elevation: 0,
      title: const Text(
        'Analytics',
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
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(progressSnapshotProvider);
        ref.invalidate(personalRecordsProvider);
      },
      child: CustomScrollView(
        slivers: [
          // Overview stats
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(DesignTokens.paddingScreen),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'This Week',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: DesignTokens.spacingM),
                  Consumer(
                    builder: (context, ref, child) {
                      final snapshotAsync = ref.watch(progressSnapshotProvider);
                      final prsAsync = ref.watch(personalRecordsProvider);

                      return snapshotAsync.when(
                        data: (snapshot) {
                          final prCount = prsAsync.value?.length ?? 0;
                          return Row(
                            children: [
                              Expanded(
                                child: _StatCard(
                                  label: 'Workouts',
                                  value: '${snapshot.workoutCount}',
                                  icon: Icons.fitness_center,
                                  color: HevyColors.primary,
                                ),
                              ),
                              const SizedBox(width: DesignTokens.spacingM),
                              Expanded(
                                child: _StatCard(
                                  label: 'Volume',
                                  value: snapshot.totalVolumeKg >= 1000
                                      ? '${(snapshot.totalVolumeKg / 1000).toStringAsFixed(1)}k'
                                      : snapshot.totalVolumeKg.toStringAsFixed(0),
                                  icon: Icons.trending_up,
                                  color: HevyColors.accent,
                                ),
                              ),
                              const SizedBox(width: DesignTokens.spacingM),
                              Expanded(
                                child: _StatCard(
                                  label: 'PRs',
                                  value: '$prCount',
                                  icon: Icons.emoji_events,
                                  color: HevyColors.accentOrange,
                                ),
                              ),
                            ],
                          );
                        },
                        loading: () => const Row(
                          children: [
                            Expanded(child: _StatCard(label: 'Workouts', value: '...', icon: Icons.fitness_center, color: HevyColors.primary)),
                            SizedBox(width: DesignTokens.spacingM),
                            Expanded(child: _StatCard(label: 'Volume', value: '...', icon: Icons.trending_up, color: HevyColors.accent)),
                            SizedBox(width: DesignTokens.spacingM),
                            Expanded(child: _StatCard(label: 'PRs', value: '...', icon: Icons.emoji_events, color: HevyColors.accentOrange)),
                          ],
                        ),
                        error: (_, __) => const Row(
                          children: [
                            Expanded(child: _StatCard(label: 'Workouts', value: '0', icon: Icons.fitness_center, color: HevyColors.primary)),
                            SizedBox(width: DesignTokens.spacingM),
                            Expanded(child: _StatCard(label: 'Volume', value: '0', icon: Icons.trending_up, color: HevyColors.accent)),
                            SizedBox(width: DesignTokens.spacingM),
                            Expanded(child: _StatCard(label: 'PRs', value: '0', icon: Icons.emoji_events, color: HevyColors.accentOrange)),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          // Quick links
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
                    children: [
                      Text(
                        'Insights',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      TextButton(
                        onPressed: () {
                          context.push('/analytics/statistics');
                        },
                        child: const Text(
                          'Statistics',
                          style: TextStyle(color: HevyColors.primary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: DesignTokens.spacingM),
                  _InsightCard(
                    title: 'Statistics',
                    subtitle: 'View graphs and analytics',
                    icon: Icons.bar_chart,
                    color: HevyColors.primary,
                    onTap: () => context.push('/analytics/statistics'),
                  ),
                  const SizedBox(height: DesignTokens.spacingS),
                  _InsightCard(
                    title: 'Personal Records',
                    subtitle: 'View your best lifts',
                    icon: Icons.emoji_events,
                    color: HevyColors.accentOrange,
                    onTap: () => context.push('/analytics/personal-records'),
                  ),
                  const SizedBox(height: DesignTokens.spacingS),
                  _InsightCard(
                    title: 'Volume Analysis',
                    subtitle: 'Track training volume over time',
                    icon: Icons.bar_chart,
                    color: HevyColors.primary,
                    onTap: () => context.push('/analytics/volume-analysis'),
                  ),
                  const SizedBox(height: DesignTokens.spacingS),
                  _InsightCard(
                    title: 'Strength Progression',
                    subtitle: 'See your strength gains',
                    icon: Icons.trending_up,
                    color: HevyColors.accent,
                    onTap: () => context.push('/analytics/strength-progression'),
                  ),
                  const SizedBox(height: DesignTokens.spacingS),
                  _InsightCard(
                    title: 'Set Count Per Muscle',
                    subtitle: 'See your muscle group stats',
                    icon: Icons.trending_up,
                    color: HevyColors.primary,
                    onTap: () => context.push('/analytics/set-count-per-muscle'),
                  ),
                  const SizedBox(height: DesignTokens.spacingS),
                  _InsightCard(
                    title: 'Muscle Distribution',
                    subtitle: 'Compare muscle distributions',
                    icon: Icons.multiline_chart,
                    color: HevyColors.accent,
                    onTap: () => context.push('/analytics/muscle-distribution'),
                  ),
                  const SizedBox(height: DesignTokens.spacingS),
                  _InsightCard(
                    title: 'Body Distribution',
                    subtitle: 'Weekly heat map of muscles',
                    icon: Icons.person,
                    color: HevyColors.primary,
                    onTap: () => context.push('/analytics/body-distribution'),
                  ),
                  const SizedBox(height: DesignTokens.spacingS),
                  _InsightCard(
                    title: 'Monthly Report',
                    subtitle: 'View monthly workout summary',
                    icon: Icons.description,
                    color: HevyColors.accentOrange,
                    onTap: () => context.push('/analytics/monthly-report'),
                  ),
                ],
              ),
            ),
          ),

          // Recent PRs
          SliverToBoxAdapter(
            child: Consumer(
              builder: (context, ref, child) {
                final prsAsync = ref.watch(personalRecordsProvider);
                return prsAsync.when(
                  data: (prs) {
                    if (prs.isEmpty) {
                      return const SizedBox.shrink();
                    }
                    final recentPrs = prs.take(3).toList();
                    return Padding(
                      padding: const EdgeInsets.all(DesignTokens.paddingScreen),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Recent Personal Records',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              if (prs.length > 3)
                                TextButton(
                                  onPressed: () => context.push('/analytics/personal-records'),
                                  child: const Text('View All'),
                                ),
                            ],
                          ),
                          const SizedBox(height: DesignTokens.spacingM),
                          ...recentPrs.map((pr) => Padding(
                                padding: const EdgeInsets.only(bottom: DesignTokens.spacingS),
                                child: _PRCard(
                                  pr: pr,
                                  ref: ref,
                                ),
                              )),
                        ],
                      ),
                    );
                  },
                  loading: () => const Padding(
                    padding: EdgeInsets.all(DesignTokens.paddingScreen),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (_, __) => const SizedBox.shrink(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Stat card widget
class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(DesignTokens.paddingScreen),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: color,
              size: DesignTokens.iconMedium, // 24dp
            ),
            const SizedBox(height: DesignTokens.spacingS),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: DesignTokens.spacingXXS),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

/// Insight card widget
class _InsightCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _InsightCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(DesignTokens.radiusL),
        child: Padding(
          padding: const EdgeInsets.all(DesignTokens.paddingScreen),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(DesignTokens.spacingM),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(DesignTokens.radiusM),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: DesignTokens.iconMedium, // 24dp
                ),
              ),
              const SizedBox(width: DesignTokens.spacingM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: DesignTokens.spacingXXS),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall,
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
  }
}

/// Personal record card
class _PRCard extends ConsumerWidget {
  final dynamic pr;
  final WidgetRef ref;

  const _PRCard({
    required this.pr,
    required this.ref,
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

  String _formatValue(double value, dynamic recordType) {
    if (recordType.toString().contains('Volume') || recordType.toString().contains('Weight') || recordType.toString().contains('1RM')) {
      return '${value.toStringAsFixed(1)} kg';
    } else {
      return value.toStringAsFixed(0);
    }
  }

  String _getTypeLabel(dynamic recordType) {
    final typeStr = recordType.toString();
    if (typeStr.contains('oneRepMax')) return '1RM';
    if (typeStr.contains('maxReps')) return 'Max Reps';
    if (typeStr.contains('maxVolume')) return 'Max Volume';
    if (typeStr.contains('maxWeight')) return 'Max Weight';
    return 'PR';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exerciseAsync = ref.watch(exerciseProvider(pr.exerciseId));
    
    return Card(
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
                size: DesignTokens.iconMedium, // 24dp
              ),
            ),
            const SizedBox(width: DesignTokens.spacingM),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  exerciseAsync.when(
                    data: (exercise) => Text(
                      exercise.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    loading: () => const Text('Loading...'),
                    error: (_, __) => Text(
                      'Exercise ${pr.exerciseId}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(height: DesignTokens.spacingXXS),
                  Row(
                    children: [
                      Text(
                        _formatValue(pr.value, pr.recordType),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: HevyColors.accentOrange,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(width: DesignTokens.spacingXS),
                      Chip(
                        label: Text(_getTypeLabel(pr.recordType)),
                        backgroundColor: HevyColors.surfaceElevated,
                        padding: EdgeInsets.zero,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Text(
              _getTimeAgo(pr.achievedAt),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
