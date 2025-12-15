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

/// Login screen
class LoginScreen extends BaseScreen {
  const LoginScreen({super.key});

  @override
  PreferredSizeWidget? buildAppBar(BuildContext context, WidgetRef ref) {
    return AppBar(
      backgroundColor: HevyColors.background,
      elevation: 0,
      title: const Text(
        'Welcome to ZenX',
        style: TextStyle(
          fontSize: DesignTokens.titleLarge,
          fontWeight: FontWeight.w600,
          color: HevyColors.textPrimary,
        ),
      ),
      centerTitle: true,
    );
  }

  @override
  Widget buildBody(BuildContext context, WidgetRef ref) {
    return _LoginScreenContent(ref: ref);
  }
}

class _LoginScreenContent extends StatefulWidget {
  final WidgetRef ref;

  const _LoginScreenContent({required this.ref});

  @override
  State<_LoginScreenContent> createState() => _LoginScreenContentState();
}

class _LoginScreenContentState extends State<_LoginScreenContent> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final authRepository = widget.ref.read(authRepositoryProvider);
    final result = await authRepository.login(
      _emailController.text.trim(),
      _passwordController.text,
    );

    setState(() => _isLoading = false);

    result.when(
      success: (user) async {
        // Initialize session manager
        await SessionManager.initialize();
        
        if (mounted) {
          context.go('/home');
        }
      },
      failure: (failure) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(failure.message ?? 'Login failed. Please try again.'),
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
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: DesignTokens.spacingXXL),
            // Logo/Title
            Text(
              'ZenX',
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: DesignTokens.spacingXS),
            Text(
              'Your Fitness Journey Starts Here',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: DesignTokens.spacingXXXL),
            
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
                hintText: 'Enter your password',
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
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _handleLogin(),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your password';
                  }
                  return null;
                },
            ),
            const SizedBox(height: DesignTokens.spacingS),
            
            // Forgot password
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  context.push('/auth/forgot-password');
                },
                child: const Text('Forgot Password?'),
              ),
            ),
            const SizedBox(height: DesignTokens.spacingL),
            
            // Login button
            ElevatedButton(
                onPressed: _isLoading ? null : _handleLogin,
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
                    : const Text('Login'),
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
            
            // Register link
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Don't have an account? ",
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    context.push('/auth/register');
                  },
                  child: const Text('Sign Up'),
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

