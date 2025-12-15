import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/network/security.dart';

/// Route guards for authentication and authorization
class RouteGuards {
  RouteGuards._();

  /// Global redirect for authentication checks
  /// go_router supports async redirects
  static Future<String?> globalRedirect(BuildContext context, GoRouterState state) async {
    final isAuthenticated = await SecurityManager.isAuthenticated();
    final isAuthRoute = state.uri.path.startsWith('/auth');

    // If user is not authenticated and trying to access protected route
    if (!isAuthenticated && !isAuthRoute) {
      return '/auth/login';
    }

    // If user is authenticated and trying to access auth pages
    if (isAuthenticated && isAuthRoute) {
      return '/home';
    }

    return null; // No redirect needed
  }

  /// Check if route requires authentication
  static bool requiresAuth(String path) {
    return !path.startsWith('/auth');
  }

  /// Check authentication status (async)
  static Future<bool> checkAuth() async {
    return await SecurityManager.isAuthenticated();
  }

  /// Check if user has permission for route
  static Future<bool> hasPermission(String path) async {
    // TODO: Implement permission checks based on user role
    return true;
  }
}

