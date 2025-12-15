import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/design/design_tokens.dart';
import '../../../../core/design/hevy_colors.dart';
import '../../../../core/utils/share_service.dart';
import '../../data/user_profile_data.dart';

/// User profile screen (pixel-perfect Hevy style)
class UserProfileScreen extends ConsumerStatefulWidget {
  const UserProfileScreen({super.key});

  @override
  ConsumerState<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends ConsumerState<UserProfileScreen> {
  String _selectedMetric = 'Duration';
  String _selectedTimePeriod = 'Last 3 months';
  String _userName = 'Kris M';
  String _username = 'krishmehtta';
  String _userLink = 'instagram.com/krishmehtta';
  
  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }
  
  Future<void> _loadProfileData() async {
    final name = await UserProfileData.getName();
    final link = await UserProfileData.getLink();
    final username = await UserProfileData.getUsername();
    
    if (mounted) {
      setState(() {
        _userName = name;
        _username = username;
        _userLink = link;
      });
    }
  }

  // Mock data for different metrics and time periods
  final Map<String, Map<String, List<double>>> _metricDataByPeriod = {
    'Last 3 months': {
      'Duration': [2.5, 3.8, 1.5, 4.2, 3.1, 3.9, 2.7, 3.4],
      'Volume': [12500, 15200, 9800, 16900, 13800, 16200, 13400, 14800],
      'Reps': [380, 420, 310, 480, 365, 450, 390, 410],
    },
    'Last 6 months': {
      'Duration': [2.1, 3.2, 2.8, 3.5, 2.9, 3.6, 2.4, 3.1, 2.7, 3.3, 2.6, 3.0],
      'Volume': [11200, 14500, 13200, 15800, 12800, 15500, 11800, 14200, 13500, 16000, 13000, 15000],
      'Reps': [350, 400, 380, 450, 360, 420, 340, 410, 370, 440, 355, 405],
    },
    'Last year': {
      'Duration': [2.0, 2.5, 2.3, 2.8, 2.2, 2.7, 2.1, 2.6, 2.4, 2.9, 2.3, 2.8],
      'Volume': [11000, 14000, 13000, 15500, 12500, 15000, 11500, 14000, 13500, 15800, 12800, 14800],
      'Reps': [340, 390, 370, 440, 350, 410, 330, 400, 360, 430, 345, 395],
    },
  };

  final Map<String, Map<String, double>> _metricMaxValuesByPeriod = {
    'Last 3 months': {
      'Duration': 5.0,
      'Volume': 18000,
      'Reps': 500,
    },
    'Last 6 months': {
      'Duration': 4.5,
      'Volume': 17000,
      'Reps': 480,
    },
    'Last year': {
      'Duration': 4.0,
      'Volume': 16500,
      'Reps': 460,
    },
  };

  final Map<String, String> _metricUnits = {
    'Duration': 'hrs',
    'Volume': 'kg',
    'Reps': 'reps',
  };

  String _getMetricTitle() {
    final periodData = _metricDataByPeriod[_selectedTimePeriod] ?? _metricDataByPeriod['Last 3 months']!;
    final metricData = periodData[_selectedMetric] ?? [];
    final total = metricData.fold<double>(0.0, (sum, val) => sum + val);
    
    if (_selectedMetric == 'Duration') {
      if (total >= 100) {
        return '${(total / 100).toStringAsFixed(1)}k hours ${_selectedTimePeriod.toLowerCase()}';
      } else {
        return '${total.toStringAsFixed(0)} hours ${_selectedTimePeriod.toLowerCase()}';
      }
    } else if (_selectedMetric == 'Volume') {
      if (total >= 100000) {
        return '${(total / 1000).toStringAsFixed(0)}k kg ${_selectedTimePeriod.toLowerCase()}';
      } else {
        return '${total.toStringAsFixed(0)} kg ${_selectedTimePeriod.toLowerCase()}';
      }
    } else {
      if (total >= 1000) {
        return '${(total / 1000).toStringAsFixed(1)}k reps ${_selectedTimePeriod.toLowerCase()}';
      } else {
        return '${total.toStringAsFixed(0)} reps ${_selectedTimePeriod.toLowerCase()}';
      }
    }
  }
  
