import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/presentation/base_screen.dart';
import '../../../../core/design/design_tokens.dart';
import '../../../../core/design/hevy_colors.dart';

/// Sounds Settings screen (Hevy style)
class SoundsSettingsScreen extends BaseScreen {
  const SoundsSettingsScreen({super.key});

  @override
  PreferredSizeWidget? buildAppBar(BuildContext context, WidgetRef ref) {
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => context.pop(),
      ),
      title: const Text('Sounds'),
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
    return _SoundsSettingsContent(ref: ref);
  }
}

class _SoundsSettingsContent extends ConsumerStatefulWidget {
  final WidgetRef ref;

  const _SoundsSettingsContent({required this.ref});

  @override
  ConsumerState<_SoundsSettingsContent> createState() => _SoundsSettingsContentState();
}

class _SoundsSettingsContentState extends ConsumerState<_SoundsSettingsContent> {
  String _timerSound = 'Default';
  String _timerVolume = 'High';
  String _checkSetSound = 'Off';
  String _prVolume = 'High';

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        // Section header
        const Padding(
          padding: EdgeInsets.symmetric(
            horizontal: DesignTokens.paddingScreen,
            vertical: DesignTokens.spacingM,
          ),
          child: Text(
            'Sound Type',
            style: TextStyle(
              fontSize: DesignTokens.bodySmall,
              fontWeight: FontWeight.w600,
              color: HevyColors.textSecondary,
            ),
          ),
        ),

