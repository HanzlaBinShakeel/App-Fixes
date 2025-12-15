import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/security.dart';

/// Provider for authentication state
final authStateProvider = FutureProvider<bool>((ref) async {
  return await SecurityManager.isAuthenticated();
});

/// Stream provider for real-time auth state changes
final authStateStreamProvider = StreamProvider<bool>((ref) async* {
  // Poll authentication state every second
  while (true) {
    yield await SecurityManager.isAuthenticated();
    await Future.delayed(const Duration(seconds: 1));
  }
});