  List<String> _getChartLabels() {
    if (_selectedTimePeriod == 'Last 3 months') {
      return [
        'Aug 31',
        'Sep 14',
        'Sep 28',
        'Oct 12',
        'Oct 26',
        'Nov 9',
        'Nov 16',
        'Nov 23',
      ];
    } else if (_selectedTimePeriod == 'Last 6 months') {
      return [
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
      ];
    } else {
      return [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
    }
  }

  void _showTimePeriodSelector(BuildContext context) {
    final timePeriods = ['Last 3 months', 'Last 6 months', 'Last year'];
    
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
        child: SafeArea(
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
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: DesignTokens.spacingL,
                  vertical: DesignTokens.spacingM,
                ),
                child: Text(
                  'Select Time Period',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: HevyColors.textPrimary,
                  ),
                ),
              ),
              ...timePeriods.map((period) => ListTile(
                title: Text(
                  period,
                  style: TextStyle(
                    color: _selectedTimePeriod == period
                        ? HevyColors.primary
                        : HevyColors.textPrimary,
                    fontWeight: _selectedTimePeriod == period
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
                trailing: _selectedTimePeriod == period
                    ? const Icon(Icons.check, color: HevyColors.primary)
                    : null,
                onTap: () {
                  setState(() {
                    _selectedTimePeriod = period;
                  });
                  Navigator.pop(context);
                },
              )),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar(context, ref),
      body: buildBody(context, ref),
    );
  }

