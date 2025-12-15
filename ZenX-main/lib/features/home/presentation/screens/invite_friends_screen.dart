import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/design/design_tokens.dart';
import '../../../../core/design/hevy_colors.dart';
import '../../../../core/utils/share_service.dart';

/// Invite Friends Screen
class InviteFriendsScreen extends StatelessWidget {
  const InviteFriendsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HevyColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          color: HevyColors.textPrimary,
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Invite Friends',
          style: TextStyle(
            color: HevyColors.textPrimary,
            fontSize: DesignTokens.titleLarge,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: HevyColors.background,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(DesignTokens.paddingScreen),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: DesignTokens.spacingXL),
              // Icon
              Center(
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: HevyColors.surfaceElevated,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: HevyColors.border,
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.person_add,
                    size: 60,
                    color: HevyColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: DesignTokens.spacingXL),
              // Title
              const Text(
                'Share Hevy with Friends',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: DesignTokens.headlineSmall,
                  fontWeight: FontWeight.w600,
                  color: HevyColors.textPrimary,
                ),
              ),
              const SizedBox(height: DesignTokens.spacingM),
              // Description
              Text(
                'Invite your friends to join Hevy and track your workouts together!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: DesignTokens.bodyLarge,
                  color: HevyColors.textSecondary,
                ),
              ),
              const Spacer(),
              // Invite button
              ElevatedButton(
                onPressed: () async {
                  final shareService = ShareService();
                  await shareService.shareReport(
                    reportTitle: 'Join me on Hevy!',
                    reportContent: 'Check out Hevy - the best workout tracking app! Download it now.',
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: HevyColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    vertical: DesignTokens.spacingL,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(DesignTokens.radiusM),
                  ),
                ),
                child: const Text(
                  'Invite Friends',
                  style: TextStyle(
                    fontSize: DesignTokens.bodyLarge,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: DesignTokens.spacingXL),
            ],
          ),
        ),
      ),
    );
  }
}
