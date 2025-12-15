import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/presentation/base_screen.dart';
import '../../../../core/design/design_tokens.dart';
import '../../../../core/design/hevy_colors.dart';
import '../../../../core/utils/result.dart';
import '../../data/services/oauth_service.dart';
import '../../data/services/session_manager.dart';
import '../providers/auth_providers.dart';

/// Register screen
class RegisterScreen extends BaseScreen {
  const RegisterScreen({super.key});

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
        'Create Account',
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
    return _RegisterScreenContent(ref: ref);
  }
}

class _RegisterScreenContent extends StatefulWidget {
  final WidgetRef ref;

  const _RegisterScreenContent({required this.ref});

  @override
  State<_RegisterScreenContent> createState() => _RegisterScreenContentState();
}

class _RegisterScreenContentState extends State<_RegisterScreenContent> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final authRepository = widget.ref.read(authRepositoryProvider);
    final result = await authRepository.register(
      _emailController.text.trim(),
      _passwordController.text,
      _nameController.text.trim(),
    );

    setState(() => _isLoading = false);

    result.when(
      success: (user) async {
        await SessionManager.initialize();
        if (mounted) {
          context.go('/home');
        }
      },
      failure: (failure) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(failure.message ?? 'Registration failed. Please try again.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
    );
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() => _isLoading = true);

    final oauthResult = await OAuthService.signInWithGoogle();
    
    await oauthResult.when(
      success: (oauthUser) async {
        if (oauthUser.idToken == null) {
          setState(() => _isLoading = false);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Google sign-in failed: No ID token received'),
                backgroundColor: Colors.red,
              ),
            );
          }
          return;
        }

        final authRepository = widget.ref.read(authRepositoryProvider);
        final result = await authRepository.signInWithOAuth(
          'google',
          oauthUser.idToken!,
          accessToken: oauthUser.accessToken,
        );

        setState(() => _isLoading = false);

        result.when(
          success: (user) async {
            await SessionManager.initialize();
            if (mounted) {
              context.go('/home');
            }
          },
          failure: (failure) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(failure.message ?? 'Google sign-in failed'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
        );
      },
      failure: (failure) {
        setState(() => _isLoading = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(failure.message ?? 'Google sign-in failed'),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
    );
  }

  Future<void> _handleAppleSignIn() async {
    setState(() => _isLoading = true);

    final oauthResult = await OAuthService.signInWithApple();
    
    await oauthResult.when(
      success: (oauthUser) async {
        if (oauthUser.idToken == null) {
          setState(() => _isLoading = false);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Apple sign-in failed: No ID token received'),
                backgroundColor: Colors.red,
              ),
            );
          }
          return;
        }

        final authRepository = widget.ref.read(authRepositoryProvider);
        final result = await authRepository.signInWithOAuth(
          'apple',
          oauthUser.idToken!,
          accessToken: oauthUser.accessToken,
        );

        setState(() => _isLoading = false);

        result.when(
          success: (user) async {
            await SessionManager.initialize();
            if (mounted) {
              context.go('/home');
            }
          },
          failure: (failure) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(failure.message ?? 'Apple sign-in failed'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
        );
      },
      failure: (failure) {
        setState(() => _isLoading = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(failure.message ?? 'Apple sign-in failed'),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(DesignTokens.paddingScreen),
        child: Form(
          key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: DesignTokens.spacingXL),
            // Title
            Text(
              'Join ZenX',
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: DesignTokens.spacingXS),
            Text(
              'Start tracking your fitness journey',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: DesignTokens.spacingXXXL),
            
            // Name field
              TextFormField(
                controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Full Name',
                hintText: 'Enter your name',
                  prefixIcon: const Icon(Icons.person_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(DesignTokens.radiusM),
                  ),
                ),
                textInputAction: TextInputAction.next,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your name';
                  }
                  return null;
                },
            ),
            const SizedBox(height: DesignTokens.spacingM),
            
            // Email field
              TextFormField(
                controller: _emailController,
              decoration: InputDecoration(
                labelText: 'Email',
                hintText: 'Enter your email',
                  prefixIcon: const Icon(Icons.email_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(DesignTokens.radiusM),
                  ),
              ),
              keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your email';
                  }
                  if (!value.contains('@')) {
                    return 'Please enter a valid email';
                  }
                  return null;
                },
            ),
            const SizedBox(height: DesignTokens.spacingM),
            
            // Password field
              TextFormField(
                controller: _passwordController,
              decoration: InputDecoration(
                labelText: 'Password',
                hintText: 'Create a password',
                  prefixIcon: const Icon(Icons.lock_outlined),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                    ),
                    onPressed: () {
                      setState(() => _obscurePassword = !_obscurePassword);
                    },
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(DesignTokens.radiusM),
                  ),
                ),
                obscureText: _obscurePassword,
                textInputAction: TextInputAction.next,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a password';
                  }
                  if (value.length < 8) {
                    return 'Password must be at least 8 characters';
                  }
                  return null;
                },
            ),
            const SizedBox(height: DesignTokens.spacingM),
            
            // Confirm Password field
              TextFormField(
                controller: _confirmPasswordController,
              decoration: InputDecoration(
                labelText: 'Confirm Password',
                hintText: 'Re-enter your password',
                  prefixIcon: const Icon(Icons.lock_outlined),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirmPassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                    ),
                    onPressed: () {
                      setState(() => _obscureConfirmPassword = !_obscureConfirmPassword);
                    },
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(DesignTokens.radiusM),
                  ),
                ),
                obscureText: _obscureConfirmPassword,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _handleRegister(),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please confirm your password';
                  }
                  if (value != _passwordController.text) {
                    return 'Passwords do not match';
                  }
                  return null;
                },
            ),
            const SizedBox(height: DesignTokens.spacingL),
            
            // Register button
            ElevatedButton(
                onPressed: _isLoading ? null : _handleRegister,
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
                    : const Text('Create Account'),
              ),
              const SizedBox(height: DesignTokens.spacingL),
              
              // Divider
              Row(
                children: [
                  Expanded(child: Divider(color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.3))),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: DesignTokens.spacingM),
                    child: Text(
                      'OR',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  Expanded(child: Divider(color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.3))),
                ],
              ),
              const SizedBox(height: DesignTokens.spacingL),
              
              // OAuth buttons
              // Google Sign In
              OutlinedButton.icon(
                onPressed: _isLoading ? null : _handleGoogleSignIn,
                icon: const Icon(Icons.g_mobiledata, size: 24),
                label: const Text('Continue with Google'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    vertical: DesignTokens.paddingButtonVertical,
                  ),
                  minimumSize: const Size(double.infinity, 50),
                ),
              ),
              const SizedBox(height: DesignTokens.spacingM),
              
              // Apple Sign In
              OutlinedButton.icon(
                onPressed: _isLoading ? null : _handleAppleSignIn,
                icon: const Icon(Icons.apple, size: 24),
                label: const Text('Continue with Apple'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    vertical: DesignTokens.paddingButtonVertical,
                  ),
                  minimumSize: const Size(double.infinity, 50),
                ),
            ),
            const SizedBox(height: DesignTokens.spacingM),
            
            // Login link
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Already have an account? ',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    context.pop();
                  },
                  child: const Text('Sign In'),
                ),
              ],
            ),
          ],
          ),
        ),
      ),
    );
  }
}

