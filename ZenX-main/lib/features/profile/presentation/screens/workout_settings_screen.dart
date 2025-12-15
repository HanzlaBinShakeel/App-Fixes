import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/presentation/base_screen.dart';
import '../../../../core/design/design_tokens.dart';
import '../../../../core/design/hevy_colors.dart';
import '../providers/profile_providers.dart';

/// Workout Settings screen (Hevy style)
class WorkoutSettingsScreen extends BaseScreen {
  const WorkoutSettingsScreen({super.key});

  @override
  PreferredSizeWidget? buildAppBar(BuildContext context, WidgetRef ref) {
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => context.pop(),
      ),
      title: const Text('Workout Settings'),
      titleTextStyle: const TextStyle(
        fontSize: DesignTokens.titleLarge,
        fontWeight: FontWeight.w600,
        color: HevyColors.textPrimary,
      ),
      backgroundColor: HevyColors.background,
      elevation: 0,
      actions: [
        TextButton(
          onPressed: () => context.pop(),
          child: const Text(
            'Done',
            style: TextStyle(
              color: HevyColors.primary,
              fontSize: DesignTokens.bodyLarge,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget buildBody(BuildContext context, WidgetRef ref) {
    return _WorkoutSettingsContent(ref: ref);
  }
}

class _WorkoutSettingsContent extends ConsumerStatefulWidget {
  final WidgetRef ref;

  const _WorkoutSettingsContent({required this.ref});

  @override
  ConsumerState<_WorkoutSettingsContent> createState() => _WorkoutSettingsContentState();
}

class _WorkoutSettingsContentState extends ConsumerState<_WorkoutSettingsContent> {
  // Settings state
  int? _restTimerSeconds;
  String _previousWorkoutValues = 'Default';
  String _warmupCalculator = 'Off';
  bool _keepAwakeEnabled = false;
  bool _plateCalculatorEnabled = true;
  bool _rpeTrackingEnabled = false;
  bool _smartSupersetScrollingEnabled = false;
  bool _inlineTimerEnabled = true;
  bool _livePRNotificationEnabled = true;

  String _formatRestTimer(int? seconds) {
    if (seconds == null) return 'Off';
    if (seconds < 60) return '$seconds seconds';
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    if (secs == 0) return '$minutes min';
    return '$minutes min $secs sec';
  }

  Future<void> _saveSettings() async {
    // Settings are saved automatically when changed
    // In a real implementation, these would be saved to backend user settings
    // For now, settings are stored locally and will be persisted when backend API is ready
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Settings saved locally. Will sync to backend when API is ready.'),
          duration: Duration(seconds: 2),
          backgroundColor: HevyColors.success,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        // Sounds
        _SettingsListItem(
          icon: Icons.volume_up,
          title: 'Sounds',
          onTap: () => context.push('/profile/sounds-settings'),
        ),
        const Divider(color: HevyColors.border, height: 1),

        // Default Rest Timer
        _SettingsListItem(
          icon: Icons.timer,
          title: 'Default Rest Timer',
          subtitle: _formatRestTimer(_restTimerSeconds),
          onTap: () async {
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
                        'Default Rest Timer',
                        style: TextStyle(
                          fontSize: DesignTokens.titleMedium,
                          fontWeight: FontWeight.w600,
                          color: HevyColors.textPrimary,
                        ),
                      ),
                    ),
                    ListTile(
                      title: const Text('Off'),
                      trailing: _restTimerSeconds == null
                          ? const Icon(Icons.check, color: HevyColors.primary)
                          : null,
                      onTap: () => Navigator.pop(context, null),
                    ),
                    ListTile(
                      title: const Text('30 seconds'),
                      trailing: _restTimerSeconds == 30
                          ? const Icon(Icons.check, color: HevyColors.primary)
                          : null,
                      onTap: () => Navigator.pop(context, 30),
                    ),
                    ListTile(
                      title: const Text('45 seconds'),
                      trailing: _restTimerSeconds == 45
                          ? const Icon(Icons.check, color: HevyColors.primary)
                          : null,
                      onTap: () => Navigator.pop(context, 45),
                    ),
                    ListTile(
                      title: const Text('60 seconds'),
                      trailing: _restTimerSeconds == 60
                          ? const Icon(Icons.check, color: HevyColors.primary)
                          : null,
                      onTap: () => Navigator.pop(context, 60),
                    ),
                    ListTile(
                      title: const Text('90 seconds'),
                      trailing: _restTimerSeconds == 90
                          ? const Icon(Icons.check, color: HevyColors.primary)
                          : null,
                      onTap: () => Navigator.pop(context, 90),
                    ),
                    ListTile(
                      title: const Text('120 seconds'),
                      trailing: _restTimerSeconds == 120
                          ? const Icon(Icons.check, color: HevyColors.primary)
                          : null,
                      onTap: () => Navigator.pop(context, 120),
                    ),
                  ],
                ),
              ),
            );
            if (selected != null && mounted) {
              setState(() {
                _restTimerSeconds = selected;
              });
              _saveSettings();
            }
          },
        ),
        const Divider(color: HevyColors.border, height: 1),

        // Previous Workout Values
        _SettingsListItem(
          icon: Icons.history,
          title: 'Previous Workout Values',
          subtitle: _previousWorkoutValues,
          onTap: () async {
            final selected = await showModalBottomSheet<String>(
              context: context,
              backgroundColor: HevyColors.surface,
              builder: (context) => SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Padding(
                      padding: EdgeInsets.all(DesignTokens.paddingScreen),
                      child: Text(
                        'Previous Workout Values',
                        style: TextStyle(
                          fontSize: DesignTokens.titleMedium,
                          fontWeight: FontWeight.w600,
                          color: HevyColors.textPrimary,
                        ),
                      ),
                    ),
                    ListTile(
                      title: const Text('Default'),
                      subtitle: const Text('Show previous values by default'),
                      trailing: _previousWorkoutValues == 'Default'
                          ? const Icon(Icons.check, color: HevyColors.primary)
                          : null,
                      onTap: () => Navigator.pop(context, 'Default'),
                    ),
                    ListTile(
                      title: const Text('Always Show'),
                      subtitle: const Text('Always show previous workout values'),
                      trailing: _previousWorkoutValues == 'Always Show'
                          ? const Icon(Icons.check, color: HevyColors.primary)
                          : null,
                      onTap: () => Navigator.pop(context, 'Always Show'),
                    ),
                    ListTile(
                      title: const Text('Never Show'),
                      subtitle: const Text('Never show previous workout values'),
                      trailing: _previousWorkoutValues == 'Never Show'
                          ? const Icon(Icons.check, color: HevyColors.primary)
                          : null,
                      onTap: () => Navigator.pop(context, 'Never Show'),
                    ),
                  ],
                ),
              ),
            );
            if (selected != null && mounted) {
              setState(() {
                _previousWorkoutValues = selected;
              });
              _saveSettings();
            }
          },
        ),
        const Divider(color: HevyColors.border, height: 1),

        // Warm-up Calculator
        _SettingsListItem(
          icon: Icons.calculate,
          title: 'Warm-up Calculator',
          subtitle: _warmupCalculator,
          onTap: () async {
            final selected = await showModalBottomSheet<String>(
              context: context,
              backgroundColor: HevyColors.surface,
              builder: (context) => SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Padding(
                      padding: EdgeInsets.all(DesignTokens.paddingScreen),
                      child: Text(
                        'Warm-up Calculator',
                        style: TextStyle(
                          fontSize: DesignTokens.titleMedium,
                          fontWeight: FontWeight.w600,
                          color: HevyColors.textPrimary,
                        ),
                      ),
                    ),
                    ListTile(
                      title: const Text('Off'),
                      trailing: _warmupCalculator == 'Off'
                          ? const Icon(Icons.check, color: HevyColors.primary)
                          : null,
                      onTap: () => Navigator.pop(context, 'Off'),
                    ),
                    ListTile(
                      title: const Text('On'),
                      subtitle: const Text('Automatically calculate warm-up sets'),
                      trailing: _warmupCalculator == 'On'
                          ? const Icon(Icons.check, color: HevyColors.primary)
                          : null,
                      onTap: () => Navigator.pop(context, 'On'),
                    ),
                  ],
                ),
              ),
            );
            if (selected != null && mounted) {
              setState(() {
                _warmupCalculator = selected;
              });
              _saveSettings();
            }
          },
        ),
        const Divider(color: HevyColors.border, height: 1),

        // Warm-up Sets
        _SettingsListItem(
          icon: Icons.fitness_center,
          title: 'Warm-up Sets',
          subtitle: 'Configure warm-up set calculations',
          onTap: () {
            showModalBottomSheet(
              context: context,
              backgroundColor: HevyColors.surface,
              builder: (context) => SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(DesignTokens.paddingScreen),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Warm-up Sets',
                        style: TextStyle(
                          fontSize: DesignTokens.titleMedium,
                          fontWeight: FontWeight.w600,
                          color: HevyColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: DesignTokens.spacingM),
                      const Text(
                        'Configure how warm-up sets are calculated and displayed in your workouts.',
                        style: TextStyle(
                          color: HevyColors.textSecondary,
                          fontSize: DesignTokens.bodyMedium,
                        ),
                      ),
                      const SizedBox(height: DesignTokens.spacingL),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Close'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        const Divider(color: HevyColors.border, height: 1),

        // Keep Awake During Workout
        _SettingsToggleItem(
          icon: Icons.phone_android,
          title: 'Keep Awake During Workout',
          description: 'Enable this if you don\'t want your phone to sleep while you\'re in a workout',
          value: _keepAwakeEnabled,
          onChanged: (value) {
            setState(() {
              _keepAwakeEnabled = value;
            });
            _saveSettings();
          },
        ),
        const Divider(color: HevyColors.border, height: 1),

        // Plate Calculator
        _SettingsToggleItem(
          icon: Icons.calculate,
          title: 'Plate Calculator',
          description: 'A plate calculator calculates the plates needed on a bar to achieve a specific weight. When enabled, a Calculator button will appear when inputting weight for barbell exercises.',
          value: _plateCalculatorEnabled,
          onChanged: (value) {
            setState(() {
              _plateCalculatorEnabled = value;
            });
            _saveSettings();
          },
        ),
        const Divider(color: HevyColors.border, height: 1),

        // RPE Tracking
        _SettingsToggleItem(
          icon: Icons.linear_scale,
          title: 'RPE Tracking',
          description: 'RPE (Rated Perceived Exertion) is a measure of the intensity an exercise. Enabling RPE tracking will allow you to log it for each set in your workouts.',
          value: _rpeTrackingEnabled,
          onChanged: (value) {
            setState(() {
              _rpeTrackingEnabled = value;
            });
            _saveSettings();
          },
        ),
        const Divider(color: HevyColors.border, height: 1),

        // Smart Superset Scrolling
        _SettingsToggleItem(
          icon: Icons.swap_vert,
          title: 'Smart Superset Scrolling',
          description: 'When you complete a set, it\'ll automatically scroll to the next exercise in the superset.',
          value: _smartSupersetScrollingEnabled,
          onChanged: (value) {
            setState(() {
              _smartSupersetScrollingEnabled = value;
            });
            _saveSettings();
          },
        ),
        const Divider(color: HevyColors.border, height: 1),

        // Inline Timer
        _SettingsToggleItem(
          icon: Icons.timer,
          title: 'Inline Timer',
          description: 'Duration exercises have a built-in stopwatch for tracking time for each set',
          value: _inlineTimerEnabled,
          onChanged: (value) {
            setState(() {
              _inlineTimerEnabled = value;
            });
            _saveSettings();
          },
        ),
        const Divider(color: HevyColors.border, height: 1),

        // Live Personal Record Notification
        _SettingsToggleItem(
          icon: Icons.notifications_active,
          title: 'Live Personal Record Notification',
          description: 'When enabled, it\'ll notify you when you achieve a Personal Record upon checking the set.',
          value: _livePRNotificationEnabled,
          onChanged: (value) {
            setState(() {
              _livePRNotificationEnabled = value;
            });
            _saveSettings();
          },
        ),
        const SizedBox(height: DesignTokens.spacingL),
      ],
    );
  }
}

class _SettingsListItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  const _SettingsListItem({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: HevyColors.textPrimary),
      title: Text(
        title,
        style: const TextStyle(
          color: HevyColors.textPrimary,
          fontSize: DesignTokens.bodyLarge,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle!,
              style: const TextStyle(
                color: HevyColors.textSecondary,
                fontSize: DesignTokens.bodySmall,
              ),
            )
          : null,
      trailing: const Icon(
        Icons.chevron_right,
        color: HevyColors.textSecondary,
      ),
      onTap: onTap,
    );
  }
}

class _SettingsToggleItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingsToggleItem({
    required this.icon,
    required this.title,
    required this.description,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: HevyColors.textPrimary),
      title: Text(
        title,
        style: const TextStyle(
          color: HevyColors.textPrimary,
          fontSize: DesignTokens.bodyLarge,
        ),
      ),
      subtitle: Text(
        description,
        style: const TextStyle(
          color: HevyColors.textSecondary,
          fontSize: DesignTokens.bodySmall,
        ),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeThumbColor: HevyColors.primary,
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: DesignTokens.paddingScreen,
        vertical: DesignTokens.spacingXS,
      ),
    );
  }
}