  PreferredSizeWidget? buildAppBar(BuildContext context, WidgetRef ref) {
    return AppBar(
      backgroundColor: HevyColors.background,
      elevation: 0,
      toolbarHeight: 56,
      leadingWidth: 140,
      leading: Padding(
        padding: const EdgeInsets.only(left: DesignTokens.paddingScreen),
        child: TextButton(
          onPressed: () async {
            final result = await context.push('/profile/edit');
            // Reload data if profile was updated
            if (result == true) {
              _loadProfileData();
            }
          },
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: DesignTokens.spacingS),
            foregroundColor: HevyColors.primary,
            textStyle: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          child: const Text('Edit Profile'),
        ),
      ),
      title: Text(
        _username,
        style: const TextStyle(
          color: HevyColors.textPrimary,
          fontSize: DesignTokens.titleMedium,
          fontWeight: FontWeight.w500,
        ),
      ),
      centerTitle: true,
      actions: [
        IconButton(
          icon: const Icon(Icons.ios_share_rounded),
          tooltip: 'Share profile',
          onPressed: () {},
        ),
        IconButton(
          icon: const Icon(Icons.settings_outlined),
          tooltip: 'Settings',
          onPressed: () => context.push('/profile/settings'),
        ),
        const SizedBox(width: DesignTokens.spacingXS),
      ],
    );
  }

  Widget buildBody(BuildContext context, WidgetRef ref) {
    final periodData = _metricDataByPeriod[_selectedTimePeriod] ?? _metricDataByPeriod['Last 3 months']!;
    final chartValues = periodData[_selectedMetric] ?? periodData['Duration']!;
    final periodMaxValues = _metricMaxValuesByPeriod[_selectedTimePeriod] ?? _metricMaxValuesByPeriod['Last 3 months']!;
    final maxValue = periodMaxValues[_selectedMetric] ?? periodMaxValues['Duration']!;
    final unit = _metricUnits[_selectedMetric] ?? '';
    final title = _getMetricTitle();
    final chartLabels = _getChartLabels();

    final dashboardItems = [
      _DashboardItem(
        icon: Icons.bar_chart_rounded,
        label: 'Statistics',
        route: '/analytics/statistics',
      ),
      _DashboardItem(
        icon: Icons.fitness_center_rounded,
        label: 'Exercises',
        route: '/exercises',
      ),
      _DashboardItem(
        icon: Icons.straighten_rounded,
        label: 'Measures',
        route: '/profile/measurements',
      ),
      _DashboardItem(
        icon: Icons.calendar_today_rounded,
        label: 'Calendar',
        route: '/analytics/calendar',
      ),
    ];

    final workouts = [
      _WorkoutSummary(
        title: 'Legs',
        subtitle: 'Monday, Nov 17, 2025',
        username: 'krishmehtta',
        imageUrl:
            'https://images.unsplash.com/photo-1549068106-b024baf5062?w=400&h=400&fit=crop',
      ),
      _WorkoutSummary(
        title: 'Push Day',
        subtitle: 'Friday, Nov 14, 2025',
        username: 'krishmehtta',
        imageUrl:
            'https://images.unsplash.com/photo-1504593811423-6dd665756598?w=400&h=400&fit=crop',
      ),
    ];

    return SafeArea(
      top: false,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: DesignTokens.paddingScreen,
                vertical: DesignTokens.spacingXL,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ProfileHeader(
                    userName: _userName,
                    userLink: _userLink,
                  ),
                  const SizedBox(height: DesignTokens.spacingXL),
                  _SectionHeader(
                    title: title,
                    subtitle: _selectedTimePeriod,
                    onSubtitleTap: () => _showTimePeriodSelector(context),
                  ),
                  const SizedBox(height: DesignTokens.spacingS),
                  _WeeklyBarChart(
                    values: chartValues,
                    labels: chartLabels,
                    maxValue: maxValue,
                    unit: unit,
                    metric: _selectedMetric,
                  ),
                  const SizedBox(height: DesignTokens.spacingM),
                  _MetricToggle(
                    selected: _selectedMetric,
                    onMetricChanged: (metric) {
                      setState(() {
                        _selectedMetric = metric;
                      });
                    },
                  ),
                  const SizedBox(height: DesignTokens.spacingXL),
                  _SectionHeader(
                    title: 'Dashboard',
                    subtitle: null,
                  ),
                  const SizedBox(height: DesignTokens.spacingM),
                  _DashboardGrid(
                    items: dashboardItems,
                    onTap: (route) {
                      context.push(route);
                    },
                  ),
                  const SizedBox(height: DesignTokens.spacingXL),
                  _SectionHeader(
                    title: 'Workouts',
                    subtitle: null,
                  ),
                  const SizedBox(height: DesignTokens.spacingM),
                  _WorkoutList(workouts: workouts),
                  const SizedBox(height: DesignTokens.spacingXL),
                  const SizedBox(height: DesignTokens.spacingXL),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final String userName;
  final String userLink;
  
  const _ProfileHeader({
    required this.userName,
    required this.userLink,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CircleAvatar(
              radius: 46,
              backgroundImage: NetworkImage(
                'https://images.unsplash.com/photo-1504593811423-6dd665756598?w=400&h=400&fit=crop',
              ),
            ),
            const SizedBox(width: DesignTokens.spacingL),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    userName,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: DesignTokens.spacingS),
                  Row(
                    children: const [
                      Expanded(
                        child: _ProfileStat(label: 'Workouts', value: '91'),
                      ),
                      Expanded(
                        child: _ProfileStat(label: 'Followers', value: '7'),
                      ),
                      Expanded(
                        child: _ProfileStat(label: 'Following', value: '6'),
                      ),
                    ],
                  ),
                  const SizedBox(height: DesignTokens.spacingS),
                  GestureDetector(
                    onTap: () {},
                    child: Text(
                      userLink,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: HevyColors.primary,
                            decoration: TextDecoration.underline,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ProfileStat extends StatelessWidget {
  final String label;
  final String value;

  const _ProfileStat({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: HevyColors.textSecondary,
              ),
        ),
        const SizedBox(height: DesignTokens.spacingXXS),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final VoidCallback? onSubtitleTap;

  const _SectionHeader({
    required this.title,
    this.subtitle,
    this.onSubtitleTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        if (subtitle != null)
          TextButton.icon(
            onPressed: onSubtitleTap,
            style: TextButton.styleFrom(
              foregroundColor: HevyColors.textSecondary,
              padding: EdgeInsets.zero,
              textStyle: Theme.of(context).textTheme.bodyMedium,
            ),
            icon: const Icon(Icons.arrow_drop_down, size: 18),
            label: Text(subtitle!),
          ),
      ],
    );
  }
}

class _WeeklyBarChart extends StatelessWidget {
  final List<double> values;
  final List<String> labels;
  final double maxValue;
  final String unit;
  final String metric;

  const _WeeklyBarChart({
    required this.values,
    required this.labels,
    required this.maxValue,
    required this.unit,
    required this.metric,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: DesignTokens.spacingL,
        vertical: DesignTokens.spacingL,
      ),
      decoration: BoxDecoration(
        color: HevyColors.surface,
        borderRadius: BorderRadius.circular(DesignTokens.radiusL),
        border: Border.all(color: HevyColors.border),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 160,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                SizedBox(
                  width: 60,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _AxisLabel(_formatAxisLabel(maxValue, unit)),
                      _AxisLabel(_formatAxisLabel(maxValue / 2, unit)),
                      const _AxisLabel('0'),
                    ],
                  ),
                ),
                const SizedBox(width: DesignTokens.spacingS),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final barWidth = constraints.maxWidth / (values.length * 1.6);
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (int i = 0; i < values.length; i++)
                            _ChartBar(
                              value: values[i],
                              maxValue: maxValue,
                              label: labels[i],
                              width: barWidth,
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatAxisLabel(double value, String unit) {
    if (metric == 'Duration') {
      if (value >= 1) {
        return '${value.toStringAsFixed(1)} hrs';
      } else {
        return '${(value * 60).toInt()} min';
      }
    } else if (metric == 'Volume') {
      if (value >= 1000) {
        return '${(value / 1000).toStringAsFixed(1)}k $unit';
      } else {
        return '${value.toInt()} $unit';
      }
    } else if (metric == 'Reps') {
      if (value >= 100) {
        return '${(value / 100).toStringAsFixed(1)}k';
      } else {
        return '${value.toInt()}';
      }
    }
    return '${value.toInt()} $unit';
  }
}

class _AxisLabel extends StatelessWidget {
  final String text;

  const _AxisLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: HevyColors.textSecondary,
          ),
    );
  }
}

class _ChartBar extends StatelessWidget {
  final double value;
  final double maxValue;
  final String label;
  final double width;

  const _ChartBar({
    required this.value,
    required this.maxValue,
    required this.label,
    required this.width,
  });

  @override
  Widget build(BuildContext context) {
    final heightFactor = (value / maxValue).clamp(0.0, 1.0);
    return SizedBox(
      width: width,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: FractionallySizedBox(
                heightFactor: heightFactor,
                alignment: Alignment.bottomCenter,
                child: Container(
                  decoration: BoxDecoration(
                    color: HevyColors.primary,
                    borderRadius: BorderRadius.circular(DesignTokens.radiusS),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: DesignTokens.spacingS),
          Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: HevyColors.textSecondary,
                ),
          ),
        ],
      ),
    );
  }
}