        // Timer Sound
        _SettingsListItem(
          title: 'Timer Sound',
          subtitle: _timerSound,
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
                        'Timer Sound',
                        style: TextStyle(
                          fontSize: DesignTokens.titleMedium,
                          fontWeight: FontWeight.w600,
                          color: HevyColors.textPrimary,
                        ),
                      ),
                    ),
                    ListTile(
                      title: const Text('Default'),
                      trailing: _timerSound == 'Default'
                          ? const Icon(Icons.check, color: HevyColors.primary)
                          : null,
                      onTap: () => Navigator.pop(context, 'Default'),
                    ),
                    ListTile(
                      title: const Text('Beep'),
                      trailing: _timerSound == 'Beep'
                          ? const Icon(Icons.check, color: HevyColors.primary)
                          : null,
                      onTap: () => Navigator.pop(context, 'Beep'),
                    ),
                    ListTile(
                      title: const Text('Chime'),
                      trailing: _timerSound == 'Chime'
                          ? const Icon(Icons.check, color: HevyColors.primary)
                          : null,
                      onTap: () => Navigator.pop(context, 'Chime'),
                    ),
                    ListTile(
                      title: const Text('Bell'),
                      trailing: _timerSound == 'Bell'
                          ? const Icon(Icons.check, color: HevyColors.primary)
                          : null,
                      onTap: () => Navigator.pop(context, 'Bell'),
                    ),
                  ],
                ),
              ),
            );
            if (selected != null && mounted) {
              setState(() {
                _timerSound = selected;
              });
            }
          },
        ),
        const Divider(color: HevyColors.border, height: 1),

        // Section header
        const Padding(
          padding: EdgeInsets.symmetric(
            horizontal: DesignTokens.paddingScreen,
            vertical: DesignTokens.spacingM,
          ),
          child: Text(
            'Sounds Volume',
            style: TextStyle(
              fontSize: DesignTokens.bodySmall,
              fontWeight: FontWeight.w600,
              color: HevyColors.textSecondary,
            ),
          ),
        ),

        // Timer Volume
        _SettingsListItem(
          title: 'Timer Volume',
          subtitle: _timerVolume,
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
                        'Timer Volume',
                        style: TextStyle(
                          fontSize: DesignTokens.titleMedium,
                          fontWeight: FontWeight.w600,
                          color: HevyColors.textPrimary,
                        ),
                      ),
                    ),
                    ListTile(
                      title: const Text('Off'),
                      trailing: _timerVolume == 'Off'
                          ? const Icon(Icons.check, color: HevyColors.primary)
                          : null,
                      onTap: () => Navigator.pop(context, 'Off'),
                    ),
                    ListTile(
                      title: const Text('Low'),
                      trailing: _timerVolume == 'Low'
                          ? const Icon(Icons.check, color: HevyColors.primary)
                          : null,
                      onTap: () => Navigator.pop(context, 'Low'),
                    ),
                    ListTile(
                      title: const Text('Medium'),
                      trailing: _timerVolume == 'Medium'
                          ? const Icon(Icons.check, color: HevyColors.primary)
                          : null,
                      onTap: () => Navigator.pop(context, 'Medium'),
                    ),
                    ListTile(
                      title: const Text('High'),
                      trailing: _timerVolume == 'High'
                          ? const Icon(Icons.check, color: HevyColors.primary)
                          : null,
                      onTap: () => Navigator.pop(context, 'High'),
                    ),
                  ],
                ),
              ),
            );
            if (selected != null && mounted) {
              setState(() {
                _timerVolume = selected;
              });
            }
          },
        ),
        const Divider(color: HevyColors.border, height: 1),

        // Check Set
        _SettingsListItem(
          title: 'Check Set',
          subtitle: _checkSetSound,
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
                        'Check Set Sound',
                        style: TextStyle(
                          fontSize: DesignTokens.titleMedium,
                          fontWeight: FontWeight.w600,
                          color: HevyColors.textPrimary,
                        ),
                      ),
                    ),
                    ListTile(
                      title: const Text('Off'),
                      trailing: _checkSetSound == 'Off'
                          ? const Icon(Icons.check, color: HevyColors.primary)
                          : null,
                      onTap: () => Navigator.pop(context, 'Off'),
                    ),
                    ListTile(
                      title: const Text('Beep'),
                      trailing: _checkSetSound == 'Beep'
                          ? const Icon(Icons.check, color: HevyColors.primary)
                          : null,
                      onTap: () => Navigator.pop(context, 'Beep'),
                    ),
                    ListTile(
                      title: const Text('Chime'),
                      trailing: _checkSetSound == 'Chime'
                          ? const Icon(Icons.check, color: HevyColors.primary)
                          : null,
                      onTap: () => Navigator.pop(context, 'Chime'),
                    ),
                    ListTile(
                      title: const Text('Click'),
                      trailing: _checkSetSound == 'Click'
                          ? const Icon(Icons.check, color: HevyColors.primary)
                          : null,
                      onTap: () => Navigator.pop(context, 'Click'),
                    ),
                  ],
                ),
              ),
            );
            if (selected != null && mounted) {
              setState(() {
                _checkSetSound = selected;
              });
            }
          },
        ),
        const Divider(color: HevyColors.border, height: 1),

        // Live Personal Record Volume
        _SettingsListItem(
          title: 'Live Personal Record Volume',
          subtitle: _prVolume,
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
                        'PR Notification Volume',
                        style: TextStyle(
                          fontSize: DesignTokens.titleMedium,
                          fontWeight: FontWeight.w600,
                          color: HevyColors.textPrimary,
                        ),
                      ),
                    ),
                    ListTile(
                      title: const Text('Off'),
                      trailing: _prVolume == 'Off'
                          ? const Icon(Icons.check, color: HevyColors.primary)
                          : null,
                      onTap: () => Navigator.pop(context, 'Off'),
                    ),
                    ListTile(
                      title: const Text('Low'),
                      trailing: _prVolume == 'Low'
                          ? const Icon(Icons.check, color: HevyColors.primary)
                          : null,
                      onTap: () => Navigator.pop(context, 'Low'),
                    ),
                    ListTile(
                      title: const Text('Medium'),
                      trailing: _prVolume == 'Medium'
                          ? const Icon(Icons.check, color: HevyColors.primary)
                          : null,
                      onTap: () => Navigator.pop(context, 'Medium'),
                    ),
                    ListTile(
                      title: const Text('High'),
                      trailing: _prVolume == 'High'
                          ? const Icon(Icons.check, color: HevyColors.primary)
                          : null,
                      onTap: () => Navigator.pop(context, 'High'),
                    ),
                  ],
                ),
              ),
            );
            if (selected != null && mounted) {
              setState(() {
                _prVolume = selected;
              });
            }
          },
        ),
        const SizedBox(height: DesignTokens.spacingL),
      ],
    );
  }
}

class _SettingsListItem extends StatelessWidget {
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  const _SettingsListItem({
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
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
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (subtitle != null)
            Text(
              subtitle!,
              style: const TextStyle(
                color: HevyColors.textSecondary,
                fontSize: DesignTokens.bodyMedium,
              ),
            ),
          const SizedBox(width: DesignTokens.spacingXS),
          const Icon(
            Icons.chevron_right,
            color: HevyColors.textSecondary,
          ),
        ],
      ),
      onTap: onTap,
    );
  }
}