class _MetricToggle extends StatelessWidget {
  final String selected;
  final Function(String) onMetricChanged;

  const _MetricToggle({
    required this.selected,
    required this.onMetricChanged,
  });

  @override
  Widget build(BuildContext context) {
    final options = ['Duration', 'Volume', 'Reps'];
    return Row(
      children: [
        for (final option in options)
          Expanded(
            child: Container(
              margin: EdgeInsets.only(
                right: option == options.last ? 0 : DesignTokens.spacingS,
              ),
              child: TextButton(
                onPressed: () => onMetricChanged(option),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: DesignTokens.spacingS),
                  backgroundColor:
                      option == selected ? HevyColors.primary : HevyColors.surface,
                  foregroundColor: option == selected
                      ? HevyColors.textPrimary
                      : HevyColors.textSecondary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(DesignTokens.radiusFull),
                  ),
                  textStyle: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                ),
                child: Text(option),
              ),
            ),
          ),
      ],
    );
  }
}

class _DashboardGrid extends StatelessWidget {
  final List<_DashboardItem> items;
  final ValueChanged<String> onTap;

  const _DashboardGrid({
    required this.items,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 360;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: DesignTokens.spacingM,
            mainAxisSpacing: DesignTokens.spacingM,
            childAspectRatio: isCompact ? 1.4 : 1.9,
          ),
          itemBuilder: (context, index) {
            final item = items[index];
            return _DashboardButton(
              icon: item.icon,
              label: item.label,
              onTap: () => onTap(item.route),
            );
          },
        );
      },
    );
  }
}

class _DashboardButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _DashboardButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(DesignTokens.radiusL),
      onTap: onTap,
      child: Ink(
        decoration: BoxDecoration(
          color: HevyColors.surface,
          borderRadius: BorderRadius.circular(DesignTokens.radiusL),
          border: Border.all(color: HevyColors.border),
        ),
        child: Padding(
          padding: const EdgeInsets.all(DesignTokens.spacingL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: HevyColors.textPrimary, size: DesignTokens.iconLarge),
              const Spacer(),
              Text(
                label,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WorkoutList extends StatelessWidget {
  final List<_WorkoutSummary> workouts;

  const _WorkoutList({required this.workouts});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: workouts
          .map(
            (workout) => Padding(
              padding: EdgeInsets.only(
                bottom: workout == workouts.last ? 0 : DesignTokens.spacingM,
              ),
              child: Container(
                padding: const EdgeInsets.all(DesignTokens.spacingM),
                decoration: BoxDecoration(
                  color: HevyColors.surface,
                  borderRadius: BorderRadius.circular(DesignTokens.radiusL),
                  border: Border.all(color: HevyColors.border),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundImage: NetworkImage(workout.imageUrl),
                    ),
                    const SizedBox(width: DesignTokens.spacingM),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            workout.username,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: HevyColors.textSecondary,
                                ),
                          ),
                          const SizedBox(height: DesignTokens.spacingXXS),
                          Text(
                            workout.title,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          const SizedBox(height: DesignTokens.spacingXXS),
                          Text(
                            workout.subtitle,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: HevyColors.textSecondary,
                                ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(Icons.more_horiz, color: HevyColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}

class _DashboardItem {
  final IconData icon;
  final String label;
  final String route;

  _DashboardItem({
    required this.icon,
    required this.label,
    required this.route,
  });
}

class _WorkoutSummary {
  final String title;
  final String subtitle;
  final String username;
  final String imageUrl;

  _WorkoutSummary({
    required this.title,
    required this.subtitle,
    required this.username,
    required this.imageUrl,
  });
}
